{
  config,
  lib,
  pkgs,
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
      antigravity-cli
      github-copilot-cli

      # MCP servers
      # nixpkgs wraps it with its own Playwright browsers, so it runs on NixOS
      # (the npm package looks for /opt/google/chrome/chrome)
      playwright-mcp
    ];

    # Playwright test runners (pnpm exec playwright test) use nixpkgs' browsers;
    # the ones Playwright downloads do not run on NixOS. A project's
    # @playwright/test must be `nix eval --raw nixpkgs#playwright-driver.version`.
    home.sessionVariables = {
      PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
      PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = "1";
    };

    # Dependencies
    myHome = {
      programs.neovim.lazyvim.extras = [
        "lazyvim.plugins.extras.ai.copilot-native"
        "lazyvim.plugins.extras.ai.sidekick"
      ];
    };
  };
}
