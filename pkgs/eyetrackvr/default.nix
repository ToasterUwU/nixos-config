{
  lib,
  stdenvNoCC,
  callPackage,
  fetchFromGitHub,
  python3,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  nix-update-script,
  qt6,
  dejavu_fonts,
  espeak-ng,
  pulseaudio,
  openvr,
  xdg-utils,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "eyetrackvr";
  version = "3.1.1";

  src = fetchFromGitHub {
    owner = "EyeTrackVR";
    repo = "EyeTrackVR";
    tag = "EyeTrackApp-${finalAttrs.version}";
    fetchLFS = true; # the ONNX models
    hash = "sha256-/kcOYNkvMDI724PNRkNTUU5eyJDYECBFo+2JMnVDnTI=";
  };

  # "Run in background" writes an autostart entry, which must not point at a store path that gets garbage collected.
  postPatch = ''
    substituteInPlace eyetrackapp/utils/login_autostart.py \
      --replace-fail 'return [binary, entry, BACKGROUND_ARG]' 'return ["eyetrackvr", BACKGROUND_ARG]'

    # Font of the in-VR dashboard
    substituteInPlace eyetrackapp/ovr/vr_dashboard.py \
      --replace-fail /usr/share/fonts/truetype/dejavu/DejaVuSans.ttf ${dejavu_fonts}/share/fonts/truetype/DejaVuSans.ttf

    if ! grep -qF 'download/v${finalAttrs.passthru.calibration-overlay.version}"' packaging/fetch_overlay.py; then
      echo "upstream pins another overlay version; update calibration-overlay.nix" >&2
      exit 1
    fi
  '';

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
    qt6.wrapQtAppsHook
  ];

  # For the embedded browser window that verifies contributions.
  buildInputs = [
    qt6.qtbase
    qt6.qtwayland
    qt6.qtwebengine
  ];

  dontConfigure = true;
  dontWrapQtApps = true;

  buildPhase = ''
    runHook preBuild
    ${finalAttrs.passthru.pythonEnv.interpreter} -m compileall -q --invalidation-mode unchecked-hash eyetrackapp
    runHook postBuild
  '';

  # Same layout as a source checkout, which is what the app expects when it is not a PyInstaller bundle.
  installPhase = ''
    runHook preInstall

    app=$out/share/eyetrackvr
    mkdir -p $app/overlay
    cp -r eyetrackapp $app/
    ln -s ${finalAttrs.passthru.calibration-overlay}/libexec/eyetrackvr-overlay $app/overlay/linux
    ln -s ${finalAttrs.passthru.native} $app/build

    install -Dm644 eyetrackapp/assets/images/logo.png \
      $out/share/icons/hicolor/256x256/apps/eyetrackvr.png

    runHook postInstall
  '';

  # qtWrapperArgs is only complete after the fixup hooks ran.
  postFixup = ''
    makeWrapper ${finalAttrs.passthru.pythonEnv.interpreter} $out/bin/eyetrackvr \
      "''${qtWrapperArgs[@]}" \
      --add-flags $out/share/eyetrackvr/eyetrackapp/eyetrackapp.py \
      --suffix PATH : ${
        lib.makeBinPath [
          espeak-ng # spoken data collection prompts
          pulseaudio # paplay, for sounds
          xdg-utils
        ]
      }
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "eyetrackvr";
      exec = "eyetrackvr";
      icon = "eyetrackvr";
      desktopName = "EyeTrackVR";
      comment = "Open-source, affordable VR eye tracking";
      categories = [
        "Game"
        "Utility"
      ];
      startupWMClass = "eyetrackvr";
    })
  ];

  passthru = {
    calibration-overlay = callPackage ./calibration-overlay.nix { };
    native = callPackage ./native.nix {
      inherit (finalAttrs) src version;
      inherit (finalAttrs.meta) license;
    };

    pythonEnv = python3.withPackages (
      ps: with ps; [
        colorama
        numba
        numpy
        onnxruntime
        opencv-python
        pillow
        pydantic
        pyserial
        python-osc
        pywebview
        requests
        tkinter
        typing-extensions
        (ps.callPackage ./python/etvr-ttk-theme.nix { })
        (ps.callPackage ./python/openvr.nix { inherit openvr; })
        (ps.callPackage ./python/pye3d.nix { })
        (ps.callPackage ./python/pyrage.nix { })
      ]
    );

    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^EyeTrackApp-(\\d+\\.\\d+\\.\\d+)$"
      ];
    };
  };

  meta = {
    description = "Affordable VR eye tracking app";
    homepage = "https://github.com/EyeTrackVR/EyeTrackVR";
    changelog = "https://github.com/EyeTrackVR/EyeTrackVR/releases/tag/${finalAttrs.src.tag}";
    license = {
      fullName = "Babble Software Distribution License 1.0";
      url = "https://github.com/EyeTrackVR/EyeTrackVR/blob/${finalAttrs.src.tag}/LICENSE";
      free = false;
      redistributable = false;
    };
    maintainers = with lib.maintainers; [ toasteruwu ];
    mainProgram = "eyetrackvr";
    platforms = [ "x86_64-linux" ];
  };
})
