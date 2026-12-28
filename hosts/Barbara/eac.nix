{
  pkgs,
  lib,
  config,
  nix-gaming-edge,
  ...
}:
{
  imports = [
    nix-gaming-edge.nixosModules.eac-cachyos
    nix-gaming-edge.nixosModules.epic-games-launcher
  ];

  boot.eac-cachyos = {
    enable = true;
    replaceLoaders = true; # The normal entry needs a signed loader too once Secure Boot is on
    service.enable = true;
    service.users = [ "aki" ];
  };

  # Secure Boot refuses our own kernels unsigned, the EAC kernel must keep only its CachyOS signature
  boot.loader.systemd-boot.extraInstallCommands = ''
    if [ -e /var/lib/sbctl/keys/db/db.key ]; then
      for kernel in ${config.boot.loader.efi.efiSysMountPoint}/EFI/nixos/*-bzImage.efi; do
        case "$kernel" in
          *linux-cachyos-eac*) ;;
          *) ${lib.getExe pkgs.sbctl} sign "$kernel" ;;
        esac
      done
    fi
  '';

  specialisation.eac.configuration = {
    programs.epic-games-launcher.enable = true;
    programs.epic-games-launcher.extraEnv.XR_RUNTIME_JSON = "/dev/null"; # Monado needs Vulkan extensions Proton lacks, which breaks Direct3D
    boot.kernelModules.v4l2loopback = lib.mkForce false; # Unsigned, cannot load here
    boot.initrd.kernelModules.amdgpu = lib.mkForce false; # Keeps the GPU firmware out of the initrd to save ESP space
  };
}
