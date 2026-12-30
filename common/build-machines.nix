{ config, lib, ... }:
let
  # Builders have to accept the SSH host keys of the other machines for root logins
  builders = {
    Barbara = {
      address = "192.168.178.100";
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEivYBAuarGiTOHscBYXP0LpG6RGCUDjzDCc/5lT+5sZ";
      # Fastest CPU and idle whenever the laptop is in use, so it gets double the work of the server
      maxJobs = 4;
      speedFactor = 2;
      extraFeatures = [ "big-parallel" ]; # Kernels and other builds that take very long
    };
    nixos-homeserver = {
      address = "192.168.178.11";
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOTQx1jhOqg3NONdcKppTz0kV3RHwsMdg7KBi6FhgKTb";
      # No big-parallel, being busy for a long time could affect the services running on it
      maxJobs = 2;
      speedFactor = 1;
      extraFeatures = [ ];
    };
  };

  # A machine should never list itself as a remote builder
  remoteBuilders = removeAttrs builders [ config.networking.hostName ];
in
{
  nix.distributedBuilds = true;
  nix.settings.builders-use-substitutes = true; # Builders download from the caches themselves

  nix.buildMachines = lib.mapAttrsToList (_: builder: {
    hostName = builder.address;
    protocol = "ssh-ng";
    sshUser = "root";
    sshKey = "/etc/ssh/ssh_host_ed25519_key";
    systems = [ "x86_64-linux" ];
    inherit (builder) maxJobs speedFactor;
    supportedFeatures = [
      "nixos-test"
      "benchmark"
      "kvm"
    ]
    ++ builder.extraFeatures;
  }) remoteBuilders;

  programs.ssh.knownHosts = lib.mapAttrs (_: builder: {
    hostNames = [ builder.address ];
    inherit (builder) publicKey;
  }) remoteBuilders;

  # Give up quickly on builders that are offline, instead of hanging or asking for a password
  programs.ssh.extraConfig = ''
    Match localuser root host ${
      lib.concatMapStringsSep "," (b: b.address) (lib.attrValues remoteBuilders)
    }
      ConnectTimeout 5
      BatchMode yes
    Match all
  '';
}
