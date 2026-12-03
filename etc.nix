{ config, lib, pkgs, ... }:

{
    boot.loader.grub.enable = true;
    boot.initrd.services.lvm.enable = true;

    networking.hostName = "vizsgaremek";

    networking.networkmanager = {
      enable = true;
    };

    #users

}
