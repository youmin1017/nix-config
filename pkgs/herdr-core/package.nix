{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  version = "0.1.23";

  # Upstream publishes prebuilt tarballs at releases.herdr.dev (not GitHub Releases).
  # To bump: see docs/herdr-core.md.
  assets = {
    x86_64-linux = {
      target = "linux-x86_64";
      hash = "sha256-wneaGD2NrlGD4Io0krf8sk6V1domOGQoNlqISpwCBm0=";
    };
    aarch64-linux = {
      target = "linux-aarch64";
      hash = "sha256-fqLUo+0dW4uTMx9yZmqr9uIZ3HPBeRqEq0/0pu+TSD0=";
    };
    x86_64-darwin = {
      target = "macos-x86_64";
      hash = "sha256-4PtWoe1iCb//CCrXg0TitYR/vjEi21XfNV1bu0wqjjM=";
    };
    aarch64-darwin = {
      target = "macos-aarch64";
      hash = "sha256-QmJ8uTKNGBuAqqgvZOT0BP198S+fjHIyadcgjV6nbQk=";
    };
  };

  asset =
    assets.${stdenvNoCC.hostPlatform.system}
      or (throw "herdr-core: no release asset for ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "herdr-core";
  inherit version;

  src = fetchurl {
    url = "https://releases.herdr.dev/core/${version}/herdr-core-${asset.target}.tar.gz";
    inherit (asset) hash;
  };

  sourceRoot = ".";

  # Linux builds are statically linked, so no autoPatchelf is needed.
  installPhase = ''
    runHook preInstall
    install -Dm755 herdr-core "$out/bin/herdr-core"
    ln -s herdr-core "$out/bin/hc"
    install -Dm644 LICENSE "$out/share/licenses/herdr-core/LICENSE"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    "$out/bin/hc" --version
  '';

  meta = {
    description = "Terminals for coding agents (herdr-core, `hc`)";
    homepage = "https://github.com/herdrdev/herdr-core";
    license = lib.licenses.asl20;
    platforms = builtins.attrNames assets;
    mainProgram = "hc";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
