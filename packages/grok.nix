{
  lib,
  stdenvNoCC,
  grokBinary,
}:

stdenvNoCC.mkDerivation {
  pname = "grok";
  version = "2.0.15";

  src = grokBinary;

  dontUnpack = true;
  dontBuild = true;
  # The executable carries its runtime as an appended payload, and the macOS
  # build is code-signed; patching or stripping it would break either.
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/grok"
    runHook postInstall
  '';

  meta = {
    description = "Grok Build, xAI's coding agent for the terminal";
    homepage = "https://x.ai/cli";
    platforms = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
    mainProgram = "grok";
  };
}
