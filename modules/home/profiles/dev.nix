{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkDefault;
in
{
  options.myHome.profiles.dev.enable =
    lib.mkEnableOption "common CLI and development tooling shared by all hosts";

  # Everything is mkDefault so a host can still turn individual pieces off.
  config = lib.mkIf config.myHome.profiles.dev.enable {
    myHome = {
      dev = {
        ai.enable = mkDefault true;
        docker.enable = mkDefault true;
        dotnet.enable = mkDefault true;
        go.enable = mkDefault true;
        nix.enable = mkDefault true;
        node.enable = mkDefault true;
        python.enable = mkDefault true;
      };

      programs = {
        herdr-core.enable = mkDefault true;
        impurity.enable = mkDefault true;
        jujutsu.enable = mkDefault true;
        neovim.enable = mkDefault true;
        starship.enable = mkDefault true;
        tmux.enable = mkDefault true;
        utils.enable = mkDefault true;
        zoxide.enable = mkDefault true;
        zsh.enable = mkDefault true;
      };
    };
  };
}
