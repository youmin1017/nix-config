{ pkgs, ... }:
{
  home-manager.users.youmin.myHome = {
    dev.rust = {
      enable = true;
      # using nightly to support -Z flag
      package = pkgs.rust-bin.selectLatestNightlyWith (toolchain: toolchain.default);
    };

    profiles = {
      dev.enable = true;
      fcitx5.enable = true;
    };

    programs = {
      herdr.enable = true;
      ideavim.enable = true;
      noctalia.enable = true;
      vicinae.enable = true;
      zed.enable = true;
      zen-browser.enable = true;
    };

    services = {
      nm-applet.enable = true;
    };
  };
}
