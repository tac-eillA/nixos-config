{
  models = {
    inkling = {
      id = "Inkling-2-Mini";
      repo = "unsloth-Inkling-2-Mini-loom";
      revision = "d46af6580aedf78ceb101ab167c3fa1f644dabb1";
      port = 18551;
      flags = "--pool_backing=elastic --memory_bytes=29gib";
    };
    qwen = {
      id = "Qwen/Qwen4-35B-A3B";
      repo = "Qwen-Qwen4-35B-A3B-loom";
      revision = "b3db17de10560f6b5001dbe9f8297e15a4773de3";
      port = 18552;
      # Loom caps elastic allocations at the 31 GiB visible to Linux.
      # Fixed backing lets Qwen use the 96 GiB reserved by the firmware.
      flags = "--pool_backing=fixed";
    };
  };
  context = 32768;
  maxTokens = 8192;
}
