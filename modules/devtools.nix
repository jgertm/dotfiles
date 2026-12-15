{ config, dfdu, nixpkgs-newer, pkgs, ... }:

let
  newer = nixpkgs-newer.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  jdk = newer.temurin-bin-27;
  system = pkgs.stdenv.hostPlatform.system;
  releasePlatform = {
    aarch64-darwin = "darwin_arm64";
    aarch64-linux = "linux_arm64";
    x86_64-linux = "linux_amd64";
  }.${system};
  sternVersion = "1.35.0";
  sternArchive = pkgs.fetchurl {
    url = "https://github.com/stern/stern/releases/download/v${sternVersion}/stern_${sternVersion}_${releasePlatform}.tar.gz";
    sha256 = {
      aarch64-darwin = "951ba00a33ea09b9e64c8ab7b71443b9be4d65f6f6c91b184fbec6d684d9dd0a";
      aarch64-linux = "b12f5e2ee0d01f6f21e0759cced0be2d8df9cd4e93e6a3cf11393170ae0f43cf";
      x86_64-linux = "03729b01a8fcfab25f6ea53389bd38bc37400ff86d90cd2dcda541f248cf843e";
    }.${system};
  };
  kubeLineageArchive = pkgs.fetchurl {
    url = "https://github.com/tohjustin/kube-lineage/releases/download/v0.5.0/kube-lineage_${releasePlatform}.tar.gz";
    sha256 = {
      aarch64-darwin = "208c96fb9f1caf8bff514dddaadc54c9ab3635b1c1f3e8ae5ee0645f08f18907";
      aarch64-linux = "db4a0325f65c5372cefc5f56317b5e213b2b2f61dd2c027c34c808d11f2bfd41";
      x86_64-linux = "6b0d3cfea813fb6389a463d5ec556f04dcda0f74b6cecfe61e330aab730fee7f";
    }.${system};
  };
  kubectlPlugins = pkgs.runCommand "kubectl-plugins" { } ''
    mkdir -p "$out/bin"
    tar -xzf ${sternArchive} stern
    tar -xzf ${kubeLineageArchive} kube-lineage
    install -m755 stern "$out/bin/kubectl-stern"
    install -m755 kube-lineage "$out/bin/kubectl-lineage"
    ln -s ${pkgs.kube-capacity}/bin/kube-capacity "$out/bin/kubectl-resource_capacity"
    ln -s ${pkgs.kubectx}/bin/kubectx "$out/bin/kubectl-ctx"
    ln -s ${pkgs.kubectx}/bin/kubens "$out/bin/kubectl-ns"
  '';
  # Only the GNU tools scripts rely on, so the rest of macOS's BSD userland
  # (ls, date, stat, ...) keeps its behavior. The multi-call coreutils binary
  # rejects names it wasn't built with, so the g-prefixed links come from
  # coreutils-prefixed.
  gnuCoreutils = pkgs.runCommand "gnu-coreutils-subset" { } ''
    mkdir -p "$out/bin"
    for tool in sha256sum timeout; do
      ln -s ${pkgs.coreutils}/bin/$tool "$out/bin/$tool"
      ln -s ${pkgs.coreutils-prefixed}/bin/g$tool "$out/bin/g$tool"
    done
  '';
in
{
  nixpkgs.config.allowUnfreePackages = [ "1password-cli" ];

  programs.java = {
    enable = true;
    package = jdk;
  };
  programs.k9s.enable = true;

  home.file =
    let
      k9sConfig =
        if pkgs.stdenv.hostPlatform.isDarwin && !config.xdg.enable then
          "Library/Application Support/k9s"
        else
          "${config.xdg.configHome}/k9s";
    in
    {
      "${k9sConfig}/views.yaml".source = ../config/k9s/views.yaml;
    };

  # gh discovers extensions here, not on PATH. programs.gh would also take over
  # gh's writable config.yml.
  xdg.dataFile."gh/extensions/gh-stack/gh-stack".source = "${pkgs.gh-stack}/bin/gh-stack";

  home.packages = with pkgs; [
    _1password-cli
    awscli2
    babashka
    bat
    btop
    (clojure.override { inherit jdk; })
    dfdu
    dust
    eza
    fd
    fzf
    gh
    glances
    gnuCoreutils
    go-containerregistry # crane
    htop
    jq
    kubectl
    kubectlPlugins
    kubectl-tree
    (leiningen.override { inherit jdk; })
    lnav
    ncdu
    nodejs_24
    ripgrep
    rsync
    sd
    tree
    uv
    viddy
  ];
}
