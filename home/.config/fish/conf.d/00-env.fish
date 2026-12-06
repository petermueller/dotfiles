# Environment variables

# Erlang/Elixir configuration
set -gx ERL_AFLAGS "-kernel shell_history enabled"
set -gx ELIXIR_EDITOR "code"
set -gx PLUG_EDITOR "vscode://file/__FILE__:__LINE__"

# Paths that differ per OS. SSH keys are served by Bitwarden Desktop's SSH
# agent: the App Store build on macOS, the Flatpak on Linux.
switch (uname)
    case Darwin
        set -gx NODE_EXTRA_CA_CERTS "$HOME/Library/Application Support/mkcert/rootCA.pem"
        set -gx SSH_AUTH_SOCK "$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock"
    case Linux
        set -gx NODE_EXTRA_CA_CERTS "$HOME/.local/share/mkcert/rootCA.pem"
        set -gx SSH_AUTH_SOCK "$HOME/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock"
end

# PATH modifications
# Fish automatically deduplicates PATH entries
fish_add_path -g /usr/local/sbin
fish_add_path -g $HOME/.local/bin
fish_add_path -g $HOME/.docker/bin

# Homebrew prefix. mise installs the formulae/casks itself (see mise.toml), so
# the `brew` binary is optional: use its shellenv when present, otherwise just
# put the prefix on PATH.
if test -x /opt/homebrew/bin/brew
    eval "$(/opt/homebrew/bin/brew shellenv)"
else if test -d /opt/homebrew
    fish_add_path -g /opt/homebrew/bin /opt/homebrew/sbin
else if test -d /home/linuxbrew/.linuxbrew
    # Linux: appended, so the distribution's own binaries win over Homebrew's.
    # Non-interactive shells need this too (Bazzite only sets it up for
    # interactive ones).
    fish_add_path -g --append /home/linuxbrew/.linuxbrew/bin /home/linuxbrew/.linuxbrew/sbin
end
