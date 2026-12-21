# -*- mode: ruby -*-
# vi: set ft=ruby

hostname = `scutil --get LocalHostName`.strip

brew "mas"

cask "1password"
cask "1password-cli"
cask "alfred"
cask "claude"
cask "datagrip"
cask "fantastical"
cask "firefox"
cask "ghostty"
cask "google-chrome"
cask "rectangle"
cask "slack"
cask "spotify"

mas "1Password for Safari", id: 1569813296

case hostname
when "asm-mbp-14", "asm-mbp-16"
  cask "linear"
when "asm-mba-13"
  cask "brave-browser"
  cask "docker-desktop"
  cask "dropbox"
  cask "omnifocus"

  mas "Day One", id: 1055511498
  mas "Drafts", id: 1435957248
  mas "Pixelmator Pro", id: 1289583905
  mas "Things", id: 904280696
end
