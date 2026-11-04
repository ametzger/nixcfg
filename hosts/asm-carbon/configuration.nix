{ pkgs, nixos-hardware, ... }:
{
  imports = [
    # copied from /etc/nixos on the machine
    ./hardware-configuration.nix
    nixos-hardware.nixosModules.lenovo-thinkpad-x1-6th-gen
  ];

  boot.loader.systemd-boot = {
    enable = true;
    # kernels live on the ESP, which the installer made small
    configurationLimit = 10;
  };
  boot.loader.efi = {
    canTouchEfiVariables = true;
    efiSysMountPoint = "/boot/efi";
  };

  networking.hostName = "asm-carbon";
  networking.networkmanager.enable = true;

  services.automatic-timezoned.enable = true;
  i18n.defaultLocale = "en_US.UTF-8";

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  # GDM and the console; the GNOME session itself is set via dconf in ./default.nix
  services.xserver.xkb.options = "ctrl:nocaps";
  console.useXkbConfig = true;

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  services.printing.enable = true;
  services.fwupd.enable = true;
  zramSwap.enable = true;

  virtualisation.docker.enable = true;

  # lets prebuilt binaries (mise runtimes, Claude Code's native install, etc.) run
  programs.nix-ld.enable = true;

  programs.zsh.enable = true;
  programs.firefox.enable = true;
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
  };

  users.users.asm = {
    isNormalUser = true;
    home = "/home/asm";
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "docker" ];
  };

  environment.systemPackages = with pkgs; [
    ghostty
    gnome-tweaks
    wl-clipboard
  ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "asm" ];
  };
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # version of the original install, not the running release - don't bump
  system.stateVersion = "24.11";
}
