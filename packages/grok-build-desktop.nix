{
  stdenvNoCC,
  undmg,
  grokBuildDmg,
}:

stdenvNoCC.mkDerivation {
  pname = "grok-build-desktop";
  version = "3.33.34";

  src = grokBuildDmg;
  # File inputs arrive as store paths without the .dmg extension undmg's hook expects.
  unpackCmd = ''undmg "$curSrc"'';
  sourceRoot = "Grok Build.app";
  nativeBuildInputs = [ undmg ];

  dontBuild = true;
  # The bundle is notarized; patching or stripping it would break the signature.
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications/Grok Build.app" "$out/bin"
    cp -R . "$out/Applications/Grok Build.app"
    ln -s "$out/Applications/Grok Build.app/Contents/Resources/app/bin/grok-build" "$out/bin/grok-build"
    runHook postInstall
  '';

  meta = {
    description = "Grok Build desktop app with the Agents Window";
    homepage = "https://docs.grok.com/build";
    platforms = [ "aarch64-darwin" ];
    mainProgram = "grok-build";
  };
}
