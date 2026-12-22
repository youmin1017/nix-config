{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  options.myNixOS.programs.nix.enable = lib.mkEnableOption "sane nix configuration";

  config = lib.mkIf config.myNixOS.programs.nix.enable {
    nix = {
      channel.enable = false;
      distributedBuilds = true;

      gc = {
        automatic = true;

        options = "--delete-older-than 7d";

        persistent = true;
        randomizedDelaySec = "60min";
      };

      extraOptions = ''
        min-free = ${toString (1 * 1024 * 1024 * 1024)}   # 1 GiB
        max-free = ${toString (5 * 1024 * 1024 * 1024)}   # 5 GiB
      '';

      optimise = {
        automatic = true;
        persistent = true;
        randomizedDelaySec = "60min";
      };

      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];

        substituters = [
          "https://hyprland.cachix.org"
          "https://vicinae.cachix.org"
          "https://noctalia.cachix.org"
          "https://nix-community.cachix.org"
          "https://cache.numtide.com"
        ];

        trusted-substituters = [ "https://hyprland.cachix.org" ];

        trusted-public-keys = [
          "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
          "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        ];
      };
    };

    programs.nix-ld = {
      enable = true;
      # keep the nixpkgs defaults; add what prebuilt .NET (e.g. from mise) needs
      libraries =
        options.programs.nix-ld.libraries.default
        ++ (with pkgs; [
          icu
          krb5
        ]);
    };
    # services.envfs.enable = true;
  };
}
