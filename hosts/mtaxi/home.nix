{ pkgs, ... }:
{
  home-manager.users.youmin.myHome = {
    dev.dotnet.sdk =
      with pkgs.dotnetCorePackages;
      combinePackages [
        sdk_10_0
        sdk_6_0
      ];

    profiles.dev.enable = true;

    programs = {
      git.directoryUsers."/home/youmin/tmc" = {
        name = "youmin1017";
        email = "youmin.wu@mobile.com.tw";
      };
      tmux.terminal = "xterm-256color";
    };
  };
}
