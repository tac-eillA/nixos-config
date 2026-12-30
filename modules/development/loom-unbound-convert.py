"""Convert the four pinned Mistral shards for this Loom card. Python 3.11+."""
import argparse, hashlib, os, re
import json, sys, numpy as np
from pathlib import Path

PATTERN = "M-M-M*EMEMEM*EMEMEMEM*EMEMEMEM*EMEMEMEM*EMEMEMEM*EMEMEMEM*EMEMEM*EMEM-M-"

def parse_blocks(pattern: str):
    """Parse Mistral 5 hybrid_layer_pattern into 40 (mixer_kind, mixer_idx, ffn_kind, ffn_idx) tuples."""
    blocks = []
    i = 0
    n = len(pattern)
    while i < n:
        ch = pattern[i]
        assert ch in ("M", "*"), f"Unexpected mixer char {ch!r} at {i}"
        mixer = "gdp" if ch == "M" else "attn"
        if i + 1 < n and pattern[i + 1] == "-":
            blocks.append((mixer, i, "dense", i + 1))
            i += 2
        elif i + 1 < n and pattern[i + 1] == "E":
            blocks.append((mixer, i, "moe", i))
            i += 2
        else:
            blocks.append((mixer, i, None, None))
            i += 1
    assert len(blocks) == 40, len(blocks)
    return blocks


blocks = parse_blocks(PATTERN)
data = {}
base = Path(__file__).resolve().parent
out = base / "parameter"


def verify(path, expected):
    if path.stat().st_size != expected["size"]:
        raise ValueError(f"Wrong size for {path}")
    with path.open("rb") as f:
        actual = hashlib.file_digest(f, "sha256").hexdigest()
    if actual != expected["sha256"]:
        raise ValueError(f"Wrong digest for {path}")
    print("Verified", path, flush=True)


def load(root):
    lock = json.loads((base / "source.lock.json").read_text())
    for item in lock["files"]:
        path = root / item["origin"].split("/")[-1]
        verify(path, item)
        with path.open("rb") as f:
            header = json.loads(f.read(int.from_bytes(f.read(8), "little")))
            for k, v in header.items():
                if k != "__metadata__":
                    data[k] = path, f.tell() + v["data_offsets"][0], v["shape"], v["dtype"]


def read(k, raw=False):
    path, o, s, d = data[k]
    x = np.memmap(
        path,
        mode="r",
        dtype={"BF16": "<u2", "F32": "<f4", "U8": "u1"}[d],
        offset=o,
        shape=tuple(s),
    )
    if raw or d != "BF16":
        return x
    return (x.astype(np.uint32) << 16).view(np.float32)


def params(stage):
    text = (base / f"program/nc_{stage}.loom").read_text()
    return {
        k.removeprefix("st."): int(size)
        for k, size in re.findall(
            r'command.parameter %\w+, "([^"]+)" : view<(\d+)xi8>', text
        )
        if "_exps.weight" not in k
    }


def pack8(x):
    x = x.reshape(-1, 32)
    d = np.max(np.abs(x), axis=1) / 127
    inv = np.divide(1, d, out=np.zeros_like(d), where=d != 0)
    y = x * inv[:, None]
    q = np.copysign(np.floor(np.abs(y) + 0.5), y).astype(np.int8)
    b = np.empty((len(x), 34), np.uint8)
    b[:, :2] = d.astype("<f2").view(np.uint8).reshape(-1, 2)
    b[:, 2:] = q.view(np.uint8)
    return b


