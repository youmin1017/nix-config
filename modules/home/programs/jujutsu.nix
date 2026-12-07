{
  config,
  lib,
  ...
}:
let
  cfg = config.myHome.programs.jujutsu;
in
{
  options.myHome.programs.jujutsu.enable = lib.mkEnableOption "Enable jujutsu program";

  config = lib.mkIf cfg.enable {
    programs.jujutsu = {
      enable = true;
      settings = {
        user = {
          name = config.myHome.programs.git.user.name;
          email = config.myHome.programs.git.user.email;
        };

        "--scope" = lib.mkIf (config.myHome.programs.git.directoryUsers != { }) (
          lib.mapAttrsToList (dir: user: {
            "--when".repositories = [ dir ];
            user = { inherit (user) name email; };
          }) config.myHome.programs.git.directoryUsers
        );

        aliases = {
          tug = [
            "bookmark"
            "move"
            "--from"
            "heads(::@- & bookmarks())"
            "--to"
            "@-"
          ];
        };
      };
    };
  };
}
