{ config, opencode, ... }:

let
  model = "openrouter/deepseek/deepseek-v4.1-flash-1017";
in
{
  dotfiles.t3code.settings.providerInstances.opencode = {
    driver = "opencode";
    displayName = "OpenCode";
    enabled = true;
    # The profile path stays stable across upgrades and doesn't depend on
    # the PATH T3 inherited at launch.
    config.binaryPath = "${config.home.profileDirectory}/bin/opencode";
  };

  programs.opencode = {
    enable = true;
    package = opencode;
    settings = {
      inherit model;
      small_model = model;
      enabled_providers = [ "openrouter" "allmodels" ];
      # Nix pins the version; nothing leaves the machine via share links.
      autoupdate = false;
      share = "disabled";
      # Approve every shell
      # command and file change. T3's full-access mode overrides this per thread.
      permission = {
        bash = "ask";
        edit = "ask";
      };
      # The key lives in OpenCode's private credential store
      # (`opencode auth login allmodels`) or in ALLMODELS_API_KEY.
      provider.openrouter.options.apiKey = "{file:~/.local/share/opencode/keys/openrouter}";
      provider.allmodels = {
        npm = "@ai-sdk/openai-compatible";
        name = "AllModels";
        env = [ "ALLMODELS_API_KEY" ];
        options.baseURL = "https://api.allmodels.io/oai";
        models."deepseek/deepseek-v4.1-flash-abliterated".name = "DeepSeek V4.1 Flash Abliterated";
      };
    };
  };
}
