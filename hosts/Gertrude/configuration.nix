{ ... }:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "Gertrude";

  # CPU is too weak, use remote builders instead (override with --max-jobs auto)
  nix.settings.max-jobs = 0;
}
