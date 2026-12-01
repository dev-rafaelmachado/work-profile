#!/bin/sh
# Gera ~/.config/fastfetch/logo.png a partir de um template SVG em logos/,
# pintado com a paleta atual do Noctalia (lida do tema do kitty).
# Uso: make-logo.sh [template]   (padrão: r-retro). Rode de novo depois de trocar o wallpaper.
DIR="$HOME/.config/fastfetch"
TPL="$DIR/logos/${1:-r-retro}.svg.tpl"
THEME="$HOME/.config/kitty/themes/noctalia.conf"
C1=$(awk '/^color5 /{print $2}' "$THEME")               # primária
C2=$(awk '/^color4 /{print $2}' "$THEME")               # terciária
C3=$(awk '/^color1 /{print $2}' "$THEME")               # tom quente
DARK=$(awk '/^active_tab_foreground/{print $2}' "$THEME")
sed -e "s/@C1@/$C1/g;s/@C2@/$C2/g;s/@C3@/$C3/g;s/@DARK@/$DARK/g" "$TPL" \
  | rsvg-convert -w 512 -o "$DIR/logo.png"
echo "logo.png gerado de $(basename "$TPL") com $C1 $C2 $C3"
