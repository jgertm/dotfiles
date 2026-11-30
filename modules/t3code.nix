{ config, lib, pkgs, t3code, ... }:

let
  # Merged into T3's writable settings; keys set in the app but not here survive.
  providerInstances.opencode = {
    driver = "opencode";
    displayName = "OpenCode";
    enabled = true;
    # The profile path stays stable across upgrades and doesn't depend on
    # the PATH T3 inherited at launch.
    config.binaryPath = "${config.home.profileDirectory}/bin/opencode";
  };
in
{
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
  # Provider instances are merged on every machine that runs T3's server.
  home.activation.configureT3Code = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${pkgs.python3}/bin/python3 ${../config/t3code/configure.py} ${lib.escapeShellArgs ([
      "${config.home.homeDirectory}/.t3/userdata"
      (pkgs.writeText "t3code-provider-instances.json" (builtins.toJSON providerInstances))
    ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      config.programs.ghostty.settings.font-family
      ../config/t3code/tokyo-night.json
    ])}
  '';
}
