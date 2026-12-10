{
  home-manager.users.youmin.myHome = {
    dev.dotnet.versions = [
      "10"
      # "6"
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
