{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  tkinter,
}:

buildPythonPackage rec {
  pname = "etvr-ttk-theme";
  version = "2.7.0";
  pyproject = true;

  src = fetchPypi {
    pname = "etvr_ttk_theme";
    inherit version;
    hash = "sha256-+EdyadsM+Q7Qq0ziVI1/Ab9En/UR8u4eNr3FkVPDgqs=";
  };

  build-system = [ setuptools ];

  dependencies = [ tkinter ];

  pythonImportsCheck = [ "sv_ttk" ];

  meta = {
    description = "EyeTrackVR's fork of the Sun Valley ttk theme";
    homepage = "https://github.com/prohurtz/ETVR-ttk-theme";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ toasteruwu ];
  };
}
