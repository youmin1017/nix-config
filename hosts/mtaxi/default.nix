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
    # nameservers = [
    #   "1.1.1.1"
    #   "8.8.8.8"
    # ];
  };

  system.stateVersion = "25.11";

  environment.systemPackages = with pkgs; [
  ];

  wsl = {
    defaultUser = "youmin";
  };

  nixpkgs.config.permittedInsecurePackages = [
    "dotnet-sdk-6.0.428"
  ];

  myNixOS = {
    wsl = {
      enable = true;
      kiri.enable = true;
    };
    programs = {
      nix.enable = true;
    };
  };

  # No login password on WSL: wsl.defaultUser logs in directly and sudo needs no password.
  myUsers.youmin.enable = true;
}
