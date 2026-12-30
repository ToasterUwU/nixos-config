{
  config,
  lib,
  pkgs,
  ...
}:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "Gertrude";

  # CPU is too weak, use remote builders instead (override with --max-jobs auto)
  nix.settings.max-jobs = 0;

  # Skip the upgrade if there is no internet or builder after a few minutes
  systemd.services.nixos-upgrade.serviceConfig.ExecCondition =
    pkgs.writeShellScript "wait-for-builders" ''
      for _ in {1..24}; do
        if ${lib.getExe pkgs.curl} --silent --head --max-time 5 --output /dev/null https://api.github.com; then
          for builder in ${lib.concatMapStringsSep " " (m: m.hostName) config.nix.buildMachines}; do
            if ${pkgs.coreutils}/bin/timeout 3 ${pkgs.runtimeShell} -c "</dev/tcp/$builder/22"; then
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
