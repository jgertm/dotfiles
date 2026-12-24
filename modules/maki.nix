{ config, maki, ... }:

{
  # T3 has no Maki driver; its ACP driver runs `maki acp` as a local command.
  dotfiles.t3code.settings.providerInstances.maki = {
    driver = "acpRegistry";
    displayName = "Maki";
    enabled = true;
    config = {
      source = "local";
      # The profile path stays stable across upgrades and doesn't depend on
      # the PATH T3 inherited at launch.
      commandPath = "${config.home.profileDirectory}/bin/maki";
      commandArgs = [ "acp" ];
    };
  };

  home.packages = [ maki ];

  # The OpenRouter key lives in Maki's private credential store
  # (`maki auth login openrouter`) or in OPENROUTER_API_KEY.
  xdg.configFile."maki/init.lua".text = ''
    maki.setup({
      provider = { default_model = "openrouter/deepseek/deepseek-v4.1-flash-1214" },
      ui = { theme = "tokyonight" },
    })
  '';
}