def source_key(k):
    if k.startswith("v.blk."):
        _, _, index, name, _ = k.split(".")
        field = dict(
            attn_q="attention.wq",
            attn_k="attention.wk",
            attn_v="attention.wv",
            attn_out="attention.wo",
            ffn_gate="feed_forward.w1",
            ffn_up="feed_forward.w3",
            ffn_down="feed_forward.w2",
            ln1="attention_norm",
            ln2="ffn_norm",
        )[name]
        return f"vision_encoder.transformer.layers.{index}.{field}.weight"
    if not k.startswith("blk."):
        return {
            "token_embd.weight": "tok_embeddings.weight",
            "output.weight": "output.weight",
            "output_norm.weight": "norm.weight",
            "hc_head_read.weight": "wide_residual_readout.read_logit",
            "v.patch_embd.weight": "vision_encoder.patch_conv.weight",
            "v.pre_ln.weight": "vision_encoder.ln_pre.weight",
            "mm.1.weight": "vision_language_adapter.w_in.weight",
            "mm.2.weight": "vision_language_adapter.w_out.weight",
            "mm.input_norm.weight": "pre_mm_projector_norm.weight",
            "mm.patch_merger.weight": "patch_merger.merging_layer.weight",
            "v.token_embd.img_break": "tok_embeddings.weight",
        }[k]
    _, i, key = k.split(".", 2)
    if i == "40":
        a = f = "mtp_layers.0."
    else:
        _, m, _, j = blocks[int(i)]
        a, f = f"layers.{m}.", f"layers.{j}."
    name, attr = key.rsplit(".", 1)
    if name.startswith("hc_"):
        _, side, op = name.split("_")
        if side == "moe":
            return a + "shortcut_moe_reader.read_logit"
        prefix = (
            a + "attention_connection." if side == "attn" else f + "ffn_connection."
        )
        return (
            prefix
            + dict(
                read="reader.read_logit",
                write="writer.write_logit",
                mix="writer.discount.retention_logit",
            )[op]
        )
    if name.startswith("nextn."):
        return {
            "nextn.enorm": "mtp_norm_e",
            "nextn.hnorm": "mtp_norm_h",
            "nextn.eh_proj": "mtp_linear",
            "nextn.shared_head_norm": "mtp_norm",
        }[name] + ".weight"
    if name.startswith("ffn") or name == "exp_probs_b":
        if name == "exp_probs_b":
            return f + "router_biases"
        return (
            f
            + dict(
                ffn_norm="ffn_norm",
                ffn_up="ffn.ffn.w1",
                ffn_down="ffn.ffn.w2",
                ffn_pre_exp_norm="shortcut_moe_pre_norm",
                ffn_up_shexp="shared_experts.w1",
                ffn_down_shexp="shared_experts.w2",
                ffn_gate_inp="gate",
                ffn_latent_down="routed_expert_down_proj",
                ffn_latent_up="routed_expert_up_proj",
                ffn_routed_norm="routed_expert_norm",
            )[name]
            + ".weight"
        )
    if name == "attn_norm":
        return a + "attention_norm.weight"
    p = a + "attention."
    if name == "ssm_a":
        return p + "decay.A_log"
    if name == "ssm_dt":
        return p + "decay.dt_bias"
    return (
        p
        + {
            "attn_k": "wk",
            "attn_q": "wq",
            "attn_v": "wv",
            "attn_output": "wo",
            "attn_gate": "wo_gate",
            "ssm_alpha": "w_decay",
            "ssm_beta": "w_beta",
            "ssm_norm": "o_norm",
            "ssm_conv1d": "q_conv1d",
            "indexer.attn_k": "indexer.wk",
            "indexer.attn_q_b": "indexer.wq_b",
            "indexer.proj": "indexer.weights_proj",
            "indexer.q_norm": "indexer.q_input_norm",
            "indexer.k_norm": "indexer.k_norm",
        }[name]
        + "."
        + attr
    )


def head_order(x):
    # The GDP kernels address [update, head, channel] instead of [head, update, channel].
    return x.reshape(24, 3, -1).transpose(1, 0, 2).reshape(x.shape)


def sigmoid(x):
    return (np.float32(1) / (np.float32(1) + np.exp(-x))).astype(np.float32)


def tensor(key):
    return np.array(read(key), dtype=np.float32)


