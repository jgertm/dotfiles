{
  lib,
  stdenv,
  stdenvNoCC,
  makiArchive,
}:

stdenvNoCC.mkDerivation {
  pname = "maki";
  version = "0.8.2";
  src = makiArchive;
  # File inputs can arrive as store paths without an archive extension.
  unpackCmd = ''mkdir source && tar -xzf "$curSrc" -C source'';
  sourceRoot = "source";
  dontBuild = true;
  dontStrip = true;
  # Preserve the upstream macOS code signature; the Linux builds are static.
  dontFixup = stdenv.hostPlatform.isDarwin;
  installPhase = ''
    runHook preInstall
    install -Dm755 maki "$out/bin/maki"
    runHook postInstall
  '';
  meta = {
    description = "AI coding agent optimized for minimal use of context tokens";
    homepage = "https://maki.sh";
    license = lib.licenses.mit;
    platforms = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
    mainProgram = "maki";
  };
}
