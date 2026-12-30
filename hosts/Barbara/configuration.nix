{ ... }:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernel.sysctl."vm.swappiness" = 10;
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 64 * 1024; # x GB * 1024
    }
  ];

  system.autoUpgrade.flags = [ "-j 1" ]; # Only limits local builds, remote builders are used on top

  networking.hostName = "Barbara";
  networking.interfaces.enp16s0.wakeOnLan.enable = true;

  networking.firewall.enable = false;
}
