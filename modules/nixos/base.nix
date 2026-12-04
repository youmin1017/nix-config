{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.myNixOS.base = {
    enable = lib.mkEnableOption "base configuration for bare-metal hosts";
  };

  config = lib.mkIf config.myNixOS.base.enable {
    fonts.packages = with pkgs; [
      corefonts
      material-design-icons
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      ubuntu-sans
      font-awesome
      nerd-fonts.dejavu-sans-mono
    ];

    hardware = {
      keyboard.qmk.enable = true;
    };

    programs = {
      dconf.enable = true; # Needed for home-manager
    };

    networking.networkmanager.enable = true;

    security.polkit.enable = true;

    services = {
      fwupd.enable = true;

      logind.settings.Login = {
        HandlePowerKey = "suspend";
        HandlePowerKeyLongPress = "poweroff";
      };

      udev.packages = [ pkgs.headsetcontrol ];
      usbmuxd.enable = true;
    };

    myNixOS = {
      common.enable = true;

      profiles = {
        bluetooth.enable = true;
        swap.enable = true;
      };
    };
  };
}
