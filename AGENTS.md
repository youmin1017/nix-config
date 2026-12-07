# AGENTS.md

Personal NixOS + Home Manager flake for user `youmin`. Built with
[flake-parts](https://flake.parts); every NixOS host embeds Home Manager as a
NixOS module (there is no standalone `homeConfigurations`).

## Hosts

| Host        | What                                | Notes                                                        |
| ----------- | ----------------------------------- | ------------------------------------------------------------ |
| `ziling-pc` | Desktop (AMD CPU, NVIDIA GPU)       | Hyprland, Lanzaboote secure boot, kanata, tailscale, netbird |
| `mtaxi`     | NixOS-WSL on a Windows work machine | No desktop, no swap profile, no fcitx5, no login password    |

Host list is in `modules/flake/nixos.nix` (`genAttrs [ "ziling-pc" "mtaxi" ]`).
Each host has `hosts/<host>/default.nix` (system) and `hosts/<host>/home.nix`
(sets `home-manager.users.youmin.myHome.*`).

## Layout

```
flake.nix                 inputs only; outputs come from modules/flake
modules/flake/            flake-parts wiring: nixosConfigurations, homeModules, overlays
modules/nixos/            NixOS modules        → options under myNixOS.*
modules/hardware/         hardware modules     → myHardware.*
modules/users/            user accounts        → myUsers.*
modules/home/             Home Manager modules → myHome.{dev,desktop,profiles,programs,services}.*
homes/youmin/             per-user HM entrypoint (imports modules/home)
pkgs/<name>/package.nix   local packages not in nixpkgs, exposed via the overlay
dotfiles/                 raw config files linked into ~/.config
secrets/                  ragenix (age) secrets; recipients in secrets/secrets.nix
docs/                     notes for specific pieces (see below)
```

## Conventions

- **Everything is opt-in.** Each module declares `options.my<Scope>.<path>.enable`
  with `lib.mkEnableOption` and wraps its config in `lib.mkIf cfg.enable`.
  Hosts turn modules on; modules never enable themselves.
- **Profiles bundle modules** (`modules/home/profiles/dev.nix`) using
  `lib.mkDefault true`, so a host can still set a single piece to `false`.
- **Register new files in the directory's `default.nix` `imports` list**
  (alphabetical). An unimported module silently does nothing.
- **`self` is available** as a specialArg in both NixOS and HM modules; use
  `self.inputs.<x>` for flake inputs and `"${self}/dotfiles/..."` for paths.
- **Dotfiles use impurity**: `impurity.link "${self}/dotfiles/<app>"` symlinks
  to the live checkout (editable without rebuild). This needs `--impure` and
  `IMPURITY_PATH` set — `just nixos` handles both.
- **Local packages**: add `pkgs/<name>/package.nix`, then a `callPackage` line in
  `modules/flake/overlays.nix`. Prebuilt-binary packages pin per-system SRI
  hashes and set `sourceProvenance = binaryNativeCode`.
- `allowUnfree = true` globally. rust-overlay is applied (`pkgs.rust-bin`).
- Format Nix with `nixfmt` (RFC style). Lint with `statix` if useful.
- Commit messages: Conventional Commits with optional host/app scope, e.g.
  `feat(mtaxi): …`, `chore(nvim): …`, `refact: …`.

## Building and applying

```sh
just nixos            # git add -N . && nixos-rebuild switch --flake .#$(hostname -s) --impure
just nixos-debug      # same with --show-trace
```

Flakes only see git-tracked files: after creating a file, run
`git add -N <file>` (or `just nixos`, which does it) before any `nix` command.

Check a change without switching:

```sh
nix eval .#nixosConfigurations.<host>.config.home-manager.users.youmin.myHome.programs.<x>.enable
nix build .#nixosConfigurations.<host>.pkgs.<pkg> --no-link
IMPURITY_PATH=$PWD nix build .#nixosConfigurations.<host>.config.system.build.toplevel --impure --no-link
```

Evaluate **both hosts** when touching shared modules (`modules/home`,
`modules/nixos`, profiles, overlay). Building `ziling-pc` from `mtaxi` is
eval-only in practice; don't switch to another host's config.

## Gotchas

- `mtaxi` is WSL: avoid GUI, bootloader, swap, and hardware modules there.
  `modules/nixos/wsl.nix` patches `wsl-mnt-guard.service`.
- `dotfiles/nvim/lazy-lock.json` and `flake.lock` change often from normal use;
  don't include them in unrelated commits.
- `dotfiles/hypr/plugins/split-monitor-workspaces` is a git submodule.
- Secrets: never commit decrypted material. Edit with
  `ragenix -e secrets/<file>.age` from `secrets/`.

## Docs

- [`docs/herdr-core.md`](docs/herdr-core.md) — packaging and updating `hc` (herdr-core).
