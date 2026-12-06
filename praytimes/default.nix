{
  pkgs,
  config,
  lib,
  praytimes,
  ...
}:
let
  enablePraytimes = config.userConfiguration.enablePraytimes;
  praytimes-kit = praytimes.packages.${pkgs.stdenv.hostPlatform.system}.praytimes-kit;
  adhanFile = ./adhan.mp3;
  playAdhan = "${pkgs.vlc}/bin/vlc ${adhanFile}";
  configFile = pkgs.writeTextFile {
    name = "praytimes.json";
    destination = "/etc/praytimes/praytimes.json";
    text = builtins.toJSON {
      location = with config.location; {
        inherit latitude;
        inherit longitude;
      };
      parameters = {
        method = "Tehran";
      };
      commands = [
        {
          praytime = "dhuhr";
          time_diff = 300;
          cmd = ''
            notify-send adhan "its time for dhuhr prayer ( it was at $TIME )"
            task add tag:chore namaz due:1hrs
          '';
        }
        {
          praytime = "dhuhr";
          time_diff = 0;
          cmd = playAdhan;
        }
        {
          praytime = "maghrib";
          time_diff = 300;
          cmd = ''
            notify-send adhan "Its time for maghrib prayer (it was at $TIME )"
            task add tag:chore namaz due:1hrs
          '';
        }
        {
          praytime = "maghrib";
          time_diff = 0;
          cmd = playAdhan;
        }
        {
          praytime = "sunset";
          time_diff = -480;
          cmd = ''notify-send sunset "Its nearly sunset expect it on ($TIME) "'';
        }
        {
          praytime = "midnight";
          time_diff = -480;
          cmd = ''notify-send midnight "Its nearly midnight expect it on ($TIME) "'';
        }
      ];

    };
  };
in
lib.mkIf enablePraytimes {
  # The waybar prayer module (gui/waybar.nix) runs `next` against this file.
  nixpkgs.config.packageOverrides = pkgs: {
    praytimes-config = configFile;
  };

  systemd.user.services.praytimes = {
    enable = true;
    description = "praytimes";
    environment = {
      PRAYTIMES_LOG = "info";
      DISPLAY = ":0";
    };
    path = [
      pkgs.bashInteractive
      pkgs.libnotify
      pkgs.dbus
      pkgs.taskwarrior3
    ];
    wantedBy = [ "default.target" ];
    restartTriggers = [ configFile ];
    serviceConfig = {
      Restart = "always";
      ExecStart = "${praytimes-kit}/bin/praytimes-kit daemon ${configFile}/etc/praytimes/praytimes.json";
    };
  };
  environment.systemPackages = [ praytimes-kit ];

  environment.shellAliases.pt = "${praytimes-kit}/bin/praytimes-kit calculate --config  ${configFile}/etc/praytimes/praytimes.json";

  environment.shellAliases.pn = "${praytimes-kit}/bin/praytimes-kit next --config  ${configFile}/etc/praytimes/praytimes.json";
}
