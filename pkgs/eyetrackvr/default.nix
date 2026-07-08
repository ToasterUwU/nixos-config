{
  lib,
  python3Packages,
  fetchFromGitHub,
  fetchPypi,
  eigen,
}:

let
  pypkgs = python3Packages;

  pye3d = pypkgs.buildPythonPackage rec {
    pyproject = true;

    pname = "pye3d";
    version = "0.3.2";

    build-system = [
      pypkgs.ninja
      pypkgs.cmake
      pypkgs.scikit-build
      pypkgs.setuptools-scm
      pypkgs.cython
    ];

    # We need this to stop cmakeConfigurePhase from coming in and ruining things for us
    dontUseCmakeConfigure = true;

    buildInputs = [
      eigen
    ];

    dependencies = [
      pypkgs.opencv-python
      pypkgs.numpy
      pypkgs.msgpack
      pypkgs.msgpack-numpy
      pypkgs.sortedcontainers
    ];

    src = fetchPypi {
      inherit pname version;
      hash = "sha256-Enk90LKSZTklLWsrqd9rDBd0lHoAdmGywWcO9zyQUzk=";
    };
  };
in
pypkgs.buildPythonApplication rec {
  pyproject = true;
  build-system = with pypkgs; [
    poetry-core
    setuptools
    wheel
  ];

  doCheck = false;

  pythonRelaxDeps = true;
  pythonRemoveDeps = [
    "taskipy"
    "winotify"
    "pywinstyles"
    "pygrabber"
    "onnxruntime-gpu"
  ];

  pname = "EyeTrackVR";
  version = "0.3.0-BETA-6";

  src = fetchFromGitHub {
    owner = "EyeTrackVR";
    repo = "EyeTrackVR";
    rev = "EyeTrackApp-${version}";
    hash = "sha256-paqY3Qs0btdjuDx6an8VgPEuch49f0M4VW9sVd10Zmc=";
  };

  dependencies = [
    pypkgs.python-osc
    pypkgs.requests
    pypkgs.opencv4
    pypkgs.opencv-python
    pypkgs.numpy
    pye3d
    pypkgs.sv-ttk
    pypkgs.pydantic
    pypkgs.scikit-image
    pypkgs.scikit-learn
    pypkgs.pyserial
    pypkgs.onnxruntime
    pypkgs.colorama
    pypkgs.pytest
    pypkgs.pytest-cov
    pypkgs.psutil
    pypkgs.numba
    pypkgs.matplotlib
  ];

  postPatch = ''
    # Patching to store settings in XDG compliant manner
    python3 -c '
from pathlib import Path
p = Path("EyeTrackApp/config.py")
content = p.read_text()
content = "from pathlib import Path\n" + content
content = content.replace(
    "CONFIG_FILE_NAME: str = \"eyetrack_settings.json\"",
    "CONFIG_FILE_NAME = Path.home() / \".config\" / \"EyeTrackVR\" / \"eyetrack_settings.json\"; CONFIG_FILE_NAME.parent.mkdir(parents=True, exist_ok=True)"
).replace(
    "BACKUP_CONFIG_FILE_NAME: str = \"eyetrack_settings.backup\"",
    "BACKUP_CONFIG_FILE_NAME = Path.home() / \".config\" / \"EyeTrackVR\" / \"eyetrack_settings.backup\"; BACKUP_CONFIG_FILE_NAME.parent.mkdir(parents=True, exist_ok=True)"
)
p.write_text(content)

p2 = Path("EyeTrackApp/leap.py")
content2 = p2.read_text()
content2 = content2.replace("if sys.platform.startswith(\"linux\"):","if False: # Disabled on NixOS")
p2.write_text(content2)

p3 = Path("EyeTrackApp/utils/logging_utils.py")
content3 = p3.read_text()
content3 = content3.replace(
    "def _app_root() -> Path:\n    if getattr(sys, \"frozen\", False):\n        return Path(sys.executable).resolve().parent\n    return Path(__file__).resolve().parent.parent",
    "def _app_root() -> Path:\n    p = Path.home() / \".config\" / \"EyeTrackVR\"\n    p.mkdir(parents=True, exist_ok=True)\n    return p"
)
p3.write_text(content3)
'


    # Do an ugly sys.path hack, because imports are all wrong
    # Also contains an ugly chdir hack, because of all the relative paths in babble
    echo -e 'import sys\nimport os\nfrom pathlib import Path\nmypath = str(Path(__file__).resolve().parent)\nsys.path.append(mypath)\nconfig_dir = Path.home() / ".config" / "EyeTrackVR"\nconfig_dir.mkdir(parents=True, exist_ok=True)\nos.chdir(config_dir)\n' > EyeTrackApp/__init__.py

    # Add an entrypoint to pyproject.toml (As we do not use pyinstaller to create a bundled executable)
    # We need to add the name and version here too, since the part where it's under tool.poetry is outdated...
    echo '

    [project]
    name = "EyeTrackVR"
    version = "${lib.toLower version}"

    [project.scripts]
    "eyetrack-app" = "eyetrackvr.eyetrackapp:main"
    ' >> pyproject.toml

    # Ugly hack to get poetry to find the module
    mv EyeTrackApp eyetrackvr
  '';

  postFixup = ''
    chmod +x $out/lib/python*/site-packages/eyetrackvr/Tools/EyeTrackVR-Overlay.exe
  '';

  meta = {
    description = "Source First and *affordable* VR eye tracker platform for VRCHat via `OSC` and `UDP` protocol.";
    homepage = "https://github.com/EyeTrackVR/EyeTrackVR.git";
    license = lib.licenses.unfreeRedistributable // {
      url = "https://github.com/${src.owner}/${src.repo}/blob/${src.rev}/LICENSE";
    };
  };
}