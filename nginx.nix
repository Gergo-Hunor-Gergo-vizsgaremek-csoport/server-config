{ config, lib, pkgs, ... }:
let
  frontend = "/srv/www/frontend";
in
{
  services.nginx = {
    enable = true;

    recommendedGzipSettings  = true;
    recommendedOptimisation  = true;
    recommendedProxySettings = true;   # sets Host, X-Real-IP, X-Forwarded-For/Proto
    recommendedTlsSettings   = true;

    # Needed for SignalR/WebSocket upgrades
    appendHttpConfig = ''
      map $http_upgrade $connection_upgrade {
        default upgrade;
        ""      close;
      }
    '';

    virtualHosts."example.com" = {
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
          proxyPass = "http://127.0.0.1:5000";
          proxyWebsockets = true;      # handles Upgrade/Connection headers
          extraConfig = ''
            client_max_body_size 50M;
            proxy_read_timeout 60s;
          '';
        };

        # Optional: SignalR hub
        # "/hubs/" = {
        #   proxyPass = "http://127.0.0.1:5000";
        #   proxyWebsockets = true;
        # };
      };
    };
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "you@example.com";
  };

  networking.firewall.allowedTCPPorts = [ 80 443 ];
}
