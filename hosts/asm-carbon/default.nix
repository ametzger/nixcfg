{ ... }:
{
  imports = [
    ../../users/asm
  ];

  # pick up fonts installed via home.packages
  fonts.fontconfig.enable = true;

  dconf.settings = {
    "org/gnome/desktop/input-sources".xkb-options = [ "ctrl:nocaps" ];
  };
}
