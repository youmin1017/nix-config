{
  config,
  lib,
  pkgs,
  self,
  ...
}:
{
  options.myNixOS.wsl = {
    enable = lib.mkEnableOption "nixos-wsl configuration";
  };

  imports = [
    self.inputs.nixos-wsl.nixosModules.default
  ];

  config = lib.mkIf config.myNixOS.wsl.enable {
    wsl.enable = true;
    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

    # No profiles.swap here: WSL already provides swap and memory limits via %UserProfile%\.wslconfig.
    myNixOS.common.enable = true;

    # WSL generates wsl-mnt-guard.service with FHS paths (/bin/true, /bin/mount) that don't exist on NixOS.
    # Keep the unit (its ExecStop stops shutdown unmounts from reaching other distros) and point it at store paths.
    systemd.services.wsl-mnt-guard = {
      overrideStrategy = "asDropin";
      serviceConfig = {
        ExecStart = [
          ""
          "${pkgs.coreutils}/bin/true"
        ];
        ExecStop = [
          ""
          "-${pkgs.util-linux}/bin/mount --make-rslave /mnt/wsl"
        ];
      };
    };
  };
}
