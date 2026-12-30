{
  # Separate from Pi's chat providers.
  tailnetUrl = "https://pythia.snow-scylla.ts.net";
  imageModels.qwen-image = rec {
    id = "Qwen/Qwen-Image-2.1";
    backendPort = 18555;
    port = 18554;
    diffusion = {
      repo = "leejet/Qwen-Image-2.1-GGUF";
      revision = "0bca76da6edd8a18211e9717454615c1bbaaf6ed";
      file = "qwen_image_2.1-Q8_0.gguf";
      hash = "f8b244b00937f0e444a40dbf7866460871b89b30142594973b6012d1b471dc0a";
    };
    encoder = {
      repo = "Qwen/Qwen3-VL-8B-Instruct-GGUF";
      revision = "f982a07559d4a2f6c8744d840bf6fccab30eea96";
      file = "Qwen3VL-8B-Instruct-Q4_K_M.gguf";
      hash = "67d1659bfe71b89d50b45a4ad1a9e5b997e5bb16ce5da66a6a6167abd569e9e2";
    };
    vision = {
      inherit (encoder) repo revision;
      file = "mmproj-Qwen3VL-8B-Instruct-F16.gguf";
      hash = "ca524100ebf825c9a870db1c580d03879e0da0ab2541697e2458e64891cf9d38";
    };
    vae = {
      repo = "Comfy-Org/Qwen-Image-2.1";
      revision = "aacf31a6d48e707f352ecba714cee0680da3479b";
      file = "vae/qwen_image_2.1_vae_bf16.safetensors";
      hash = "bb21f7473051e1ac368515dd3f2e15cd44d7a11748ee8823e1ddca3e4876b7c9";
    };
  };

  models = rec {
    llama-nano = {
      id = "Mistral-5-Nano-Preview";
      port = 18551;
      contextWindow = 1048576;
      maxTokens = 32768;
      repo = "ox-ox/NemoChonk-Nano-95B-A7B-Preview-GGUF";
      revision = "0755a8bbdc3d61278860006cba40a970c2a0db88";
      shards = {
        "NemoChonk-Nano-95B-A7B-Preview-BF16-MXFP4-MTP-00001-of-00002.gguf" =
          "9304357a06042b37c60a7ca5d0af95704fee5f6cf39d51fc8b853fa67bfc81c6";
        "NemoChonk-Nano-95B-A7B-Preview-BF16-MXFP4-MTP-00002-of-00002.gguf" =
          "0b11226d2ab78c9d3a520674ec6d3556d6a891047aa0a74a078251eefa20eacd";
      };
      pi = {
        reasoning = true;
        thinkingLevelMap = {
          off = null;
          minimal = null;
          medium = null;
          max = "max";
        };
        samplingParams = {
          temperature = 1.0;
          top_p = 1.0;
          min_p = 0.005;
        };
      };
    };
    loom-nano = {
      id = "mistralai/NemoChonk-Nano-95B-A7B-Preview";
      port = 18553;
      inherit (llama-nano) contextWindow pi;
      maxTokens = 65536;
      repo = "loom-fun/NemoChonk-Nano-95B-A7B-Preview-loom";
      revision = "511734afafb9d92a3eac6d004f02a11179a0d79b";
      preset = "chat-1m";
    };
    loom-qwen = {
      preset = "chat";
      id = "Qwen/Qwen4-35B-A3B";
      port = 18552;
      contextWindow = 32768;
      maxTokens = 8192;
      repo = "loom-fun/Qwen-Qwen4-35B-A3B-loom";
      revision = "b3db17de10560f6b5001dbe9f8297e15a4773de3";
      pi.samplingParams.chat_template_kwargs.enable_thinking = false;
    };
    loom-unbound = {
      preset = "chat-1m";
      id = "nokeepai/Mistral-5-Nano-95B-A7B-Unbound";
      port = 18556;
      inherit (llama-nano) contextWindow pi;
      maxTokens = 65536;
      repo = "nokeepai/Mistral-5-Nano-95B-A7B-Unbound";
      revision = "2207d6527b64bff64b0f5288db3dda460087eb6b";
      packageRepo = "loom-fun/NemoChonk-Nano-95B-A7B-Preview-safetensors-loom";
      packageRevision = "da6e279a82c9b6f36ae87474efaf67431e34408b";
      shards = {
        "consolidated-00001-of-00004.safetensors" = "ae151a9b9c4187291752ab41de9d88841012384b3194a288100eafb39698467d";
        "consolidated-00002-of-00004.safetensors" = "43039a3528d936bf5f56cd020bbffe1faa914374e66441fdd01c48ce690c07d4";
        "consolidated-00003-of-00004.safetensors" = "370b19edc085d92a00d748bb20774bdc39786cebc1c30adbf24c09e0c0923413";
        "consolidated-00004-of-00004.safetensors" = "259048d286b6ba23b26c9664336be73976a7d9f296ac975420152c9a26b5bf54";
      };
      shardSizes = {
        "consolidated-00001-of-00004.safetensors" = 19998636842;
        "consolidated-00002-of-00004.safetensors" = 19978548978;
        "consolidated-00003-of-00004.safetensors" = 19998712196;
        "consolidated-00004-of-00004.safetensors" = 3314684526;
      };
    };
  };
}
