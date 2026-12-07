{
  self,
  config,
  lib,
  pkgs,
  impurity,
  ...
}:
{
  options.myHome.dev.ai.enable = lib.mkEnableOption "Enable AI development tools.";

  config = lib.mkIf config.myHome.dev.ai.enable {
    home.packages = with pkgs; [
      # CLI Tools
      claude-code
      # codex
      opencode
      # gemini-cli
      github-copilot-cli
    ];

    # Link only settings.json: the rest of ~/.claude is runtime state.
    home.file.".claude/settings.json".source = impurity.link "${self}/dotfiles/claude/settings.json";

    # Dependencies
    myHome = {
      programs.neovim.lazyvim.extras = [
        "lazyvim.plugins.extras.ai.copilot-native"
        "lazyvim.plugins.extras.ai.sidekick"
      ];
    };
  };
}
