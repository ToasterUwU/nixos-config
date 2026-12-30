{
  config,
  lib,
  pkgs,
  ...
}:
let
  builders = map (m: m.hostName) config.nix.buildMachines;

  # Only accepts the pinned host keys, so other devices with the same local IP don't count
  reachableDirectly = pkgs.writeShellScript "reachable-directly" ''
    ${config.programs.ssh.package}/bin/ssh -n -F none -i /etc/ssh/ssh_host_ed25519_key \
      -o BatchMode=yes -o ConnectTimeout=2 -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/dev/null \
      "root@$1" true 2> /dev/null
  '';
in
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "Gertrude";

  # CPU is too weak, use remote builders instead (override with --max-jobs auto)
  nix.settings.max-jobs = 0;

  # Fall back to a hop over the NAS, has to come before the timeouts in common/build-machines.nix
  programs.ssh.extraConfig = lib.mkBefore ''
    Match localuser root host ${lib.concatStringsSep "," builders} !exec "${reachableDirectly} %h"
      ProxyJump Aki@toasteruwu.com
      ConnectTimeout 20
    Match localuser root host toasteruwu.com
      IdentityFile ${config.age.secrets."aki-id_ed25519".path}
      ConnectTimeout 10
      BatchMode yes
    Match all
  '';

  # Skip the upgrade if there is no internet or builder after a few minutes
  systemd.services.nixos-upgrade.serviceConfig.ExecCondition =
    pkgs.writeShellScript "wait-for-builders" ''
      while (( SECONDS < 180 )); do
        if ${lib.getExe pkgs.curl} --silent --head --max-time 5 --output /dev/null https://api.github.com; then
          for builder in ${lib.concatStringsSep " " builders}; do
            if ${config.programs.ssh.package}/bin/ssh -i /etc/ssh/ssh_host_ed25519_key "root@$builder" true; then
              exit 0
            fi
          done
        fi
        ${pkgs.coreutils}/bin/sleep 5
      done

      echo "No internet or no builder reachable, skipping the upgrade"
      exit 1
    '';
}
