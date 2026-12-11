{ config, lib, pkgs, ... }:

let
  workspaces = map toString (lib.range 1 9);
  layout = pkgs.writeShellApplication {
    name = "aerospace-layout";
    runtimeInputs = [ config.programs.aerospace.package ];
    text = builtins.readFile ../config/aerospace/layout.sh;
  };
in
lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  home.packages = [ layout ];

  launchd.agents.aerospace-layout = {
    enable = true;
    config = {
      ProgramArguments = [ "${layout}/bin/aerospace-layout" "watch" ];
      RunAtLoad = true;
      KeepAlive = true;
      LimitLoadToSessionType = "Aqua";
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/aerospace-layout.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/aerospace-layout.log";
    };
  };

  programs.aerospace = {
    enable = true;
    launchd.enable = true;

    settings = {
      config-version = 2;
      # The layout agent can only move workspaces that exist.
      persistent-workspaces = workspaces;
      accordion-padding = 30;
      automatically-unhide-macos-hidden-apps = false;
      default-root-container-layout = "tiles";
      default-root-container-orientation = "auto";
      enable-normalization-flatten-containers = true;
      enable-normalization-opposite-orientation-for-nested-containers = true;
      key-mapping.preset = "qwerty";

      gaps = {
        inner = { horizontal = 10; vertical = 10; };
        outer = { bottom = 0; left = 0; right = 0; top = 0; };
      };

      mode.main.binding = lib.mergeAttrsList [
        (lib.listToAttrs (map (ws: lib.nameValuePair "alt-${ws}" "workspace ${ws}") workspaces))
        (lib.listToAttrs (map (ws: lib.nameValuePair "alt-shift-${ws}" "move-node-to-workspace ${ws}") workspaces))
        {
          alt-h = "focus left";
          alt-j = "focus down";
          alt-k = "focus up";
          alt-l = "focus right";
          alt-shift-h = "move left";
          alt-shift-j = "move down";
          alt-shift-k = "move up";
          alt-shift-l = "move right";

          alt-q = "focus-monitor 1";
          alt-w = "focus-monitor 2";
          alt-e = "focus-monitor 3";
          alt-shift-q = [ "move-workspace-to-monitor 1" "focus-monitor 1" ];
          alt-shift-w = [ "move-workspace-to-monitor 2" "focus-monitor 2" ];
          alt-shift-e = [ "move-workspace-to-monitor 3" "focus-monitor 3" ];

          alt-d = "layout floating tiling";
          alt-f = "fullscreen";
          alt-r = "layout tiles horizontal vertical";
          alt-semicolon = "mode service";
        }
      ];

      mode.service.binding = {
        backspace = [ "close-all-windows-but-current" "mode main" ];
        esc = [ "reload-config" "mode main" ];
        f = [ "layout floating tiling" "mode main" ];
        r = [ "flatten-workspace-tree" "mode main" ];
      };
    };
  };
}
