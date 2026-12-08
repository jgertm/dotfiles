{ config, lib, pkgs, t3code, ... }:

let
  json = pkgs.formats.json { };
in
{
  options.dotfiles.t3code.settings = lib.mkOption {
    type = json.type;
    default = { };
    description = ''
      Merged into T3's writable settings.json on every machine that runs T3's
      server. Keys set in the app but not here survive; lists are replaced.
    '';
  };

  config = {
    home.packages = [ t3code ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      # T3 runs `tailscale serve` from PATH; the macOS app bundles the CLI.
      (pkgs.writeShellScriptBin "tailscale" ''
        exec /Applications/Tailscale.app/Contents/MacOS/Tailscale "$@"
      '')
    ];

    # Finder and Dock launch the copied, signed app directly.
    launchd.agents.t3code-disable-auto-update = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      enable = true;
      config = {
        ProgramArguments = [ "/bin/launchctl" "setenv" "T3CODE_DISABLE_AUTO_UPDATE" "1" ];
        RunAtLoad = true;
        LimitLoadToSessionType = "Aqua";
      };
    };

    # The desktop server stays on loopback and Tailscale Serve exposes it over
    # HTTPS on the tailnet only. Linux service configuration is outside this module.
    # Desktop appearance is local; pairing and login credentials stay writable.
    home.activation.configureT3Code = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run ${pkgs.python3}/bin/python3 ${../config/t3code/configure.py} ${lib.escapeShellArgs ([
        "${config.home.homeDirectory}/.t3/userdata"
        (json.generate "t3code-settings.json" config.dotfiles.t3code.settings)
      ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
        config.programs.ghostty.settings.font-family
        ../config/t3code/tokyo-night.json
      ])}
    '';
  };
}
