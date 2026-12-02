{ config, lib, pkgs, ... }:
{
    imports = [
      ./packages.nix
      ./etc.nix
      ./nginx.nix
      ./backend.nix
    ];
}