def chunks(k, size):
    key = source_key(k)
    if k == "v.token_embd.img_break":
        yield (read(key, True)[12].astype(np.uint32) << 16).view(np.float32)
    elif "ssm_conv1d" in k:
        for c in "qkv":
            v = read(key.replace("q_conv", c + "_conv"))
            yield v if c == "q" else head_order(v)
    elif "ssm_a." in k:
        yield -np.exp(read(key).astype("f8")).astype("f4")
    elif "read_logit" in key:
        yield sigmoid(tensor(key))
    elif "write_logit" in key:
        yield (2 * sigmoid(tensor(key))).astype(np.float32)
    elif "retention_logit" in key:
        yield np.diag((1 - 0.1 * sigmoid(-tensor(key)).ravel()).astype(np.float32))
    elif size == np.prod(data[key][2]) * 2:
        assert data[key][3] == "BF16"
        yield read(key, True)
    elif size == np.prod(data[key][2]) * 4:
        yield read(key)
    else:
        x = read(key, True)
        assert data[key][3] == "BF16" and x.size * 34 == size * 32, (key, x.shape, size)
        if key.endswith("w_beta.weight") or (
            key.endswith(("attention.wk.weight", "attention.wv.weight"))
            and x.shape[0] in (9216, 4608)
        ):
            x = head_order(x)
        for start in range(0, len(x), 1024):
            yield pack8(
                (x[start : start + 1024].astype(np.uint32) << 16).view(np.float32)
            )


def dense(scope, keys):
    path = out / (scope + ".safetensors")
    if path.exists():
        raise FileExistsError(path)
    header = {}
    end = 0
    for k, size in keys.items():
        assert source_key(k) in data, source_key(k)
        header["st." + k] = {
            "shape": [size],
            "dtype": "U8",
            "data_offsets": [end, end + size],
        }
        end += size
    raw = json.dumps(header).encode()
    raw += b" " * ((-len(raw) - 8) % 256)
    with path.with_suffix(".partial").open("xb") as fp:
        fp.write(len(raw).to_bytes(8, "little") + raw)
        for k, size in keys.items():
            pos = fp.tell()
            for chunk in chunks(k, size):
                fp.write(chunk.tobytes())
            assert fp.tell() - pos == size, (k, pos, fp.tell(), size)
    path.with_suffix(".partial").replace(path)
    print(scope, len(keys), end, flush=True)


def experts(scope, layers):
    path = out / (scope + "-experts.safetensors")
    if path.exists():
        raise FileExistsError(path)
    entries = {}
    order = []
    end = 0
    for block, src in layers:
        for i, side in enumerate(("up", "down"), 1):
            k = f"blk.{block}.ffn_{side}_exps.weight"
            n = 855638016
            entries[k] = dict(
                dtype="U8", shape=[512, 98304, 17], data_offsets=[end, end + n]
            )
            order.append((k, src, i))
            end += n
    raw = json.dumps(entries).encode()
    raw += b" " * ((-len(raw) - 8) % 4096)
    partial = path.with_suffix(".partial")
    with partial.open("xb") as f:
        f.write(len(raw).to_bytes(8, "little") + raw)
        # One contiguous allocation avoids growing the file alongside other writes.
        try:
            os.posix_fallocate(f.fileno(), 0, end + len(raw) + 8)
        except OSError as exc:
            if exc.errno not in (38, 95):
                raise
        for key, src, i in order:
            digest = hashlib.sha256()
            for e in range(512):
                name = f"{src}.experts.{e}.w{i}.weight"
                x = read(name).reshape(-1, 16)
                s = read(name + "_scale").ravel()
                b = np.empty((98304, 17), dtype=np.uint8)
                b[:, 0] = s
                b[:, 1::2] = (x[:, :8] & 15) | (x[:, 8:] << 4)
                b[:, 2::2] = (x[:, :8] >> 4) | (x[:, 8:] & 240)
                f.write(b)
                digest.update(b)
            print(key, digest.hexdigest(), flush=True)
        assert f.tell() == len(raw) + 8 + end
        f.flush()
        os.fsync(f.fileno())
    partial.rename(path)



def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkpoint", type=Path, help="directory with the original consolidated shards")
    parser.add_argument("--only", choices=["dense", "experts"], help="convert one group at a time")
    args = parser.parse_args()
    if not __debug__:
        parser.error("Run without -O so tensor checks are enabled")
    load(args.checkpoint)
    out.mkdir(exist_ok=True)
    if args.only != "experts":
        dense("draft", {k: s for k, s in params("mtp").items() if k.startswith("blk.40.")})
        dense("vision", params("vision_encode"))
        dense("model", params("epoch"))
    if args.only != "dense":
        experts("draft", [(40, "mtp_layers.0")])
        experts("model", [(j, f"layers.{b[1]}") for j, b in enumerate(blocks) if b[2] == "moe"])


if __name__ == "__main__":
    main()
