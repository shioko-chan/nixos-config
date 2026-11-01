{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  autoPatchelfHook,
  python3,
}:
stdenvNoCC.mkDerivation {
  pname = "cubism-core";
  version = "5-r.5";

  src = fetchurl {
    url = "https://cubism.live2d.com/sdk-native/bin/CubismSdkForNative-5-r.5.zip";
    hash = "sha256-f/Oku8GcCocollqlIqt36xGyUpFkU+aKinjTtxGIuxI=";
  };

  nativeBuildInputs = [ unzip autoPatchelfHook ];
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 Core/dll/linux/x86_64/libLive2DCubismCore.so \
      "$out/lib/libLive2DCubismCore.so"
    install -Dm644 Core/lib/linux/x86_64/libLive2DCubismCore.a \
      "$out/lib/libLive2DCubismCore.a"
    install -Dm644 Core/include/Live2DCubismCore.h \
      "$out/include/Live2DCubismCore.h"
    install -Dm644 Core/LICENSE.md "$out/share/licenses/cubism-core/LICENSE.md"
    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ python3 ];
  installCheckPhase = ''
    runHook preInstallCheck
    python3 - "$out/lib/libLive2DCubismCore.so" <<'PY'
    import ctypes
    import sys

    core = ctypes.CDLL(sys.argv[1])
    core.csmGetVersion.restype = ctypes.c_uint32
    core.csmGetLatestMocVersion.restype = ctypes.c_uint32
    version = core.csmGetVersion()
    moc_version = core.csmGetLatestMocVersion()
    assert version > 0, "Invalid Cubism Core version"
    assert moc_version > 0, "Invalid MOC version"
    print(f"Cubism Core version: {version:#x}; latest MOC version: {moc_version}")
    PY
    runHook postInstallCheck
  '';

  meta = {
    description = "Official Live2D Cubism Core native libraries and C header";
    homepage = "https://www.live2d.com/en/sdk/download/native/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };
}
