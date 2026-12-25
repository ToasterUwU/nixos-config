{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  openvr,
}:

buildPythonPackage rec {
  pname = "openvr";
  version = "2.18.401";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-b+vwMFUjVx4zSj6thfsAVmclsPCIC4SANfIajhhulMs=";
  };

  # Use nixpkgs' OpenVR library instead of the bundled prebuilt ones.
  postPatch = ''
    find src/openvr \( -name '*.so' -o -name '*.dll' -o -name '*.dylib' \) -delete
    substituteInPlace src/openvr/__init__.py \
      --replace-fail 'resource_filename("openvr", _openvr_lib_name)' \
                     '"${lib.getLib openvr}/lib/libopenvr_api.so"'
  '';

  build-system = [ setuptools ];

  pythonImportsCheck = [ "openvr" ];

  meta = {
    description = "Unofficial Python bindings for Valve's OpenVR SDK";
    homepage = "https://github.com/cmbruns/pyopenvr";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ toasteruwu ];
    platforms = lib.platforms.linux;
  };
}
