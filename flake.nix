{
  description = "Portable user environment with Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    # Switch to nixpkgs-26.11-darwin once Hydra publishes that channel branch.
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-newer.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    dfdu = {
      url = "github:jordond/dfdu/v0.6.0";
      inputs.nixpkgs.follows = "nixpkgs-newer";
    };
    herdr-thumbs = {
      url = "github:sd2k/herdr-thumbs";
      flake = false;
    };
    doom-emacs = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
      inputs.nixpkgs.follows = "nixpkgs-newer";
      inputs.doomdir.follows = "";
    };
    tridactyl = {
      url = "file+https://addons.mozilla.org/firefox/downloads/file/5014416/tridactyl_vim-1.25.1.xpi";
      flake = false;
    };
    ublock-origin = {
      url = "file+https://addons.mozilla.org/firefox/downloads/file/5225273/ublock_origin-1.76.0.xpi";
      flake = false;
    };
    multi-account-containers = {
      url = "file+https://addons.mozilla.org/firefox/downloads/file/5272233/multi_account_containers-8.4.1.xpi";
      flake = false;
    };
    bazel-zsh-completion = {
      url = "file+https://raw.githubusercontent.com/bazelbuild/bazel/9.4.0/scripts/zsh_completion/_bazel";
      flake = false;
    };
    herdr-aarch64-darwin = {
      url = "file+https://github.com/herdrdev/herdr/releases/download/v0.9.5/herdr-macos-aarch64";
      flake = false;
    };
    herdr-aarch64-linux = {
      url = "file+https://github.com/herdrdev/herdr/releases/download/v0.9.5/herdr-linux-aarch64";
      flake = false;
    };
    herdr-x86_64-linux = {
      url = "file+https://github.com/herdrdev/herdr/releases/download/v0.9.5/herdr-linux-x86_64";
      flake = false;
    };
    codex-aarch64-darwin = {
      url = "file+https://github.com/openai/codex/releases/download/rust-v0.177.4/codex-package-aarch64-apple-darwin.tar.gz";
      flake = false;
    };
    codex-aarch64-linux = {
      url = "file+https://github.com/openai/codex/releases/download/rust-v0.177.4/codex-package-aarch64-unknown-linux-musl.tar.gz";
      flake = false;
    };
    codex-x86_64-linux = {
      url = "file+https://github.com/openai/codex/releases/download/rust-v0.177.4/codex-package-x86_64-unknown-linux-musl.tar.gz";
      flake = false;
    };
    # Release manifest with per-platform checksums for nixpkgs' claude-code.
    claude-code-manifest = {
      url = "file+https://downloads.claude.ai/claude-code-releases/2.1.354/manifest.zst.json";
      flake = false;
    };
    grok-aarch64-darwin = {
      url = "file+https://x.ai/cli/unified/agent-host-2.0.25-macos-aarch64";
      flake = false;
    };
    grok-aarch64-linux = {
      url = "file+https://x.ai/cli/unified/agent-host-2.0.25-linux-aarch64";
      flake = false;
    };
    grok-x86_64-linux = {
      url = "file+https://x.ai/cli/unified/agent-host-2.0.25-linux-x86_64";
      flake = false;
    };
    # Resolve new releases from
    # https://api2.cursor.sh/updates/api/download/stable/darwin-arm64/cursor.
    grok-build-desktop-aarch64-darwin = {
      url = "file+https://downloads.cursor.com/production/5f33098fd15d430a926ed47b4670d4ee2d1ee805/darwin/arm64/GrokBuild-darwin-arm64.dmg";
      flake = false;
    };
    opencode-aarch64-darwin = {
      url = "file+https://github.com/anomalyco/opencode/releases/download/v2.4.2/opencode-darwin-arm64.zip";
      flake = false;
    };
    opencode-aarch64-linux = {
      url = "file+https://github.com/anomalyco/opencode/releases/download/v2.4.2/opencode-linux-arm64.tar.gz";
      flake = false;
    };
    opencode-x86_64-linux = {
      url = "file+https://github.com/anomalyco/opencode/releases/download/v2.4.2/opencode-linux-x64.tar.gz";
      flake = false;
    };
    maki-aarch64-darwin = {
      url = "file+https://github.com/tontinton/maki/releases/download/v0.8.2/maki-v0.8.2-aarch64-apple-darwin.tar.gz";
      flake = false;
    };
    maki-aarch64-linux = {
      url = "file+https://github.com/tontinton/maki/releases/download/v0.8.2/maki-v0.8.2-aarch64-unknown-linux-musl.tar.gz";
      flake = false;
    };
    maki-x86_64-linux = {
      url = "file+https://github.com/tontinton/maki/releases/download/v0.8.2/maki-v0.8.2-x86_64-unknown-linux-musl.tar.gz";
      flake = false;
    };
    t3code-aarch64-darwin = {
      url = "file+https://github.com/pingdotgg/t3code/releases/download/v0.1.17/t3-0.1.17-darwin-arm64.tar.gz";
      flake = false;
    };
    t3code-aarch64-linux = {
      url = "file+https://github.com/pingdotgg/t3code/releases/download/v0.1.17/t3-0.1.17-linux-arm64.tar.gz";
      flake = false;
    };
    t3code-x86_64-linux = {
      url = "file+https://github.com/pingdotgg/t3code/releases/download/v0.1.17/t3-0.1.17-linux-x64.tar.gz";
      flake = false;
    };
    t3code-desktop-aarch64-darwin = {
      url = "file+https://github.com/pingdotgg/t3code/releases/download/v0.1.17/T3-Code-0.1.17-arm64.zip";
      flake = false;
    };
    # Matches the stock K3 Version 2 (QMK) firmware build of 2025-05-08.
    keychron-qmk = {
      url = "git+https://github.com/Keychron/qmk_firmware?ref=wls_2025q1&rev=bb1fb8ddd9c317fd2d63071082f65c0c5ddb749f&submodules=1&shallow=1";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-darwin,
      nixpkgs-newer,
      doom-emacs,
      home-manager,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      profiles = {
        home = ./profiles/home.nix;
        work = ./profiles/work.nix;
      };
      pkgsFor = system: (if lib.hasSuffix "-darwin" system then nixpkgs-darwin else nixpkgs).legacyPackages.${system};
      keydKeyboard = {
        ids = [ "*" ];
        settings.main.capslock = "esc";
      };
      keydSetup = pkgs: pkgs.linkFarm "dotfiles-keyd" {
        "bin/keyd" = lib.getExe pkgs.keyd;
        "default.conf" = pkgs.writeText "keyd-default.conf" ''
          [ids]
          ${lib.concatStringsSep "\n" keydKeyboard.ids}

          ${lib.generators.toINI { } keydKeyboard.settings}
        '';
        "uinput.conf" = pkgs.writeText "keyd-uinput.conf" "uinput\n";
        "keyd.service" = pkgs.writeText "keyd.service" ''
          [Unit]
          Description=keyd keyboard remapping daemon
          After=systemd-modules-load.service

          [Service]
          Type=exec
          ExecStart=/nix/var/nix/gcroots/dotfiles-keyd/bin/keyd
          Restart=on-failure

          [Install]
          WantedBy=multi-user.target
        '';
      };
      mkHome =
        system: username: homeDirectory: profile: extraModules: agentPaths:
        let pkgs = pkgsFor system;
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit agentPaths doom-emacs nixpkgs-newer;
            # Upstream v0.6.0 links SQLite but omits it from the Nix inputs.
            dfdu = inputs.dfdu.packages.${system}.default.overrideAttrs (old: {
              buildInputs = (old.buildInputs or [ ]) ++ [
                nixpkgs-newer.legacyPackages.${system}.sqlite
              ];
            });
            codexArchive = inputs."codex-${system}".outPath;
            claudeCodeManifest = lib.importJSON inputs.claude-code-manifest;
            herdr = pkgs.callPackage ./packages/herdr.nix {
              herdrBinary = inputs."herdr-${system}".outPath;
            };
            grok = pkgs.callPackage ./packages/grok.nix {
              grokBinary = inputs."grok-${system}".outPath;
            };
            grok-build-desktop =
              if inputs ? "grok-build-desktop-${system}" then
                pkgs.callPackage ./packages/grok-build-desktop.nix {
                  grokBuildDmg = inputs."grok-build-desktop-${system}".outPath;
                }
              else
                null;
            opencode = pkgs.callPackage ./packages/opencode.nix {
              opencodeArchive = inputs."opencode-${system}".outPath;
            };
            maki = pkgs.callPackage ./packages/maki.nix {
              makiArchive = inputs."maki-${system}".outPath;
            };
            t3code = pkgs.callPackage ./packages/t3code.nix ({
              t3Archive = inputs."t3code-${system}".outPath;
            } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
              t3DesktopArchive = inputs."t3code-desktop-${system}".outPath;
            });
            inherit (inputs) bazel-zsh-completion herdr-thumbs tridactyl ublock-origin multi-account-containers;
          };
          modules = [
            ./home.nix
            profile
            { home = { inherit username homeDirectory; }; }
          ] ++ extraModules;
        };
      localHome = profile:
        let
          system = builtins.currentSystem;
          username = builtins.getEnv "DOTFILES_USER";
          homeDirectory = builtins.getEnv "DOTFILES_HOME";
          localConfig = builtins.getEnv "DOTFILES_LOCAL_CONFIG";
          extraModules = lib.optional (localConfig != "" && builtins.pathExists localConfig) (import localConfig);
          agentPaths = {
            checkout = builtins.getEnv "DOTFILES_REPO";
            claude = builtins.getEnv "CLAUDE_CONFIG_DIR";
            codex = builtins.getEnv "CODEX_HOME";
          };
        in
        if username == "" || homeDirectory == "" then
          throw "Use ./bootstrap so Home Manager knows which user and home directory to configure."
        else if !(lib.elem system systems) then
          throw "Unsupported platform: ${system}"
        else
          mkHome system username homeDirectory profile extraModules agentPaths;
    in
    {
      homeConfigurations = lib.mapAttrs (_: localHome) profiles // { default = localHome profiles.home; };

      packages = lib.genAttrs systems (system:
        let
          pkgs = pkgsFor system;
          keychron-k3-firmware = pkgs.callPackage ./packages/keychron-k3-firmware.nix {
            keychronQmk = inputs.keychron-qmk;
            keymap = ./firmware/keychron-k3;
          };
        in {
          inherit (pkgs) git;
          inherit keychron-k3-firmware;
          flash-keychron-k3 = pkgs.callPackage ./packages/flash-keychron-k3.nix { inherit keychron-k3-firmware; };
          home-manager = home-manager.packages.${system}.home-manager;
        } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          keyd-setup = keydSetup pkgs;
        }
      );

      nixosModules.keyd = {
        services.keyd = {
          enable = true;
          keyboards.default = keydKeyboard;
        };
      };

      checks = lib.genAttrs systems (system:
        lib.mapAttrs (_: profile:
          (mkHome system "dotfiles-test" (
            if lib.hasSuffix "-darwin" system then "/Users/dotfiles-test" else "/home/dotfiles-test"
          ) profile [ ] { checkout = "/example/dotfiles"; }).activationPackage
        ) profiles
      );
    };
}
