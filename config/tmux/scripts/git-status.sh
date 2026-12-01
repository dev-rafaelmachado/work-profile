#!/usr/bin/env bash
# Pílula de git pra status bar: <branch-icon> main ↑1 ↓2 +3 ~1 ?2
# Uso: git-status.sh <caminho do painel>
cd "$1" 2>/dev/null || exit 0
git rev-parse --is-inside-work-tree &>/dev/null || exit 0
# shellcheck source=/dev/null
source "$HOME/.config/tmux/scripts/colors.sh" 2>/dev/null

st="$(git status --porcelain=v2 --branch 2>/dev/null)"
branch="$(awk '/^# branch.head/ {print $3}' <<<"$st")"
[ "$branch" = "(detached)" ] && branch="$(git rev-parse --short HEAD)"
read -r ahead behind < <(awk '/^# branch.ab/ {gsub(/[+-]/,""); print $3, $4}' <<<"$st")

staged=0 modified=0 untracked=0 conflict=0
while IFS= read -r line; do
  case "$line" in
    "? "*) ((untracked++)) ;;
    "u "*) ((conflict++)) ;;
    [12]" "*)
      xy="${line:2:2}"
      [ "${xy:0:1}" != "." ] && ((staged++))
      [ "${xy:1:1}" != "." ] && ((modified++))
      ;;
  esac
done <<<"$st"

info=""
[ "${ahead:-0}" -gt 0 ] && info+=" ↑$ahead"
[ "${behind:-0}" -gt 0 ] && info+=" ↓$behind"
[ "$conflict" -gt 0 ] && info+=" !$conflict"
[ "$staged" -gt 0 ] && info+=" +$staged"
[ "$modified" -gt 0 ] && info+=" ~$modified"
[ "$untracked" -gt 0 ] && info+=" ?$untracked"

if [ -n "$info" ]; then bg="${SECONDARY:-#b5cad6}"; else bg="${SURFACE:-#474747}"; fi
fg="${ON_PRIMARY:-#003548}"
[ -z "$info" ] && fg="${FG:-#e2e2e2}"

L=$'\ue0b6' R=$'\ue0b4' BR=$'\ue0a0'
printf '#[fg=%s,bg=default]%s#[fg=%s,bg=%s] %s %s%s #[fg=%s,bg=default]%s ' \
  "$bg" "$L" "$fg" "$bg" "$BR" "$branch" "$info" "$bg" "$R"
