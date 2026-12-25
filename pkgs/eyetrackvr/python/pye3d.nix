{
  lib,
  buildPythonPackage,
  fetchPypi,
  cmake,
  cython,
  eigen,
  msgpack,
  ninja,
  numpy,
  opencv-python,
  scikit-build,
  setuptools,
  setuptools-scm,
  sortedcontainers,
}:

buildPythonPackage rec {
  pname = "pye3d";
  version = "0.3.2";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-Enk90LKSZTklLWsrqd9rDBd0lHoAdmGywWcO9zyQUzk=";
  };

  build-system = [
    cmake
    cython
    ninja
    numpy
    scikit-build
    setuptools
    setuptools-scm
  ];

  # scikit-build runs CMake itself.
  dontUseCmakeConfigure = true;

  buildInputs = [ eigen ];

  dependencies = [
    msgpack
    numpy
    opencv-python
    sortedcontainers
  ];

  pythonImportsCheck = [ "pye3d.detector_3d" ];

  meta = {
    description = "3D eye model and pupil detector by Pupil Labs";
    homepage = "https://github.com/pupil-labs/pye3d-detector";
    license = lib.licenses.unfree; # LICENSE says "All Rights Reserved"
    maintainers = with lib.maintainers; [ toasteruwu ];
  };
}
