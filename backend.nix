{ config, lib, pkgs, ... }:
let
  dotnet = pkgs.dotnet-aspnetcore_10;
  url = "http://[::1]:5000";
  path = "/srv/backend/VizsgaremekBackend.dll";
in {
  users.users.backend = { isSystemUser = true; group = "backend"; };
  users.groups.backend = {};

  systemd.tmpfiles.rules = [ "d /srv/backend 0755 deploy users -" ];

  systemd.services.backend = {
    description = "Backend";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    environment = {
      DOTNET_ROOT = "${dotnet}/share/dotnet";
      ASPNETCORE_URLS = url;
      ASPNETCORE_ENVIRONMENT = "Production";
      DOTNET_CLI_TELEMETRY_OPTOUT = "1";
      VizsgaremekConnectionString = "Host=/run/postgresql;Database=backend";
      S3__ServiceUrl = "http://localhost:8333";
      S3__AccessKey = "backend";
      S3__SecretKey = "backendkey";
      S3__Bucket =  "vizsgaremek";
      S3__SocketPath =  "/run/seaweedfs/s3.sock";
    };
    serviceConfig = {
      ExecStart = "${dotnet}/bin/dotnet ${path}";
      WorkingDirectory = "/srv/backend";
      User = "backend";
      Group = "backend";
      SupplementaryGroups = [ "seaweed-s3" ];
      Restart = "always";
      RestartSec = 5;
      EnvironmentFile = "-/etc/backend.env";   # secrets, root-owned, mode 600
      StateDirectory = "backend";             # /var/lib/backend for writable data
      # hardening
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
    };
  };
}
