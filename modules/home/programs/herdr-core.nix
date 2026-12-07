{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.myHome.programs.herdr-core.enable =
    lib.mkEnableOption "herdr-core (`hc`), persistent terminals for coding agents";

  config = lib.mkIf config.myHome.programs.herdr-core.enable {
    # Provides both `herdr-core` and `hc`. `hc update` cannot self-update in the
    # Nix store; bump pkgs/herdr-core/package.nix instead.
    home.packages = [ pkgs.herdr-core ];
  };
}
