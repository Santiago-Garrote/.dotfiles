{
  autoPatchelfHook,
  dbus,
  fetchurl,
  lib,
  libGL,
  libxkbcommon,
  stdenv,
  vulkan-loader,
  wayland,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
}:

stdenv.mkDerivation rec {
  pname = "pdfcraft";
  version = "0.6.0";

  # Upstream's prebuilt release; building from source would require packaging
  # the whole Rust workspace and its vendored dependencies.
  src = fetchurl {
    url = "https://github.com/storytold/pdfcraft/releases/download/v${version}/pdfcraft-${version}-linux-x86_64.tar.gz";
    hash = "sha256-mhNuceN7RZ7VdG2+GaNkzoTPXZlcb2yYr2FH2Bg5ClM=";
  };

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [ stdenv.cc.cc.lib ];

  # The egui/wgpu UI loads these with dlopen at runtime, so they are not
  # visible as ELF NEEDED entries and must be added to the RPATH explicitly.
  runtimeDependencies = [
    dbus.lib
    libGL
    libxkbcommon
    vulkan-loader
    wayland
    libx11
    libxcursor
    libxi
    libxrandr
  ];

  # Keep upstream's bin/ + share/ layout: the binary locates its OCR models
  # through the relative path ../share/pdfcraft/models.
  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    cp -r bin share "$out/"

    runHook postInstall
  '';

  meta = {
    description = "Open-source PDF workbench to read, organize, combine, split and secure PDFs";
    homepage = "https://getartcraft.com/apps/pdfcraft";
    license = with lib.licenses; [
      asl20
      mit
    ];
    mainProgram = "pdfcraft";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
