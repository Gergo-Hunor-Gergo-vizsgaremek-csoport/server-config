
{ config, lib, pkgs, ... }:

{
    services.openssh = {
      enable = true;
      ports = [ 3232 ];
      openFirewall = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
	AllowGroups = [ "ssh-users" ];
	MaxAuthTries = 3;
	LoginGraceTime = 20;
	ClientAliveInterval = 300;
	ClientAliveCountMax = 2;
	X11Forwarding = false;
	AllowAgentForwarding = false;
	AllowTcpForwarding = false;
	AllowStreamLocalForwarding = false;
	LogLevel = "VERBOSE";             # logs key fingerprints on login
      };
    };

    #users

    users.groups.ssh-users = {};

    users.users.admin = {
	isNormalUser = true;

	extraGroups = [
	    "wheel"
	    "ssh-users"
	];

	openssh.authorizedKeys.keys = [
	    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEslnis87lfrGGy0Ua9HfeObXp3Qszmv29kpJDxtaOjM simon.gergely@csany-zeg.hu"
	    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP89okqXBClnsKCPXsW8FhE0ai5Gl2GyeQaXODdqHJCn simon.gergely2006@gmail.com"
	];
    };

    users.users.deploy = {
	isNormalUser = true;

	extraGroups = [
	    "ssh-users"
	];

	openssh.authorizedKeys.keys = [
	   "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIENH1rE/jTUi8TWCetfj4e5mHZTKQFowxr2QfYtwPlgL github-deploy"
	];
    };

    users.users.root.hashedPassword = "!"; # prevent root login

    security.sudo.wheelNeedsPassword = false;
    security.sudo.extraRules = [{
      users = [ "deploy" ];
      commands = [{
        command = "/run/current-system/sw/bin/systemctl restart backend.service";
        options = [ "NOPASSWD" ];
      }];
    }];

}
