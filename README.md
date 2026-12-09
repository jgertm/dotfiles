# Dotfiles

Nix and Home Manager configuration for Apple Silicon Macs and 64-bit ARM or x86 Linux.

Run this as your regular user to install into `~/Dropbox/dotfiles`. On a work machine, replace `home` with `work`.

```sh
curl -fsSL https://raw.githubusercontent.com/jgertm/dotfiles/main/bootstrap | bash -s -- --profile home
```

To install elsewhere, append `--dir "$HOME/src/dotfiles"` to the command above.

Already have a checkout? Run `./bootstrap` from its directory. It reuses your saved profile and defaults to `home` on first use. To select the work profile, run `./bootstrap --profile work`.

Open a new terminal after setup.
