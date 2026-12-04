{
  config,
  lib,
  self,
  ...
}:
{
  config = lib.mkIf config.myUsers.youmin.enable {
    users.users.youmin = {
      description = "Youmin";
      extraGroups = config.myUsers.defaultGroups;
      hashedPasswordFile = config.myUsers.youmin.hashedPasswordFile;
      isNormalUser = true;

      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINpjPAzjBx02LUyLps546KtLHBHVmH3JtRZLeDx+4Rjo youmin@ziling-pc"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJn6g+zaZlDrqqX+Equz6BuUfKmrXMm0ypju1UAPU1js mtaxi@C96812-PC" # Windows host of mtaxi
      ];
      uid = 1000;
    };

    home-manager.users.youmin.imports = [
      self.homeModules.youmin
    ];
  };
}
