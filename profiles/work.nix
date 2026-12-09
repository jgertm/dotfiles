{ config, grok, grok-build-desktop, lib, pkgs, ... }:

{
  # Add public work packages and settings here.

  dotfiles.agentMemories.brag-document = {
    file = "work/brag-document.md";
    title = "Brag document";
    description = "record my achievements in ~/BRAG.md whenever work produces a review-worthy outcome; read at the start of every session.";
  };

  # Grok Build loads every *.md here as a user rule in all projects.
  home.file.".grok/rules/dotfiles-agent-memory.md".source = config.dotfiles.agentInstructions;

  home.packages = [
    (pkgs.writeShellScriptBin "grok" ''
      export GROK_DISABLE_AUTOUPDATER=1
      exec ${grok}/bin/grok "$@"
    '')
  ] ++ lib.optional (grok-build-desktop != null) grok-build-desktop;

  # T3's `cursor` driver is Grok Build. It bundles its own agent worker and
  # signs in through the browser, so the account stays in T3's private state.
  dotfiles.t3code.settings = {
    providerInstances = {
      cursor = {
        driver = "cursor";
        displayName = "Cursor";
        enabled = true;
        usageAccess = "allowed";
      };
      # T3 enables these by default; this profile doesn't install them.
      claudeAgent = { driver = "claudeAgent"; enabled = false; };
      codex = { driver = "codex"; enabled = false; };
    };
    providerModelPreferences.cursor = {
      hiddenModels = [
        "auto-smart"
        "default"
        "grok-4.7"
        "composer-2.5"
        "gemini-4-neon"
        "gpt-6.2-sol"
        "gpt-6-sol"
        "gemini-4-carbon"
        "gemini-4-hydrogen"
        "gemini-4-argon"
        "gpt-5.6-sol"
        "gpt-6-astra"
        "gemini-3.8-flash"
        "muse-spark-1.3"
        "gpt-6.1-terra"
        "gpt-5.6-terra"
        "muse-wonder-1.0"
        "gpt-6-luna"
        "gpt-5.6-luna"
        "claude-haiku-5-5"
        "claude-sonnet-4-5"
        "gpt-5-mini"
        "kimi-k3"
        "kimi-k2.7-code"
        "glm-5.2"
        "glm-5p3"
        "glm-5p3-flash"
      ];
      modelOrder = [ ];
    };
  };
}
