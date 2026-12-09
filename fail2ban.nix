{ config, lib, pkgs, ... }:

{
    services.fail2ban = {
      enable = true;
      maxretry = 5;
      bantime = "1h";
      ignoreIP = [
        "127.0.0.1/8"
        "::1"
      ];
    
      bantime-increment = {
        enable = true;        # repeat offenders get longer bans
        multipliers = "1 2 4 8 16 32 64";
        maxtime = "168h";     # cap at 1 week
        overalljails = true;  # count offenses across all jails
      };

      jails = {
	sshd.settings = {
	  mode = "aggressive";   # also catches pre-auth failures
	  maxretry = 6;
	};
      };
    };
}
