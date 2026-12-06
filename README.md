# Dotfiles

Dotfiles and machine setup for macOS and Linux (Bazzite, a Fedora Atomic
desktop with KDE Plasma), managed by [mise](https://mise.jdx.dev):
[`[dotfiles]`](https://mise.jdx.dev/dotfiles.html) links the config files into
place and [`mise bootstrap`](https://mise.jdx.dev/bootstrap.html) installs the
packages and runs the one-off setup. Everything is declared in
[`mise.toml`](mise.toml), which both systems share, and
[`mise.linux.toml`](mise.linux.toml), which holds the Linux-only parts.

## New Mac

```bash
# git comes with the Xcode Command Line Tools
xcode-select --install

# sign in to the App Store first if you want the mas: apps installed

# mise installs to ~/.local/bin
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"

git clone https://github.com/petermueller/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
mise trust

mise bootstrap --dry-run   # preview
mise bootstrap             # asks for your password: /opt/homebrew, pkg installers, Touch ID for sudo, chsh to fish
```

Then open a new terminal (fish is the login shell from then on) and finish by
hand:

```bash
cd ~/dev/dotfiles
mise bootstrap             # second run: App Store apps are skipped until `mas` is on PATH
gh auth login              # GitHub CLI
atuin login                # shell history sync
mise run gpg-key           # imports the GPG signing key from Bitwarden (prompts for login)
mise run zen-shortcuts     # Zen keyboard shortcuts: start Zen once and quit it first
```

## New Linux machine

Bazzite already ships git, fish, Flatpak with Flathub, and Homebrew.

```bash
# mise installs to ~/.local/bin
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"

git clone https://github.com/petermueller/dotfiles.git ~/dev/dotfiles
cd ~/dev/dotfiles
mise trust

mise bootstrap --dry-run   # preview
mise bootstrap             # asks for your password: layers Ghostty and Docker with rpm-ostree, sets the login shell to fish
```

Reboot, so the layered packages and the login shell take effect, then finish
by hand:

```bash
cd ~/dev/dotfiles
mise bootstrap             # second run: adds you to the docker group and enables docker.socket (log out and in after)
gh auth login              # GitHub CLI, also git's credential helper
atuin login                # shell history sync
mise run gpg-key           # imports the GPG signing key from Bitwarden (prompts for login)
mise run zen-shortcuts     # Zen keyboard shortcuts: start Zen once and quit it first
```

What differs from macOS:

- **Login shell**: fish, as on macOS. Fedora Atomic has no `chsh`, so mise
  skips its own step and the `linux-system` task runs `usermod` instead.
- **Apps** are Flatpaks, declared in `mise.linux.toml`. Ghostty has no
  Flatpak and is layered onto the image. VS Code is a Homebrew cask that the
  `linux-casks` task installs with `brew`.
- **Command-line tools** are the same Homebrew formulae, in
  `/home/linuxbrew/.linuxbrew`. Tools the image ships are not installed again.
- **Caps Lock as Control** is an xkb option in Plasma's `kxkbrc`.
- **Erlang** is compiled from source by mise, which takes about two minutes.
  mise's prebuilt Linux builds are made for Ubuntu and their crypto library
  does not load on Fedora. `~/.kerlrc` points the build at Homebrew's OpenSSL
  and ncurses. The tool versions are in `linux/.config/mise/config.toml`.
- **Containers**: Docker Engine, layered onto the image, instead of Docker
  Desktop. It runs natively, so there is no VM. The `linux-system` task adds
  you to the `docker` group and enables `docker.socket`.
- No Touch ID for sudo, and no `DefaultKeyBinding.dict`.

## SSH keys

SSH keys are not copied to disk. On every ssh call, `~/.ssh/config` runs
`~/.ssh/pick-agent`, which uses the first SSH agent that answers with a key:
Bitwarden Desktop's (the App Store build on macOS, declared as a `mas:`
package; the Flatpak on Linux), then 1Password's. Turn the agent on in the
app's settings; no new shell is needed. With no such agent running, ssh falls
back to the system agent (`SSH_AUTH_SOCK`), which is also the only agent
`ssh-add` talks to. Hosts that should stay out of this repo go in
`~/.ssh/config.local`. `mise run ssh-key` still exists for a machine where an
agent is not an option.

The files are symlinks into this checkout, so keep it where it is (the
`dotfiles` alias expects `~/dev/dotfiles`). If it moves, run `mise dot apply`
again from the new location.

## What's included

- **Fish shell** with Tide prompt and curated plugins (via fisher)
- **Packages**: Homebrew formulae, casks and fonts, installed by mise itself.
  Homebrew does not need to be installed. On Linux, Flatpak apps as well
- **Development tools** (Git, GitHub CLI, Docker, VS Code, Elixir)
- **Modern CLI tools** (bat, eza, ripgrep, fzf, atuin)
- **Terminal configs** (Alacritty, Ghostty, tmux)
- **macOS enhancements** (Touch ID for sudo, key bindings, Caps Lock as
  Control)
- **Linux**: Caps Lock as Control in KDE Plasma

## Layout

| Path | What |
| --- | --- |
| `mise.toml` | Every dotfile entry, package, LaunchAgent and task that macOS and Linux share, and the macOS-only ones |
| `mise.linux.toml` | Linux only: Flatpaks, the layered package, keyboard options. Loaded on Linux because `.miserc.toml` sets `auto_env` |
| `home/` | Mirrors `$HOME`; linked into place |
| `macos/` | Files that are only linked on macOS |
| `linux/` | Files that are only linked on Linux |
| `files/` | Files that are copied once instead of linked (`gh` rewrites its own config) |
| `system/` | Root-owned system files (`/etc/pam.d/sudo_local`) |
| `vscode/` | VS Code settings, keybindings and the extension list |
| `zen/` | Zen Browser's keyboard shortcuts, which the `zen-shortcuts` task copies into the Zen profile |
| `mise-tasks/` | Setup scripts: `atuin`, `claude-direnv`, `fisher`, `linux-casks`, `linux-system`, `vscode-extensions`, `gpg-key`, `ssh-key`, `zen-shortcuts` |
| `lib/` | Shell helpers the tasks share (Bitwarden login) |

## Useful commands

Run these from this directory (or anywhere with `mise -C ~/dev/dotfiles …`).

```bash
mise dot status                   # what is linked, missing or different
mise dot diff                     # what `apply` would change
mise dot apply                    # link/copy everything into place
mise dot unapply                  # remove what apply deployed

mise bootstrap status             # packages, system files, dotfiles
mise bootstrap packages apply     # install anything missing
mise bootstrap packages upgrade   # upgrade what is installed

mise bootstrap macos launchd-agents status   # is the key-remapping agent loaded
mise bootstrap macos launchd-agents apply    # rewrite and reload it
hidutil property --get UserKeyMapping        # the remapping in effect right now

mise tasks                        # list the setup tasks
```

## Making changes

- **Edit a dotfile**: edit it in place. It is a symlink, so the change is
  already in this repo; commit it.
- **Add a file to an app that is already linked** (anything under
  `home/.config/<app>/`): drop it in and run `mise dot apply`.
- **Add a new file or app**: put it under `home/` and add an entry to
  `[dotfiles]` in `mise.toml`. Link single files or one app's directory; never
  target `~` or `~/Library` with `symlink-each`, mise would scan all of it.
- **Add a package**: add `"brew:<formula>" = "latest"` or
  `"brew-cask:<cask>" = "latest"` to `[bootstrap.packages]`, then
  `mise bootstrap packages apply`. Deleting a line never uninstalls anything.
  A formula with no `os` installs on macOS and Linux; add `{ os = "macos" }`
  to keep it off Linux. Casks other than fonts are always macOS-only.
- **Add a Linux app**: add `"flatpak:<app id>" = "latest"` to
  `[bootstrap.packages]` in `mise.linux.toml`; `flatpak search <name>` prints
  the id.
- **Add a file that differs per OS**: put one copy in `macos/` and one in
  `linux/`, and add an entry for each with a single `variants` item, like
  `gitconfig.platform` in `mise.toml`.
- **Add an App Store app**: add `"mas:<numeric id>" = "latest"`; `mas search
  <name>` prints the id.
- **Add a VS Code extension**: add its id to `vscode/extensions.txt`, then
  `mise run vscode-extensions`.
- **Change a Zen shortcut**: change it in Zen's settings, then run
  `mise run zen-shortcuts save` and commit `zen/customKeys.json`. On the other
  machines: pull, quit Zen, and run `mise run zen-shortcuts`. Zen has to be
  closed because it reads the file only at startup. In that file `accel` is
  Cmd on macOS and Ctrl on Linux.
- **Remap a key on Linux**: change `Options` in `linux/kxkbrc` (names are in
  `/usr/share/X11/xkb/rules/evdev.lst`), then `mise dot apply` and log in
  again.
- **Remap a key on macOS**: add a source/destination pair to the `UserKeyMapping` array
  of the `key-remapping` agent in `mise.toml`, then
  `mise bootstrap macos launchd-agents apply`. macOS has no config file for
  this: the agent runs `hidutil` at every login, because the mapping does not
  survive a restart. Clear it for the current session with
  `hidutil property --set '{"UserKeyMapping":[]}'`.

## No sync

This repo is public, so mise's dotfile sync is deliberately not set up: there
is no `mise dot origin`, nothing is tracked, and no history service runs. mise
only reads this checkout; pulling and pushing it is plain `git`.

## License

[CC0 1.0 Universal](LICENSE) - Public Domain
