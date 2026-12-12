{
  writeShellApplication,
  wb32-dfu-updater,
  keychron-k3-firmware,
}:

writeShellApplication {
  name = "flash-keychron-k3";
  runtimeInputs = [ wb32-dfu-updater ];
  # Never pass --toolbox-mode: disabling read protection erases the flash.
  text = ''
    firmware=''${1:-${keychron-k3-firmware}/keychron-k3-typing-guard.bin}
    echo "Flashing $firmware"
    echo "Switch the K3 to cable mode, then hold Esc while plugging in the USB cable."
    wb32-dfu-updater_cli -w -D "$firmware"
    wb32-dfu-updater_cli -R
  '';
}
