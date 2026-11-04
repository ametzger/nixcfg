{ pkgs, ... }:
{
  imports = [
    ../../users/asm
  ];

  # pick up fonts installed via home.packages
  fonts.fontconfig.enable = true;

  # without this some apps can't find the cursor theme and draw a grey box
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
