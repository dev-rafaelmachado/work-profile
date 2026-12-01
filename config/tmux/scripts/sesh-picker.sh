#!/usr/bin/env bash
# Seletor de sessões: sessões abertas + sesh.toml + diretórios do zoxide, em popup fzf.
export PATH="$HOME/.local/bin:$PATH"
# shellcheck source=/dev/null
source "$HOME/.config/tmux/scripts/colors.sh" 2>/dev/null

I_ALL=$'\U000f0349' I_TMUX=$'\uf2d0' I_CFG=$'\uf013' I_ZOX=$'\uf07b' I_FIND=$'\uf002' I_SESH=$'\uf489'

choice="$(
  sesh list --icons | fzf-tmux -p 75%,70% \
    --no-sort --ansi --layout reverse \
    --border rounded --border-label " $I_SESH sesh " \
    --prompt "$I_ALL  " --pointer '▌' \
    --header '^a tudo  ^t tmux  ^g config  ^x zoxide  ^f buscar  ^d matar' \
    --color "bg+:${SURFACE:-#474747},fg+:${FG:-#e2e2e2},hl:${PRIMARY:-#72d2ff},hl+:${PRIMARY:-#72d2ff},pointer:${PRIMARY:-#72d2ff},prompt:${PRIMARY:-#72d2ff},border:${PRIMARY:-#72d2ff},label:${PRIMARY:-#72d2ff},header:${MUTED:-#919191},info:${TERTIARY:-#c8c2ea},spinner:${TERTIARY:-#c8c2ea},gutter:-1" \
    --bind 'tab:down,btab:up' \
    --bind "ctrl-a:change-prompt($I_ALL  )+reload(sesh list --icons)" \
    --bind "ctrl-t:change-prompt($I_TMUX  )+reload(sesh list -t --icons)" \
    --bind "ctrl-g:change-prompt($I_CFG  )+reload(sesh list -c --icons)" \
    --bind "ctrl-x:change-prompt($I_ZOX  )+reload(sesh list -z --icons)" \
    --bind "ctrl-f:change-prompt($I_FIND  )+reload(fd -H -d 3 -t d -E .Trash -E node_modules -E .cache . ~)" \
    --bind "ctrl-d:execute(tmux kill-session -t {2..})+change-prompt($I_ALL  )+reload(sesh list --icons)" \
    --preview-window 'right:55%:border-left' \
    --preview 'sesh preview {}'
)"

[ -n "$choice" ] && sesh connect "$choice"
