{ config, lib, pkgs, ... }:

{
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18; # data must be migrated manualy on update

    enableTCPIP = false;  # default; unix socket only

    settings = {
      listen_addresses = lib.mkForce "";  # explicitly no TCP
      unix_socket_directories = "/run/postgresql";
    };

    ensureDatabases = [ "backend" ];
    ensureUsers = [
      {
        name = "backend";
        ensureDBOwnership = true;  # user name must equal db name
      }
    ];

    # Peer auth only: DB role must match the OS user
    authentication = lib.mkForce ''
      #type database  DBuser  auth-method
      local all       all     peer
    '';
  };
}
