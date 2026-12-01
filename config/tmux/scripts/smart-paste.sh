#!/usr/bin/env bash
# Ctrl+V no tmux: cola o clipboard do Wayland no painel.
# Repassa o Ctrl+V cru quando:
#   - o painel está no (n)vim  → lá Ctrl+V é visual block
#   - o clipboard tem imagem   → deixa o programa (ex. Claude Code) tratar
pane="$1"
cmd="$2"

if [[ "$cmd" =~ ^(n?vim?|vi|view|nvim)$ ]] || wl-paste -l 2>/dev/null | grep -q '^image/'; then
  tmux send-keys -t "$pane" C-v
  exit 0
fi

# -p = bracketed paste (o shell não executa linhas coladas sozinho)
wl-paste -n 2>/dev/null | tmux load-buffer -b smartpaste - &&
  tmux paste-buffer -p -d -b smartpaste -t "$pane"
