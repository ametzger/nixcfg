# HACK(asm,2023-11-08): use `scutil` here to avoid having to deal with dynamic local hostnames
# (e.g. those set by the AWS reverse IP thing)
HOSTNAME := if os() == "macos" { `scutil --get LocalHostName` } else { `hostname` }

# list available tasks
help:
    @just --list
    @echo ""
    @echo "Variables:"
    @echo "  HOSTNAME: ${HOSTNAME}"

# run a home-manager build for the current host
[macos]
build:
    @echo "Building ${HOSTNAME}"
    nix build .#homeConfigurations.${HOSTNAME}.activationPackage

# activate the current home-manager generation
[macos]
activate:
    @echo "Home-manager switching ${HOSTNAME}"
    ./result/activate

# run a NixOS (system + home-manager) build for the current host
[linux]
build:
    @echo "Building ${HOSTNAME}"
    nixos-rebuild build --flake .#${HOSTNAME}

# activate the current NixOS generation
[linux]
activate:
    @echo "NixOS switching ${HOSTNAME}"
    sudo nix-env -p /nix/var/nix/profiles/system --set ./result
    sudo ./result/bin/switch-to-configuration switch

alias home := switch

# run a home-manager switch for the current host
switch: build activate

# run a home-manager build for the current host with debug tracing
debug:
    @echo "Home-manager debug switching ${HOSTNAME}"
    nix build .#homeConfigurations.${HOSTNAME}.activationPackage --show-trace --verbose

# show the history of the current profile
history:
    home-manager generations

# update nixpkgs (and its followers) without bumping the pinned Emacs
update:
    nix flake update nixpkgs home-manager nix-index-database nur nixos-hardware

# bump the separately-pinned Emacs nixpkgs (triggers a from-source Emacs rebuild)
update-emacs:
    nix flake update emacs-nixpkgs

# update every flake input, including the pinned Emacs
update-all:
    nix flake update

# clean up nix store
[macos]
gc:
    home-manager expire-generations "-7 days"
    sudo nix store gc --debug

# clean up nix store
[linux]
gc:
    sudo nix profile wipe-history --profile /nix/var/nix/profiles/system  --older-than 7d
    sudo nix store gc --debug

# keep fseventsd, Time Machine and Spotlight off the /nix volume (idempotent)
[macos]
tune-store:
    sudo mkdir -p /nix/.fseventsd
    sudo touch /nix/.fseventsd/no_log
    sudo tmutil addexclusion -v /nix
    -sudo mdutil -i off -d /nix
    tmutil isexcluded /nix
    -mdutil -s /nix
    # Spotlight skips directories named *.noindex; ~/.cache/nix is a multi-GB git store rewritten on every eval
    if [ ! -L ~/.cache/nix ]; then mkdir -p ~/.cache && if [ -d ~/.cache/nix ]; then mv ~/.cache/nix ~/.cache/nix.noindex; else mkdir -p ~/.cache/nix.noindex; fi && ln -s nix.noindex ~/.cache/nix; fi
    tmutil addexclusion ~/.cache/nix.noindex
    tmutil isexcluded ~/.cache/nix.noindex

# turn off sounds for every app's macOS notifications (idempotent; rerun after installing new apps)
[macos]
mute-notifications:
    #!/usr/bin/env python3
    import os, plistlib, subprocess
    domain = os.path.expanduser("~/Library/Group Containers/group.com.apple.usernoted/Library/Preferences/group.com.apple.usernoted")
    prefs = plistlib.loads(subprocess.check_output(["defaults", "export", domain, "-"]))
    for app in prefs["apps"]:
        app["flags"] = app.get("flags", 0) & ~4  # undocumented "play sound" bit
    prefs["play_forwarded_notifications_sounds"] = False
    subprocess.run(["defaults", "import", domain, "-"], input=plistlib.dumps(prefs), check=True)
    subprocess.run(["killall", "usernoted", "NotificationCenter"])

# restart the colima VM under launchd (stops running containers)
[macos]
restart-colima:
    colima stop
    launchctl kickstart -k gui/$(id -u)/org.nix-community.home.colima-default

# format files
fmt:
    nix fmt

# clean up build artifacts
clean:
    rm -rf result

# enter the development shell
shell:
    nix develop
