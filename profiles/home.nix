{ pkgs, ... }:

{
  imports = [
    ../modules/agents.nix
    ../modules/opencode.nix
  ];

  # Add personal packages and settings here.
  home.packages = [ pkgs.signal-desktop ];
}
