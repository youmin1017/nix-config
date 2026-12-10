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
    cjkFonts.enable = lib.mkEnableOption "CJK fonts for GUI apps shown through WSLg (e.g. Playwright's Chromium)";
    kiri = {
      enable = lib.mkEnableOption "Docker CLI talking to the Kiri engine on the Windows host";
      distro = lib.mkOption {
        type = lib.types.str;
        default = "NixOS";
        description = "WSL distro name as shown by `wsl -l`; Kiri serves its socket under this name.";
      };
    };
  };

  imports = [
    self.inputs.nixos-wsl.nixosModules.default
  ];

  config = lib.mkIf config.myNixOS.wsl.enable (
    lib.mkMerge [
      {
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
      }
      (lib.mkIf config.myNixOS.wsl.cjkFonts.enable {
        # Same CJK fonts as bare-metal hosts (modules/nixos/base.nix); without them Chinese renders as boxes.
        fonts.packages = with pkgs; [
          noto-fonts-cjk-sans
          noto-fonts-cjk-serif
        ];
      })
      (lib.mkIf config.myNixOS.wsl.kiri.enable {
        # Kiri (Settings -> Resources -> WSL integration) serves a per-distro socket under /mnt/wsl/kiri.
        # Point the CLI there directly instead of relying on its /var/run/docker.sock link.
        environment.systemPackages = with pkgs; [
          docker-client
          docker-buildx
          docker-compose
        ];
        environment.variables.DOCKER_HOST = "unix:///mnt/wsl/kiri/sockets/${config.myNixOS.wsl.kiri.distro}/docker.sock";
      })
    ]
  );
}
