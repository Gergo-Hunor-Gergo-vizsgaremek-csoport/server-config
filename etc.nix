{ config, lib, pkgs, ... }:

{
    boot.loader.grub.enable = true;
    boot.initrd.services.lvm.enable = true;

    networking.hostName = "vizsgaremek";
    networking.useDHCP = false;
    networking.networkmanager = {
      enable = true;
      settings.main.no-auto-default = "*";
      ensureProfiles.profiles.wan = {
        connection = {
          id = "wan";
          type = "ethernet";
          autoconnect = "true";
        };
        ethernet.mac-address = "08:48:67:80:6b:6a";
        ipv4 = {
          method = "manual";
          address1 = "217.144.53.12/24,217.144.53.254";
          dns = "87.229.77.5;79.172.210.5;9.9.9.9;1.1.1.1;";
        };
        ipv6 = {
          method = "manual";
          address1 = "2a02:c647:0:ff::4c/120,2a02:c647:0:ff::1";
          dns = "2620:fe::fe;2620:fe::9;2606:4700:4700::1111;";
        };
      };
    };
}
