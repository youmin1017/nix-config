# herdr-core (`hc`)

[herdr-core](https://github.com/herdrdev/herdr-core) runs programs and coding
agents in terminals that outlive the viewer (`hc run`, `hc ls`, `hc attach`, …).
It is **not in nixpkgs**, so this flake packages the official prebuilt release.

| Piece | Path |
| --- | --- |
| Package | `pkgs/herdr-core/package.nix` (exposed as `pkgs.herdr-core` via `modules/flake/overlays.nix`) |
| Home module | `modules/home/programs/herdr-core.nix` → `myHome.programs.herdr-core.enable` |
| Enabled by | `myHome.profiles.dev` (`mkDefault true`, so every host with the dev profile gets it) |

Disable on a host:

```nix
home-manager.users.youmin.myHome.programs.herdr-core.enable = false;
```

The package installs both `herdr-core` and the `hc` symlink. Linux release
binaries are static, so no patching is needed.

Optional user config lives at `~/.config/herdr-core/config.toml` (e.g.
`shell = ["zsh"]`); it is not managed by this flake.

## Updating

`hc update` will not work — the binary lives in the read-only Nix store. Bump
the package instead:

1. Read the latest manifest:

   ```sh
   curl -s https://releases.herdr.dev/core/latest.json
   ```

2. Set `version` in `pkgs/herdr-core/package.nix` to the manifest's `version`.
3. For each target, convert the hex `sha256` to SRI and update `hash`:

   ```sh
   curl -s https://releases.herdr.dev/core/latest.json \
     | python3 -c 'import json,sys;[print(k,v["sha256"]) for k,v in json.load(sys.stdin)["targets"].items()]' \
     | while read t h; do echo "$t $(nix hash convert --hash-algo sha256 --to sri "$h")"; done
   ```

4. Build and switch:

   ```sh
   nix build .#nixosConfigurations.$(hostname -s).pkgs.herdr-core --no-link
   just nixos
   ```

Running `hc` terminals are kept by a background core; after switching, run
`hc server restart` to move them onto the new binary.

## Not to be confused with

- `herdr` (`myHome.programs.herdr`, from nixpkgs) — the TUI agent multiplexer,
  configured from `dotfiles/herdr/`.
