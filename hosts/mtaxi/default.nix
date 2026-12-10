{
  self,
  pkgs,
  ...
}:
{
  imports = [
    ./home.nix
    self.nixosModules.locale-zh-tw
  ];

  networking = {
    hostName = "mtaxi";
  };

  system.stateVersion = "25.11";

  environment.systemPackages = with pkgs; [
  ];

  wsl = {
    defaultUser = "youmin";
  };

  myNixOS = {
    wsl = {
      enable = true;
      cjkFonts.enable = true;
      kiri.enable = true;
    };
    programs = {
      nix.enable = true;
    };
  };

  # No login password on WSL: wsl.defaultUser logs in directly and sudo needs no password.
  myUsers.youmin.enable = true;
}
