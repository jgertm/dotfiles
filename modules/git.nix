{ config, pkgs, ... }:

let
  gh = "${pkgs.gh}/bin/gh";
  # gh's own helper only serves the active account; honor a requested username
  # (credential.<url>.username) so repositories can pin different accounts.
  ghCredential = pkgs.writeShellScript "git-credential-gh-account" ''
    [ "$1" = get ] || exit 0
    request= host= username=
    while IFS= read -r line && [ -n "$line" ]; do
      request+="$line"$'\n'
      case $line in
        host=*) host=''${line#host=} ;;
        username=*) username=''${line#username=} ;;
      esac
    done
    if [ -z "$username" ]; then
      exec ${gh} auth git-credential get <<<"$request"
    fi
    token=$(${gh} auth token --hostname "''${host#gist.}" --user "$username" 2>/dev/null) || exit 0
    printf 'protocol=https\nhost=%s\nusername=%s\npassword=%s\n' "$host" "$username" "$token"
  '';
in
{
  programs.git = {
    enable = true;
    ignores = [ ".DS_Store" ];
    includes = [ { path = "~/.gitconfig.local"; } ];
    lfs.enable = true;

    settings = {
      # Use the existing gh login for non-interactive HTTPS clones (including T3).
      # Keep gh's own preferences and credential files writable and unmanaged.
      credential."https://github.com".helper = [ "" "${ghCredential}" ];
      credential."https://gist.github.com".helper = [ "" "${ghCredential}" ];
      init.defaultBranch = "main";
      pull.rebase = true;
      rebase = {
        autoStash = true;
        autoSquash = true;
      };
      push = {
        default = "simple";
        autoSetupRemote = true;
      };
      fetch.prune = true;
      merge.conflictStyle = "zdiff3";
      rerere = {
        enabled = true;
        autoUpdate = false;
      };
      diff = {
        algorithm = "histogram";
        colorMoved = "zebra";
      };
      core.editor = config.home.sessionVariables.EDITOR;
      commit.verbose = true;
      branch.sort = "-committerdate";
      user = {
        name = "Tim Jäger";
        email = "6616642+jgertm@users.noreply.github.com";
        useConfigOnly = true;
      };
      alias.root = "rev-parse --show-toplevel";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
}
