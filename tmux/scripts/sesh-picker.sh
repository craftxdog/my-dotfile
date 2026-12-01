#!/usr/bin/env bash
# Session picker, shown in a tmux popup (prefix o, and when Ghostty opens).
# Esc keeps the current session.
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

# Right after the server starts, give continuum time to restore sessions.
started="$(tmux display-message -p '#{start_time}')"
if (( $(date +%s) - ${started:-0} < 5 )); then sleep 3; fi

list='sesh list --icons --hide-duplicates --no-cache'
selected="$(
  $list | fzf --ansi --no-sort --layout=default --prompt '⚡  ' \
    --header $'^a all  ^t tmux  ^g config\n^x zoxide  ^d kill' \
    --gutter ' ' --keep-right \
    --bind "ctrl-a:reload($list)" \
    --bind "ctrl-t:reload($list --tmux)" \
    --bind "ctrl-g:reload($list --config)" \
    --bind "ctrl-x:reload($list --zoxide)" \
    --bind "ctrl-d:execute($HOME/.config/tmux/scripts/sesh-kill.sh {})+reload($list)" \
    --preview 'sesh preview {}' --preview-window 'right:45%,border-rounded' \
    --color 'bg:-1,fg:#cdd6f4,hl:#f38ba8,fg+:#cdd6f4,bg+:#313244,hl+:#f38ba8,pointer:#f38ba8,prompt:#f9e2af,header:#94e2d5,info:#f9e2af,border:#6c7086'
)"
[ -n "$selected" ] || exit 0
exec sesh connect --switch "$selected"
