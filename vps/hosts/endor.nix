{
  pkgs,
  config,
  lib,
  ...
}:
let
  sshKeys = import ../ssh-keys.nix;
in
{
  vps = {
    # temp: disable auto update because
    # pocket id has a breaking change
    webhook.enable = false;
    autoUpdate.enable = false;

    nixosFlakeHost = "endor";
    secrets.sopsFile = ../../secrets/endor.enc.yaml;
    nixStorage.enable = true;
    pocketId.enable = true;
    gatus = {
      enable = true;
      domain = "status.titusio.net";
      auth = {
        enable = true;
        clientId = "faa246bf-1c4f-49a6-98a3-db3ae538800b";
      };
      ntfy.enable = true;
      settings = {
        endpoints = [
          {
            name = "titusio.net";
            url = "https://titusio.net";
            conditions = [
              "[STATUS] == 200"
              "[BODY] == I was hoping for Kenobi"
            ];
            alerts = [ { type = "ntfy"; } ];
          }
        ];
      };
    };
    proxy.enable = true;
  };

  services.caddy.virtualHosts."nextcloud.titusio.net".extraConfig = ''
    header {
      Strict-Transport-Security "max-age=15552000; includeSubDomains"
    }
    # scarif tailscale ip
    reverse_proxy 100.118.60.94:30027
  '';

  networking.firewall.allowedTCPPorts = [
    22
    80
    443
  ];

  boot.loader.grub = {
    # no need to set devices, disko will add all devices that have a EF02 partition to the list already
    # devices = [ ];
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  networking.hostName = "endor";

  users.users.root = {
    openssh.authorizedKeys.keys = sshKeys;
  };

  users.users.titus = {
    isNormalUser = true;
    description = "titus";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    openssh.authorizedKeys.keys = sshKeys;
  };

  system.stateVersion = "26.05";
}
