{ config, lib, pkgs, ... }:
{
    imports = [
      ./packages.nix
      ./etc.nix
      ./nginx.nix
      ./backend.nix
      ./postgres.nix
      ./seaweedfs.nix
    ];

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    system.stateVersion = "27.05";


}
