{ opencode, ... }:

let
  model = "allmodels/deepseek/deepseek-v4.1-flash-abliterated";
in
{
  programs.opencode = {
    enable = true;
    package = opencode;
    settings = {
      inherit model;
      small_model = model;
      # Expose only this provider, even when other credentials are present.
      enabled_providers = [ "allmodels" ];
      # Nix pins the version; nothing leaves the machine via share links.
      autoupdate = false;
      share = "disabled";
      # This model has had refusal training removed: approve every shell
      # command and file change. T3's full-access mode overrides this per thread.
      permission = {
        bash = "ask";
        edit = "ask";
      };
      # The key lives in OpenCode's private credential store
      # (`opencode auth login allmodels`) or in ALLMODELS_API_KEY.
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
