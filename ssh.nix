
{ config, lib, pkgs, ... }:

{
    services.openssh = {
      enable = true;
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

    users.users.admin = {
	isNormalUser = true;

	extraGroups = [
	    "wheel"
	    "ssh-users"
	];
    };

    users.users.deploy = {
	isNormalUser = true;

	extraGroups = [
	    "ssh-users"
	];
    };

}
