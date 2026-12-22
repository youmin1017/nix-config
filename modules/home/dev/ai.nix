{
  config,
  lib,
  pkgs,
  self,
  ...
}:
let
  # numtide/llm-agents.nix: updated several times a day, unlike nixpkgs
  llm-agents = self.inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  options.myHome.dev.ai.enable = lib.mkEnableOption "Enable AI development tools.";

  config = lib.mkIf config.myHome.dev.ai.enable {
    home.packages = [
      # CLI Tools
      llm-agents.claude-code
      # llm-agents.codex
      llm-agents.opencode
      llm-agents.antigravity-cli
      llm-agents.copilot-cli

      # MCP servers
      # nixpkgs wraps it with its own Playwright browsers, so it runs on NixOS
      # (the npm package looks for /opt/google/chrome/chrome)
      pkgs.playwright-mcp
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
