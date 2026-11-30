{ config, pkgs, ... }:

{
  programs.steam.enable = true;

  home-manager.users.${config.primaryUser.username}.home.packages = with pkgs; [
    signal-desktop
  ];
}
