# direnv - loads and unloads a directory's .envrc as you cd
# Claude Code's shells get the same environments through hooks instead (see
# mise-tasks/claude-direnv), because they are not fish and show no prompt.

if status is-interactive && command -q direnv
    direnv hook fish | source
end
