{
  lib,
  stdenv,
  cmake,
  src,
  version,
  license,
}:

# The OpenXR layer and SteamVR driver behind EyeTrackVR's "Foveated rendering support" toggle.
stdenv.mkDerivation {
  pname = "eyetrackvr-native";
  inherit src version;

  nativeBuildInputs = [ cmake ];

  dontUseCmakeConfigure = true;

  buildPhase = ''
    runHook preBuild

    for part in openxr_layer steamvr_driver; do
      cmake -S native/$part -B build/$part -DCMAKE_BUILD_TYPE=Release
      cmake --build build/$part --parallel $NIX_BUILD_CORES
    done

    runHook postBuild
  '';

  # The app looks for these folders under build/, as in a source checkout.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/{openxr_layer,steamvr_driver}
    cp -r build/openxr_layer/eyetrackvr_openxr_layer $out/openxr_layer/
    cp -r build/steamvr_driver/eyetrackvr $out/steamvr_driver/

    runHook postInstall
  '';

  meta = {
    description = "OpenXR layer and SteamVR driver that expose EyeTrackVR's gaze to games";
    homepage = "https://github.com/EyeTrackVR/EyeTrackVR";
    inherit license;
    maintainers = with lib.maintainers; [ toasteruwu ];
    platforms = [ "x86_64-linux" ];
  };
}
