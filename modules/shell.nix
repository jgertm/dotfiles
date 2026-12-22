{ bazel-zsh-completion, config, lib, pkgs, ... }:

let
  # A real executable rather than an alias, so tools that spawn `bazel` (the
  # Aspect CLI) and non-interactive shells find it too.
  bazel = pkgs.writeShellScriptBin "bazel" ''
    exec ${pkgs.bazelisk}/bin/bazelisk "$@"
  '';
  # The bazelisk package also ships a Go sha256sum helper that would shadow
  # GNU sha256sum.
  bazelisk = pkgs.runCommand "bazelisk-bin" { } ''
    mkdir -p "$out/bin"
    ln -s ${pkgs.bazelisk}/bin/bazelisk "$out/bin/bazelisk"
  '';
  # Upstream looks up //packages below the current directory, not the workspace
  # root, matches their names case-sensitively, stops completing flags after a
  # target, and knows nothing about the arguments of what `bazel run` starts.
  bazelCompletion = pkgs.runCommand "bazel-zsh-completion" { } ''
    install -Dm644 ${bazel-zsh-completion} "$out/share/zsh/site-functions/_bazel"
    install -m644 ${../config/zsh/_bazel_run_args} "$out/share/zsh/site-functions/_bazel_run_args"
    substituteInPlace "$out/share/zsh/site-functions/_bazel" \
      --replace-fail '#compdef bazel' '#compdef bazel bazelisk' \
      --replace-fail 'workspace=$PWD' 'workspace=$PWD
      if [[ "''${(e)PREFIX}" == //* ]]; then
        local -a roots=((../)#(MODULE.bazel|REPO.bazel|WORKSPACE|WORKSPACE.bazel)(N:a:h))
        # Ancestors are prefixes of each other, so the innermost sorts last.
        workspace=''${''${(O)roots}[1]:-$PWD}
      fi' \
      --replace-fail '*::''${cmd_type}:' '*:''${cmd_type}:' \
      --replace-fail '    _bazel_get_options $cmd
' '    [[ $cmd == run ]] && _bazel_run_args && return
    _bazel_get_options $cmd
' \
      --replace-fail 'paths=(''${^package_roots}/''${pfx}*(/))' \
        'paths=(''${^package_roots}/''${(M)pfx##*/}(#i)''${pfx##*/}*(/))'
    # Loading the file only defines _bazel, which wastes a shell's first Tab.
    echo '_bazel "$@"' >> "$out/share/zsh/site-functions/_bazel"
  '';
in
{
  home.sessionPath = [
    "${config.home.profileDirectory}/bin"
    "$HOME/.local/bin"
  ];
  home.packages = [ bazel bazelisk bazelCompletion pkgs.bazel-watcher pkgs.tmux ];

  # New shells trust the completion dump for a day; drop it so that they notice
  # added and removed completions.
  home.activation.resetZshCompletionDump = lib.hm.dag.entryAfter [ "installPackages" ] ''
    run rm -f -- "''${XDG_CACHE_HOME:-$HOME/.cache}"/zsh/zcompdump-*
  '';

  programs = {
    zsh = {
      enable = true;
      defaultKeymap = "viins";
      autosuggestion.enable = true;
      fastSyntaxHighlighting.enable = true;
      shellAliases = import ./aliases.nix;

      # macOS's path_helper in /etc/zprofile moves system directories first, and
      # session variables inherited from a parent shell aren't re-exported.
      # Otherwise /usr/bin/git, a stub without the Command Line Tools, wins.
      profileExtra = ''
        typeset -U path
        path=(${lib.concatMapStringsSep " " (dir: ''"${dir}"'') config.home.sessionPath} $path)
      '';

      # Audit completion paths at most once a day. The fast path only reads
      # a dump created by this user; the slow path ignores insecure fpaths.
      completionInit = ''
        () {
          autoload -Uz compinit
          zmodload zsh/stat || { compinit -i -D; return; }
          local dump="''${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-$ZSH_VERSION"
          local cache_dir="''${dump:h}" scratch
          local -A cache_info dump_info
          local -a fresh=("$dump"(.Nmh-24))

          if [[ ! -d $cache_dir ]]; then
            (umask 077; mkdir -p -- "$cache_dir") || { compinit -i -D; return; }
          fi
          if [[ ! -O $cache_dir || -L $cache_dir ]] || ! zstat -H cache_info -- "$cache_dir" || (( cache_info[mode] & 8#022 )); then
            compinit -i -D
          elif (( ''${#fresh} )) && [[ -O $dump && ! -L $dump && ! -e $dump.zwc ]] &&
               zstat -H dump_info -- "$dump" && (( !(dump_info[mode] & 8#022) )); then
            compinit -C -d "$dump"
          elif scratch=$(mktemp -d "$cache_dir/build.XXXXXXXX"); then
            compinit -i -d "$scratch/dump"
            if [[ -f $scratch/dump && ! -d $dump ]]; then
              mv -f -- "$scratch/dump" "$dump"
            fi
            rm -f -- "$scratch/dump"
            rmdir -- "$scratch"
          else
            compinit -i -D
          fi
        }

        zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}'
        # Bazel's flags and commands are slow to list, so keep them between shells.
        zstyle ':completion:*:*:bazel*:*' use-cache on
        zstyle ':completion:*:*:bazel*:*' cache-path "''${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"
      '';
    };

    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };

    # z jumps to the most used directory that matches; zi picks one with fzf.
    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = true;
        format = ''
          $fill $git_branch$directory$username@$hostname$time
          $status$character
        '';
        fill = {
          style = "grey";
          symbol = "·";
        };
        status = {
          disabled = false;
          format = "([$status ]($style))";
        };
        hostname = {
          format = "[$hostname]($style)";
          ssh_only = false;
          style = "bold underline white";
          trim_at = "";
        };
        username = {
          format = "[$user]($style)";
          show_always = true;
          style_root = "bold red";
          style_user = "bold white";
        };
        directory.format = "[$path]($style) ";
        git_branch.format = " [$symbol$branch]($style):";
        character = {
          success_symbol = "[>](bold green)";
          error_symbol = "[<](bold red)";
          vimcmd_symbol = "[_](bold dimmed white)";
        };
        time = {
          disabled = false;
          format = "[\\[$time\\]]($style)";
        };
      };
    };

    atuin = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        filter_mode = "global";
        auto_sync = false;
        keymap_mode = "vim-insert";
      };
    };
  };
}
