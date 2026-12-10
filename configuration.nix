{ config, lib, pkgs, ... }:
{
    imports = [
      ./packages.nix
      ./etc.nix
      ./nginx.nix
      ./backend.nix
      ./postgres.nix
      ./seaweedfs.nix
      ./ssh.nix
      ./fail2ban.nix
      ./firewall.nix
    ];

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    nix.settings.trusted-users = [ "root" "@wheel" ];

    system.stateVersion = "27.05";


}
