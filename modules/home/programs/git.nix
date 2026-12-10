{
  config,
  lib,
  ...
}:
{
  options.myHome.programs.git = {
    enable = lib.mkEnableOption "git configuration";
    user = {
      name = lib.mkOption {
        description = "Username for Git commits";
        type = lib.types.nullOr lib.types.str;
        default = null;
      };
      email = lib.mkOption {
        description = "Email address for Git commits";
        type = lib.types.nullOr lib.types.str;
        default = null;
      };
    };
    directoryUsers = lib.mkOption {
      description = "Per-directory Git identity overrides, keyed by directory path";
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            name = lib.mkOption { type = lib.types.str; };
            email = lib.mkOption { type = lib.types.str; };
          };
        }
      );
      default = { };
      example = {
        "/home/youmin/work" = {
          name = "me";
          email = "me@work.com";
        };
      };
    };
  };

  config = lib.mkIf config.myHome.programs.git.enable {
    programs = {
      git = {
        enable = true;
        settings = {
          lfs.enable = true;
          user = {
            name = config.myHome.programs.git.user.name;
            email = config.myHome.programs.git.user.email;
          };
          init.defaultBranch = "main";
          push.autoSetupRemote = true;
          pull.rebase = true;
          alias = {
            # common aliases
            br = "branch";
            co = "checkout";
            st = "status";
            ls = "log --pretty=format:\"%C(yellow)%h%Cred%d\\\\ %Creset%s%Cblue\\\\ [%cn]\" --decorate";
            ll = "log --pretty=format:\"%C(yellow)%h%Cred%d\\\\ %Creset%s%Cblue\\\\ [%cn]\" --decorate --numstat";
            cm = "commit -m";
            ca = "commit -am";
            dc = "diff --cached";
            amend = "commit --amend -m";

            # aliases for submodule
            update = "submodule update --init --recursive";
            foreach = "submodule foreach";
          };
        };
        includes = lib.mapAttrsToList (dir: user: {
          condition = "gitdir:${lib.removeSuffix "/" dir}/";
          contents.user = { inherit (user) name email; };
        }) config.myHome.programs.git.directoryUsers;
        ignores = [
          ".DS_Store"
          "Thumbs.db"
          ".idea"
          # Playwright MCP (user scope) writes snapshots and screenshots into the current project
          ".playwright-mcp/"
        ];
      };

      delta = {
        enable = true;
        enableGitIntegration = true;
        options = {
          features = "side-by-side";
        };
      };
    };
  };
}
