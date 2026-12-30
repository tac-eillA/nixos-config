{ stdenv, fetchFromGitHub, cmake, ninja, shaderc, spirv-headers, vulkan-headers, vulkan-loader }:

# The pinned nixpkgs llama.cpp predates NemoChonk. This is the conversion
# author's build with sparse attention and the v15 chat template (PR 35025).
stdenv.mkDerivation {
  pname = "llama-server-nemochonk";
  version = "unstable-2026-12-17";
  src = fetchFromGitHub {
    owner = "eauchs";
    repo = "llama.cpp";
    rev = "ea376968dc58bfe2b75dfb53be22d14506896392";
    hash = "sha256-Lzq2zsYYG3S0m7nbTlHRQy7zVDFCljzv89i/++o4ltc=";
  };

  nativeBuildInputs = [ cmake ninja ];
  buildInputs = [ shaderc spirv-headers vulkan-headers vulkan-loader ];
  # Use Nixpkgs' shader compiler instead of downloading it during the build.
  postPatch = ''
    substituteInPlace ggml/src/ggml-vulkan/CMakeLists.txt \
      --replace-fail 'ggml_vk_add_shaderc()' "" \
      --replace-fail 'ggml-vulkan::shaderc' shaderc_shared
  '';
  cmakeFlags = [
    "-DGGML_NATIVE=OFF"
    "-DGGML_VULKAN=ON"
    "-DBUILD_SHARED_LIBS=OFF"
    "-DLLAMA_BUILD_UI=OFF"
    "-DLLAMA_USE_PREBUILT_UI=OFF"
    "-DLLAMA_OPENSSL=OFF"
    "-DLLAMA_BUILD_TESTS=OFF"
    "-DLLAMA_BUILD_EXAMPLES=OFF"
    "-DLLAMA_BUILD_COMMIT=ea37696"
  ];
  ninjaFlags = [ "llama-server" ];
  installPhase = ''
    install -Dm755 bin/llama-server "$out/bin/llama-server"
  '';
}
