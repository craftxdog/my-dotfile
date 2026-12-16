#!/usr/bin/env bash
# Kill a tmux session from the picker, after confirmation. Only exact names of
# live sessions match, so directories and configs are never affected.
name="${1#* }"
tmux has-session -t "=$name" 2>/dev/null || exit 0
read -r -p "Kill session '$name'? [y/N] " answer </dev/tty
[ "$answer" = y ] && tmux kill-session -t "=$name"
exit 0
