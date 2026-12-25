{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  openvr,
  openxr-loader,
  stb,
  vulkan-headers,
  vulkan-loader,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "eyetrackvr-calibration-overlay";
  # Keep in sync with packaging/fetch_overlay.py in EyeTrackVR.
  version = "0.5.2";

  # The only submodule is the OpenVR SDK with prebuilt libraries; nixpkgs' is used instead.
  src = fetchFromGitHub {
    owner = "EyeTrackVR";
    repo = "EyeTrackVR-Calibration-Overlay";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OrV08vjG3j7odM8nW0h2pHsec5NL8RQQZVDKYw27AwM=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail '"''${OPENVR_SDK_DIR}/bin/linux64/libopenvr_api.so"' '"${lib.getLib openvr}/lib/libopenvr_api.so"' \
      --replace-fail '"''${OPENVR_SDK_DIR}/headers/openvr.h"' '"${lib.getDev openvr}/include/openvr/openvr.h"' \
      --replace-fail '"''${OPENVR_SDK_DIR}/headers"' '"${lib.getDev openvr}/include/openvr"'
  '';

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    openvr
    openxr-loader
    stb
    vulkan-headers
    vulkan-loader
  ];

  cmakeFlags = [
    (lib.cmakeBool "ETVR_BUILD_TESTS" false)
    (lib.cmakeFeature "STB_INCLUDE_DIR" "${stb}/include/stb")
  ];

  # Upstream's install step bundles the shared libraries. The overlay finds its assets next to its binary.
  installPhase = ''
    runHook preInstall

    install -Dm755 EyeTrackVR-Overlay -t $out/libexec/eyetrackvr-overlay
    cp -r assets $out/libexec/eyetrackvr-overlay/

    runHook postInstall
  '';

  meta = {
    description = "In-VR calibration overlay for EyeTrackVR";
    homepage = "https://github.com/EyeTrackVR/EyeTrackVR-Calibration-Overlay";
    license = with lib.licenses; [
      mit
      ofl # bundled Open Sans font
    ];
    maintainers = with lib.maintainers; [ toasteruwu ];
    platforms = [ "x86_64-linux" ];
  };
})
