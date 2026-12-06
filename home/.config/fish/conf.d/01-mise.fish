# Mise (formerly rtx) integration for fish
# Replaces asdf functionality

if command -v mise &>/dev/null
    mise activate fish | source
end

# Non-interactive shells get no prompt hook from `mise activate`,
# so fall back to shims for correct tool versions.
if not status is-interactive
    fish_add_path --global --prepend --move ~/.local/share/mise/shims
end
