{ config, lib, pkgs, ... }:

{
  virtualisation.docker.enable = true;
  
  virtualisation.oci-containers.backend = "docker";
  
  environment.etc."seaweedfs/s3.json".text = builtins.toJSON {
    identities = [{
      name = "backend";
      credentials = [{ accessKey = "devkey"; secretKey = "devsecret"; }];
      actions = [ "Read" "Write" "List" "Tagging" ];
    }];
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/seaweedfs 0750 root root -"
    "d /var/lib/seaweedfs-admin 0750 root root -"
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
    ];
    volumes = [
      "/var/lib/seaweedfs:/data"
      "/etc/seaweedfs/s3.json:/etc/seaweedfs/s3.json:ro"
    ];
    ports = [
      "127.0.0.1:8333:8333"   # S3 API
      "127.0.0.1:8888:8888"   # filer UI
      "127.0.0.1:9333:9333"   # master UI
      "127.0.0.1:23646:23646"   # admin UI (published here, served by the admin container)
    ];
  };

  virtualisation.oci-containers.containers.seaweedfs-admin = {
    image = "chrislusf/seaweedfs:latest";   # keep the same tag as above
    dependsOn = [ "seaweedfs" ];
    cmd = [
      "admin"
      "-master=172.17.0.2:9333"
      "-port=23646"
      "-ip=0.0.0.0"
      "-adminPassword=devadmin"
      "-dataDir=/data"
    ];
    volumes = [ "/var/lib/seaweedfs-admin:/data" ];
    extraOptions = [ "--network=container:seaweedfs" ];
  };

}
