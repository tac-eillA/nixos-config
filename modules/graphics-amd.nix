{ ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # AMD-only hosts do not load the NVIDIA driver set.
  services.xserver.videoDrivers = [
    "amdgpu"
    "modesetting"
  ];
}
