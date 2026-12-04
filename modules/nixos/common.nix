{
  config,
  lib,
  pkgs,
  self,
  ...
}:
{
  options.myNixOS.common = {
    enable = lib.mkEnableOption "settings shared by every host (bare metal and WSL)";
  };

  config = lib.mkIf config.myNixOS.common.enable {
    environment = {
      etc."nixos".source = self;

      systemPackages = with pkgs; [
        gcc
        glib
        wget
      ];

      variables = {
        inherit (config.myNixOS) FLAKE;
        NH_FLAKE = config.myNixOS.FLAKE;
      };
    };

    programs = {
      direnv = {
        enable = true;
        nix-direnv.enable = true;
        silent = true;
      };

      git.enable = true;
      nh.enable = true;
    };

    security.sudo-rs = {
      enable = true;
      wheelNeedsPassword = false;
    };

    system.configurationRevision = self.rev or self.dirtyRev or null;

    # Also generates /etc/ssh/ssh_host_ed25519_key, which agenix uses to decrypt secrets.
    myNixOS.services.openssh.enable = true;
  };
}
