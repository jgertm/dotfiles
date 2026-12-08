# Dotfiles

Nix and Home Manager configuration for Apple Silicon macOS and 64-bit ARM and x86 Linux.

## Install

For a quick install, run this as your regular user with Bash, `curl`, and `tar`
available. It downloads the current `main` branch to `~/Dropbox/dotfiles` and
refuses to overwrite an existing destination.

```sh
curl -fsSL https://raw.githubusercontent.com/jgertm/dotfiles/main/bootstrap |
  bash -s -- --profile home
```

Append `--dir "$HOME/src/dotfiles"` to choose another destination. `--dir` is
only for piped installs; `--check` requires an existing checkout. Once Home
Manager installs Git, bootstrap turns the downloaded snapshot into a Git
repository with `main` tracking `origin/main` over HTTPS. Existing files are
preserved; any differences from the fetched commit appear as local changes.
Existing Git checkouts keep their branches and remotes unchanged.

If you cloned the repository or already extracted an archive, run bootstrap from that directory.

```sh
./bootstrap --profile home
```

Use `--profile work` on a work machine. Bootstrap installs Nix if needed, enables flakes system-wide, and activates Home Manager. The Nix setup may ask for administrator access. It brings its own pinned Git, so macOS doesn't need the Xcode Command Line Tools. Finally it adds the checkout as a T3 Code project. Open a new terminal after activation.

Bootstrap remembers the selected profile on each machine. `./bootstrap` reuses it and defaults to `home` on a fresh system. `./bootstrap --check --profile work` evaluates the work profile without activating or saving it.

The home profile installs Claude Code, Codex, and OpenCode; the work profile
uses Grok Build instead. In Codex, use `/hooks` to review and trust the Herdr session hook.

### Playwright MCP browsers

On the home profile, Home Manager registers four isolated browser servers in Codex and Claude:

- `playwright-chrome` and `playwright-firefox` launch headless for background automation.
- `playwright-chrome-headed` and `playwright-firefox-headed` open visible browser windows.

Choose the corresponding MCP server for the browser and launch mode you need.
The Chrome servers use Playwright's Chromium. Headed launches require a graphical
session; on Linux, the MCP client must inherit the appropriate display environment.
Run `./bootstrap` to register the servers, then restart your agent session to load them.

### Caps Lock → Escape

- **macOS** · Open **System Settings → Keyboard → Keyboard Shortcuts → Modifier Keys**. Choose a keyboard, set **Caps Lock Key** to **Escape**, and repeat for each keyboard you use.
- **Linux** · Bootstrap installs and enables keyd with sudo on systemd-based distributions. On NixOS, add this flake’s `nixosModules.keyd` to your system configuration’s `modules` list and rebuild. On other init systems, install keyd, set `capslock = esc` under `[main]` for all keyboards in `/etc/keyd/default.conf`, and enable the service.

## Maintain

- Edit `home.nix` and `modules/` for shared settings. Edit `profiles/home.nix` or `profiles/work.nix` for public settings specific to that context.
- For one machine, add an optional Home Manager module at `${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/local.nix`. Keep credentials outside Nix and outside the checkout.
- After pulling or editing, run `./bootstrap --check` and then `./bootstrap`. In a Git checkout, stage new files before evaluating so the flake can see them.
- To update a branch input, run `nix flake update <input>`. For a versioned release asset, update its URL in `flake.nix` and run `nix flake lock`. Review `flake.lock` before applying.
- Git defaults to Tim Jäger's GitHub noreply identity. Override it in `~/.gitconfig.local` or in each repository when needed.

## OpenCode

On the home profile, Home Manager installs the official OpenCode release binary pinned in
`flake.lock` and writes `~/.config/opencode/opencode.json` from
`modules/opencode.nix`. It defaults to DeepSeek V4.1 Flash 1017 through OpenRouter.
The abliterated DeepSeek model is also available through AllModels. Shell
commands and file edits require approval. To upgrade, update
the three OpenCode input URLs in `flake.nix` and the version in
`packages/opencode.nix`, run `nix flake lock`, then run `./bootstrap`.

OpenCode reads the OpenRouter API key from
`~/.local/share/opencode/keys/openrouter`, a private file with mode 0600.

## T3 Code

Home Manager installs official T3 Code release archives pinned in `flake.lock`.
macOS uses the signed desktop bundle; Linux installs the headless CLI.
On macOS it merges Iosevka preferences into writable T3 settings and
publishes the Tokyo Night theme from `config/t3code/`. The desktop updater is
disabled. The home profile enables T3's OpenCode provider, pointed at the
profile's `opencode` binary; Claude and Codex are enabled by T3's defaults.
The work profile instead enables only Grok Build (T3's `cursor` driver) and
manages its hidden models. Sign in to Grok Build in T3 once per machine.
Other profiles and modules can merge keys into T3's `settings.json` through
`dotfiles.t3code.settings`.
To upgrade, update the four T3 input URLs in `flake.nix` and the
package version in `packages/t3code.nix`, run `nix flake lock`, then run `./bootstrap`.

Configure remote environments and route preferences in T3 itself. Pairing
credentials and the encrypted route catalog belong to T3's private writable
state, not Git or the Nix store. Provider logins likewise stay on the machine
running agents. Service and network configuration are outside this repository.
