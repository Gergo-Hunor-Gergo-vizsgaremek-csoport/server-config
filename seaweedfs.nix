{ config, lib, pkgs, ... }:

{
  virtualisation.docker.enable = true;
  
  virtualisation.oci-containers.backend = "docker";
  
  environment.etc."seaweedfs/s3.json".text = builtins.toJSON {
    identities = [{
      name = "backend";
      credentials = [{ accessKey = "backend"; secretKey = "backendkey"; }];
      actions = [ "Admin" "Read" "Write" "List" "Tagging" ];
    }];
  };

  users.groups.seaweed-s3.gid = 990;#membership required for s3 acces

  systemd.tmpfiles.rules = [
    "d /var/lib/seaweedfs 0750 root root -"
    "d /var/lib/seaweedfs-admin 0750 root root -"
    "d /run/seaweedfs 2770 1000 seaweed-s3 -"
  ];

  virtualisation.oci-containers.containers.seaweedfs = {
    image = "chrislusf/seaweedfs:latest";   # pin a version tag once things work
    cmd = [
      "server"
      "-dir=/data"
      "-master.volumeSizeLimitMB=256"
      "-volume.max=100"
      "-filer"
      "-s3"
      "-s3.config=/etc/seaweedfs/s3.json"
      "-s3.localSocket=/run/seaweedfs/s3.sock"
    ];
    volumes = [
      "/var/lib/seaweedfs:/data"
      "/etc/seaweedfs/s3.json:/etc/seaweedfs/s3.json:ro"
      "/run/seaweedfs:/run/seaweedfs"
    ];
    extraOptions = [ "--network=none" "--group-add=990" ];
  };

  systemd.services.docker-seaweedfs.serviceConfig.ExecStartPost =
  pkgs.writeShellScript "seaweed-sock-perms" ''
    for i in $(seq 1 60); do
      if [ -S /run/seaweedfs/s3.sock ]; then
        chmod 660 /run/seaweedfs/s3.sock
        exit 0
      fi
      sleep 1
    done
    echo "s3.sock did not appear" >&2
    exit 1
  '';

}
