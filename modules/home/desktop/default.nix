{ config, lib, ... }:
{
  imports = [
    ./hyprland.nix
    ./niri.nix
  ];

  options.myHome.desktop.enable = lib.mkOption {
    default = config.myHome.desktop.hyprland.enable || config.myHome.desktop.niri.enable;
    description = "Desktop environment configuration.";
    type = lib.types.bool;
  };
}
