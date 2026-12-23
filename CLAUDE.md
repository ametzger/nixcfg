# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a personal Nix configuration repository using home-manager for macOS (aarch64-darwin). It manages dotfiles, packages, and development environments across multiple machines without using nix-darwin. Some macOS applications are managed via Homebrew (see `Brewfile`).

## Development Workflow

**IMPORTANT**: When iterating on changes to this repository, use the development shell:

```bash
just shell
# or: nix develop
```

This provides an isolated environment with all necessary tools (nixpkgs-fmt, nil LSP, just). This is the **preferred way to test changes** before applying them to your system.

### Testing Changes Safely

1. Enter the dev shell: `just shell`
2. Make your edits to `.nix` files
3. Format code: `just fmt`
4. Test build (doesn't activate): `just build`
5. Review the build output in `./result`
6. If satisfied, apply changes: `just switch`
7. If issues occur, rollback: `home-manager generations` then `<path-to-previous-generation>/activate`

### Common Commands

All commands are managed through `just` (see `justfile`):

- **Enter dev shell**: `just shell` - Enters the development shell (`nix develop`)
- **Build configuration**: `just build` - Builds the home-manager configuration for the current host
- **Activate configuration**: `just activate` - Activates the current build (`./result/activate`)
- **Apply changes**: `just switch` (alias: `just home`) - Builds and activates in one step
- **View history**: `just history` - Shows profile generations
- **Update dependencies**: `just update` - Updates all flake inputs *except* the pinned Emacs nixpkgs
- **Update Emacs pin**: `just update-emacs` - Bumps `emacs-nixpkgs` (triggers a from-source Emacs rebuild)
- **Update everything**: `just update-all` - `nix flake update`
- **Clean up**: `just gc` - Garbage collects old profiles and store paths (7+ days old)
- **Tune Nix store volume (macOS)**: `just tune-store` - Disables fseventsd logging, Time Machine and Spotlight on `/nix`, and moves `~/.cache/nix` to a Spotlight-ignored, Time Machine-excluded `~/.cache/nix.noindex` (needs `sudo`; idempotent)
- **Mute notification sounds (macOS)**: `just mute-notifications` - Turns off sounds for every app's notifications (idempotent; rerun after installing new apps)
- **Restart colima (macOS)**: `just restart-colima` - Restarts the colima VM under launchd (stops running containers; needs `services.colima.enable`)
- **Format code**: `just fmt` - Formats Nix files using `nix fmt` (nixpkgs-fmt)
- **Debug build**: `just debug` - Builds with `--show-trace --verbose`
- **Clean artifacts**: `just clean` - Removes `result` symlink

The hostname is automatically detected using `scutil --get LocalHostName` and must match a `homeConfigurations` entry in `flake.nix`.

## Architecture

### Flake Structure

The root `flake.nix` defines:
- **Inputs**: nixpkgs (unstable), home-manager, nix-index-database, NUR, and `emacs-nixpkgs` (a separately pinned nixpkgs used only to build Emacs, so routine updates don't trigger an Emacs rebuild)
- **System support**: `aarch64-darwin` (Apple Silicon Macs) and `x86_64-linux` (NixOS)
- **Home configurations**: Per-hostname entries (currently `asm-mbp-14` and `asm-mba-13`), each built via the `mkHomeConfiguration` helper
- **Config options**: `allowUnfree = true` and `input-fonts.acceptLicense = true`
- **NixOS configurations**: `asm-carbon` (ThinkPad X1 Carbon 6th gen), built via `mkNixosConfiguration`, which runs home-manager as a NixOS module with the same host modules (one `nixos-rebuild` covers system + home). System config lives in `hosts/<hostname>/configuration.nix` alongside the machine's `hardware-configuration.nix`

Each `homeConfigurations.<hostname>` entry points at `./hosts/<hostname>`. The `mkHomeConfiguration` helper also wires in `nix-index-database` (for `comma`) and passes NUR packages and the pinned Emacs package set via `extraSpecialArgs.nur` and `extraSpecialArgs.emacsPkgs`.

### Configuration Layout

- **`hosts/<hostname>/`**: Per-machine entry points
  - `default.nix`: Imports the shared user (`../../users/asm`) and adds host-specific packages and files
  - e.g. `hosts/asm-mbp-14/` enables the host-specific Jellyfish Claude plugin marketplace and a tmuxinator layout

- **`users/asm/`**: Shared home-manager modules for the `asm` user
  - `default.nix`: Entry point, imports `modules/claude` and core modules (files, environment, nix, packages)
  - `packages.nix`: Main package list and program configurations; imports the tool modules below
  - `files.nix`: Dotfile mappings from `users/asm/etc/` and `users/asm/scripts/` to the home directory
  - `environment.nix`: `$PATH`, session variables, and shell aliases
  - `git.nix`, `nvim.nix`, `tmux.nix`, `zsh.nix`, `fish.nix`, `ssh.nix`, `fonts.nix`, `docker.nix`, etc.: Specific tool configurations
  - `emacs/`: Emacs configuration (active). Emacs 30 built from `emacsPkgs` with emacs-plus patches; config is declared via NUR's `rycee` `emacs-init` module (`programs.emacs.init.usePackage`), which generates a byte-compiled `hm-init.el`
  - `etc/`: Dotfiles for various tools (alacritty, kitty, ghostty, mise, ipython, etc.)
  - `scripts/`: Custom shell scripts symlinked to `~/bin`

- **`modules/`**:
  - `claude/`: Claude Code settings module (`default.nix`) and the global `CLAUDE.md` (`claude-global.md`)
  - `darwin.nix`, `homebrew.nix`, `nix-core.nix`, `system.nix`: Unused nix-darwin modules (kept for reference)

### Key Design Patterns

1. **Host vs. user split**: Shared config lives in `users/asm/`; machine-specific config lives in `hosts/<hostname>/`. Keep anything that should differ per machine (or stay isolated to one machine) in the host module.
2. **Hostname-based configs**: Each machine has a separate `homeConfigurations` entry in `flake.nix`
3. **Modular imports**: Tool-specific configs are split into separate `.nix` files in `users/asm/`
4. **Declarative dotfiles**: Config files in `users/asm/etc/` are linked via `home.file` in `files.nix`
5. **Mixed package management**: Nix packages + Homebrew for GUI apps (`Brewfile`)
6. **Custom package overrides**: See `users/asm/displayplacer.nix` for an example of importing custom packages

### Important Configuration Notes

- Username is hardcoded as `"asm"` in `users/asm/default.nix`
- State version is `"23.05"` (frozen for stability)
- Manual pages are disabled for performance (`manual.manpages.enable = false`)
- Editor is `nvim` (see `EDITOR` and `VISUAL` in `environment.nix`)
- Shell is `zsh` (though bash and fish configs also exist)
- Emacs package autoload files are **not** loaded at startup; a `usePackage` entry is only lazily loadable if it declares an entry point (`command`, `mode`, `bind`, `hook`). An entry with none of those (and no `defer`) is `require`d eagerly at startup; `after` wraps the whole block, including its autoloads, until those features load
- Claude Code is configured declaratively but **not** installed via Nix (native auto-updating install). The `modules/claude/default.nix` module provides a shared baseline (`local.claude.enable`) and per-host overrides via `local.claude.extraSettings`; the global `~/.claude/CLAUDE.md` lives at `modules/claude/claude-global.md`

## Adding a New Machine

1. Get the hostname: `scutil --get LocalHostName`
2. Create `hosts/<hostname>/default.nix` importing the shared user:
   ```nix
   { pkgs, ... }:
   {
     imports = [ ../../users/asm ];
     # host-specific packages / files here
   }
   ```
3. Add a new entry in `flake.nix` under `homeConfigurations`:
   ```nix
   homeConfigurations."<hostname>" = home-manager.lib.homeManagerConfiguration (mkHomeConfiguration "<hostname>" "aarch64-darwin");
   ```
4. Run `just switch` to build and activate

## Adding New Packages

1. Add package to the `home.packages` list in `users/asm/packages.nix` (shared) or in the relevant `hosts/<hostname>/default.nix` (host-specific)
2. For programs with home-manager modules, add config under `programs.<name>` in `packages.nix` or create a new file
3. Run `just switch` to rebuild

## Working with Dotfiles

- Dotfiles live in `users/asm/etc/`
- Add new dotfiles by creating them in `users/asm/etc/` and adding mappings in `users/asm/files.nix`
- Use `pkgs.replaceVars` for files needing Nix store path substitution (see the alacritty.toml example)

## Homebrew Integration

- Cask/formula definitions: `Brewfile` (Ruby DSL)
- Install/update: `brew bundle install` (from repo root)
- Note: This repository prefers not to use nix-darwin, hence the hybrid approach
