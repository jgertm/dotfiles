{ pkgs, ... }:

{
  imports = [
    ../modules/agents.nix
    ../modules/maki.nix
    ../modules/opencode.nix
  ];

  # Add personal packages and settings here.
  home.packages = [ pkgs.signal-desktop ];
}
