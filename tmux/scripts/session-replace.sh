#!/usr/bin/env bash
# Create a new session, move this client to it, then close the old session.
# Usage: session-replace.sh <client>
client="$1"
old="$(tmux list-clients -f "#{==:#{client_name},$client}" -F '#{session_id}')"
[ -n "$old" ] || exit 1
old_name="$(tmux display-message -p -t "$old:" '#S')" || exit 1
echo "Esto cerrará '$old_name' y lo que corre en ella:"
tmux list-panes -s -t "$old" -F '  #{window_index}.#{pane_index}  #{pane_current_command}'
read -r -p 'Nombre de la nueva sesión (vacío = cancelar): ' name || exit 0
[ -n "$name" ] || exit 0
# Any failure leaves the old session untouched.
new="$(tmux new-session -d -P -F '#{session_id}' -s "$name" -c "$HOME")" || { read -r -p 'No se creó. Enter para salir.'; exit 1; }
tmux switch-client -c "$client" -t "$new" || { tmux kill-session -t "$new"; read -r -p 'No se pudo cambiar. Enter para salir.'; exit 1; }
tmux kill-session -t "$old"
