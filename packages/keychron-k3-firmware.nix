{
  lib,
  stdenvNoCC,
  qmk,
  keychronQmk,
  keymap,
}:

let
  keyboard = "keychron/k3_version_3/ansi/white";
in
stdenvNoCC.mkDerivation {
  pname = "keychron-k3-firmware";
  version = "0-unstable-2025-05-06";

  src = keychronQmk;

  nativeBuildInputs = [ qmk ];

  # The K3 Version 2 (QMK, 3434:1133) shares the K3 Version 3 ANSI white
  # board; the keymap's config.h restores the Version 2 USB identity.
  postPatch = ''
    cp -r ${keymap} keyboards/${keyboard}/keymaps/typing_guard
    chmod -R u+w keyboards/${keyboard}/keymaps/typing_guard
  '';

  # SKIP_VERSION fixes the build date. VIA derives its EEPROM magic from it,
  # so reflashing an identical build keeps the keymap stored on the keyboard.
  buildPhase = ''
    runHook preBuild
    export HOME=$TMPDIR QMK_HOME=$PWD
    qmk compile -kb ${keyboard} -km typing_guard -e SKIP_GIT=yes -e SKIP_VERSION=yes
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 .build/keychron_k3_version_3_ansi_white_typing_guard.bin $out/keychron-k3-typing-guard.bin
    runHook postInstall
  '';

  meta = {
    description = "QMK firmware for the Keychron K3 Version 2 (QMK) that ignores arrows typed mid-word";
    homepage = "https://github.com/Keychron/qmk_firmware";
    license = lib.licenses.gpl2Plus;
  };
}
