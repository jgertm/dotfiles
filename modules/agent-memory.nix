{ agentPaths, config, lib, pkgs, ... }:

let
  memoryPath = "dotfiles/agent-memory";
  # Link the checkout so agents can edit memories in place; the read-only copy
  # only serves configurations built without a known checkout.
  memoryRoot =
    if agentPaths.checkout != "" then
      "${agentPaths.checkout}/config/agent-memory"
    else
      "${config.xdg.configHome}/${memoryPath}";
  entries = lib.sortOn (entry: entry.title) (lib.attrValues config.dotfiles.agentMemories);
in
{
  options.dotfiles = {
    agentMemories = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule {
        options = {
          file = lib.mkOption {
            type = lib.types.str;
            description = "Path relative to config/agent-memory/.";
          };
          title = lib.mkOption { type = lib.types.str; };
          description = lib.mkOption {
            type = lib.types.str;
            description = "When the memory applies; agents decide from this whether to read it.";
          };
        };
      });
      default = { };
      description = "Memories indexed in the generated agent instructions.";
    };

    agentInstructions = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      description = "Generated instructions that index the agent memories.";
    };
  };

  config = {
    dotfiles.agentMemories = {
      tao-of-tim = {
        file = "tao-of-tim.md";
        title = "Tao of Tim";
        description = "principles for writing, testing, and building software.";
      };
      builds-tests-and-logs = {
        file = "builds-tests-and-logs.md";
        title = "Builds, tests, and logs";
        description = "check exit status and keep log paths stable.";
      };
      watch-ci = {
        file = "watch-ci.md";
        title = "Watch CI";
        description = "wait for a PR, workflow run, or individual job to finish after pushing.";
      };
      clojure-development = {
        file = "clojure-development.md";
        title = "Clojure development";
        description = "use the project's live REPL.";
      };
      dependency-versions = {
        file = "dependency-versions.md";
        title = "Dependency versions";
        description = "look up a new dependency's latest release on GitHub.";
      };
    };

    dotfiles.agentInstructions = pkgs.writeText "dotfiles-agent-instructions.md" (
      lib.optionalString (agentPaths.checkout != "") ''
        My Nix and Home Manager dotfiles checkout is at `${agentPaths.checkout}`. Edit that checkout when I ask to change my dotfiles.

      ''
      + ''
        # Agent memories

        Each entry below links to a memory file. Read a memory as soon as its
        description applies to the task, then follow it. Once read, keep using it
        from context instead of rereading it on every turn; read it again only when
        it has changed or its contents are missing after compaction. Preserve the
        memories you have read in compaction summaries.

        You may edit a memory file when I ask you to remember, change, or forget
        something. To add or remove a memory, also update its index entry in
        `modules/agent-memory.nix` or the profile that declares it, then run
        bootstrap. Do not edit this generated file directly.

      ''
      + lib.concatMapStrings (entry: ''
        - [${entry.title}](${memoryRoot}/${entry.file}) — ${entry.description}
      '') entries
    );

    xdg.configFile."${memoryPath}".source = ../config/agent-memory;
  };
}
