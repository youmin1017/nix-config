# { self, ... }:
{
  flake.overlays = {
    default =
      final: _prev:
      # let
      #   nixos-stable = import self.inputs.nixpkgs-stable {
      #     config.allowUnfree = true;
      #     inherit (prev) system;
      #   };
      # in
      {
        # Local packages not (yet) in nixpkgs. See pkgs/.
        herdr-core = final.callPackage ../../pkgs/herdr-core/package.nix { };
      };
  };
}
