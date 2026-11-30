{ pkgs, ... }:
{
  imports = [
    ../../users/asm
  ];

  fonts.fontconfig.enable = true;

  # HACK(asm,2026-11-30): without this some apps can't find the cursor theme and draw a grey box
  home.pointerCursor = {
    enable = true;
    package = pkgs.adwaita-icon-theme;
    name = "Adwaita";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  dconf.settings = {
    "org/gnome/desktop/input-sources".xkb-options = [ "ctrl:nocaps" ];
  };
}
