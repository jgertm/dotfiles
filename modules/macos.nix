{ lib, pkgs, ... }:

let
  # Original Keychron K3 (Bluetooth). Its firmware is closed, so no QMK/VIA.
  keychronK3 = builtins.toJSON {
    VendorID = 13364; # 0x3434
    ProductID = 4403; # 0x1133
  };
  # Right, left, down, up arrows mapped to the null keyboard usage.
  disableArrows = builtins.toJSON {
    UserKeyMapping = map (usage: {
      HIDKeyboardModifierMappingSrc = 30064771072 + usage; # 0x700000000 | usage
      HIDKeyboardModifierMappingDst = 30064771072;
    }) [ 79 80 81 82 ];
  };
in
lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  targets.darwin.copyApps.enable = true;

  # Device mappings are dropped whenever the keyboard reconnects, e.g. after
  # Bluetooth sleep, so reapply them periodically.
  launchd.agents.keychron-k3-disable-arrows = {
    enable = true;
    config = {
      ProgramArguments = [ "/usr/bin/hidutil" "property" "--matching" keychronK3 "--set" disableArrows ];
      RunAtLoad = true;
      StartInterval = 10;
      LimitLoadToSessionType = "Aqua";
    };
  };

  home.activation.setMenuBarSpacing = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    # On macOS 27, Apple's system icons ignore these preferences even after
    # logging out. Keep them for compact third-party app icons; they cannot
    # make Wi-Fi, battery, clock, Control Center, or input-menu spacing uniform.
    # https://github.com/nlink-jp/menubar-spacer#limits
    run /usr/bin/defaults -currentHost write -globalDomain NSStatusItemSpacing -int 2
    run /usr/bin/defaults -currentHost write -globalDomain NSStatusItemSelectionPadding -int 2
  '';
}
