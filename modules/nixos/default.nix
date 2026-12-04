{ lib, ... }:
{
  imports = [
    ./base.nix
    ./common.nix
    ./desktop
    ./profiles
    ./services
    ./programs
    ./wsl.nix
  ];

  options.myNixOS.FLAKE = lib.mkOption {
    type = lib.types.str;
    default = "/home/youmin/.config/nix";
    description = "Flake path/URL used by nh and $FLAKE for this NixOS configuration.";
  };
}
