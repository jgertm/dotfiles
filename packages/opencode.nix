{
  lib,
  stdenv,
  stdenvNoCC,
  unzip,
  autoPatchelfHook,
  opencodeArchive,
}:

stdenvNoCC.mkDerivation {
  pname = "opencode";
  version = "2.4.2";
  src = opencodeArchive;
  # File inputs can arrive as store paths without an archive extension.
  unpackCmd =
    if stdenv.hostPlatform.isDarwin then ''unzip -q "$curSrc" -d source'' else ''mkdir source && tar -xzf "$curSrc" -C source'';
  sourceRoot = "source";
  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [ unzip ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];
  dontBuild = true;
  # Bun appends the application to the executable; stripping would drop it.
  dontStrip = true;
  # Preserve the upstream macOS code signature.
  dontFixup = stdenv.hostPlatform.isDarwin;
  installPhase = ''
    runHook preInstall
    install -Dm755 opencode "$out/bin/opencode"
    runHook postInstall
  '';
  meta = {
    description = "AI coding agent for the terminal";
    homepage = "https://opencode.ai";
    license = lib.licenses.mit;
    platforms = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
    mainProgram = "opencode";
  };
}
