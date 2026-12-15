{ config, lib, pkgs, ... }:
let
  frontend = "/srv/www/frontend";
  backend = "http://[::1]:5000/";
  domain = "vizsgaremek.gergo111.hu";
in
{

  systemd.tmpfiles.rules = [
    # type path           mode user  group age
    "d ${frontend}     0755 deploy users -"
  ];

  services.nginx = {
    enable = true;

    recommendedGzipSettings  = true;
    recommendedOptimisation  = true;
    recommendedProxySettings = true;   # sets Host, X-Real-IP, X-Forwarded-For/Proto
    recommendedTlsSettings   = true;

    virtualHosts.${domain} = {
      enableACME = true;
      forceSSL   = true;
      root       = frontend;

      locations = {
        # SPA fallback: unknown routes serve index.html
        "/" = {
          tryFiles = "$uri $uri/ /index.html";
        };

        # Hashed assets from Vite: cache aggressively
        "/assets/" = {
          extraConfig = ''
            expires 1y;
            add_header Cache-Control "public, immutable";
          '';
        };

        # Don't cache index.html so deploys take effect immediately
        "= /index.html" = {
          extraConfig = ''
            add_header Cache-Control "no-cache";
          '';
        };

        # ASP.NET backend
        "/api/" = {
          proxyPass = backend;
          proxyWebsockets = true;      # handles Upgrade/Connection headers
          extraConfig = ''
            client_max_body_size 50M;
            proxy_read_timeout 60s;
          '';
        };
      };
    };
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "simon.gergely2006@gmail.com";
  };

  networking.firewall.allowedTCPPorts = [ 80 443 ];
}
