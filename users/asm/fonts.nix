{ pkgs, ... }: {
  home.packages = with pkgs; [
    nerd-fonts.go-mono
    cascadia-code
    fantasque-sans-mono
    ibm-plex
    input-fonts
    jetbrains-mono
  ];
}
