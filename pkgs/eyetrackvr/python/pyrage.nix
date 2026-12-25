{
  lib,
  buildPythonPackage,
  fetchPypi,
  rustPlatform,
}:

buildPythonPackage rec {
  pname = "pyrage";
  version = "1.4.0";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-VFvxiOjSF+yIwyvI6L9WAmyMCxsfltJojO3xQnqw6Cc=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-K1oLDniqOQeLMPAj8WYf4wGuNE4teqxsXWnpPJubNlQ=";
  };

  nativeBuildInputs = with rustPlatform; [
    cargoSetupHook
    maturinBuildHook
  ];

  pythonImportsCheck = [ "pyrage" ];

  meta = {
    description = "Python bindings for rage, the Rust implementation of age";
    homepage = "https://github.com/woodruffw/pyrage";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ toasteruwu ];
  };
}
