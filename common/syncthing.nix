{ config, ... }:
let
  host = config.networking.hostName;
in
{
  age.secrets = {
    "syncthing-cert.pem" = {
      file = ../secrets/${host}/syncthing-cert.pem.age;
      owner = "aki";
      group = "users";
    };
    "syncthing-key.pem" = {
      file = ../secrets/${host}/syncthing-key.pem.age;
      owner = "aki";
      group = "users";
    };
  };

  home-manager.users.aki = {
    services.syncthing = {
      enable = true;
      cert = config.age.secrets."syncthing-cert.pem".path;
      key = config.age.secrets."syncthing-key.pem".path;

      settings = {
        options.urAccepted = -1;

        devices.nixos-homeserver = {
          id = "RS27JXG-A7XLZI7-MWOB2IN-KGOFK2X-WIS2IGT-P55PFYF-GICET3C-H7YBQAU";
          addresses = [
            "tcp://toasteruwu.com:22000"
            "dynamic"
          ];
        };

        folders.desktop-wallpapers = {
          path = "~/Pictures/Backgrounds";
          label = "Desktop Wallpapers";
          devices = [ "nixos-homeserver" ];
        };
      };
    };
  };
}
