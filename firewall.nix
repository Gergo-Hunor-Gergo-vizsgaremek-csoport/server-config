{ config, lib, pkgs, ... }:

{
    networking = {
      nftables.enable = true;
      firewall = {
        logRefusedConnections = false;      # reduces log noise
      };
    };

    boot.kernel.sysctl = {
      "net.ipv4.conf.all.accept_redirects" = 0;
      "net.ipv4.conf.default.accept_redirects" = 0;
      "net.ipv6.conf.all.accept_redirects" = 0;
      "net.ipv6.conf.default.accept_redirects" = 0;
    };
}
