{
  config,
  lib,
  ...
}:
let
  cfg = config.myHome.dev.dotnet;
in
{
  options.myHome.dev.dotnet = {
    enable = lib.mkEnableOption "dotnet development environment configuration.";
    versions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "10" ];
      example = [
        "10"
        "8"
      ];
      description = ''
        .NET SDK versions installed globally through mise. Microsoft's prebuilt
        SDKs run via nix-ld, so global tools in ~/.dotnet/tools keep working
        across nixpkgs updates. Projects can pin a version in mise.toml.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    programs.mise.globalConfig.tools.dotnet = cfg.versions;

    # mise installs every SDK into this one shared root. Exporting it lets
    # apphosts in ~/.dotnet/tools find the runtime without mise activation.
    home.sessionVariables.DOTNET_ROOT = "${config.xdg.dataHome}/mise/dotnet-root";
  };
}
