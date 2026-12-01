#!/usr/bin/env python3
# Gera ~/.config/tmux/theme.conf (status bar em pílulas) + scripts/colors.sh com a paleta
# atual do Noctalia, lida do tema do kitty. Chamado pela unit fastfetch-logo quando o
# wallpaper muda. Glifos Nerd Font ficam como escapes \u pra não se perderem em edições.
import os
import subprocess

HOME = os.path.expanduser("~")
THEME = f"{HOME}/.config/kitty/themes/noctalia.conf"
OUT = f"{HOME}/.config/tmux/theme.conf"
COLORS_SH = f"{HOME}/.config/tmux/scripts/colors.sh"

kv = {}
for line in open(THEME):
    parts = line.split()
    if len(parts) == 2 and parts[1].startswith("#"):
        kv[parts[0]] = parts[1]

primary = kv["color5"]                    # primária
secondary = kv["color6"]                  # secundária (copy mode, git sujo)
tertiary = kv["color4"]                   # terciária
on_primary = kv["active_tab_foreground"]  # texto em cima das cores fortes
surface = kv["selection_background"]      # pílulas inativas
fg = kv["foreground"]
muted = kv["color8"]
error = kv["color1"]

L, R = "", ""  # cantos arredondados

# --- ícones ---
I_SESSION = ""        #
I_PREFIX = "\U000f0633"     # 󰘳
I_COPY = "\U000f018f"       # 󰆏
I_ZOOM = "\U000f0293"       # 󰊓
I_BELL = ""           #
I_CAL = "\U000f00ed"        # 󰃭
I_CLOCK = "\U000f0954"      # 󰥔
I_SYNC = "\U000f04e6"       # 󰓦

# Ícone por programa do painel ativo da janela (regex sobre #{pane_current_command}).
# Ordem importa: primeiro match vence. Sem vírgulas nos regex/ícones.
WINDOW_ICONS = [
    (r"^(n?vim?|vi|view)$", ""),             #  neovim
    (r"^(lazygit|git|tig|gitui)$", "\U000f02a2"),  # 󰊢
    (r"^(fish|bash|zsh|sh)$", ""),           #
    (r"^(node|npm|npx|pnpm|bun|deno|yarn|fnm)$", ""),  #
    (r"^(python3?|ipython|uv|pip)$", ""),    #
    (r"^(cargo|rustc|bacon)$", ""),          #
    (r"^go$", ""),                           #
    (r"^(docker|lazydocker|podman)$", ""),   #
    (r"^(btop|htop|top)$", "\U000f04c5"),          # 󰓅
    (r"^yazi$", "\U000f024b"),                     # 󰉋
    (r"^(ssh|mosh)$", "\U000f08c0"),               # 󰣀
    (r"^(claude|[0-9]+\.[0-9]+\.[0-9]+)$", "\U000f06a9"),  # 󰚩 (Claude Code aparece como a versão)
    (r"^(man|less|bat)$", ""),               #
    (r"^(psql|mysql|sqlite3|redis-cli)$", ""),  #
]
DEFAULT_ICON = ""  #


def icon_format():
    out = DEFAULT_ICON
    for rx, icon in reversed(WINDOW_ICONS):
        out = f"#{{?#{{m/r:{rx},#{{pane_current_command}}}},{icon},{out}}}"
    return out


def to256(hexc):
    """Cor xterm-256 mais próxima (tmux-fingers não aceita hex)."""
    r, g, b = (int(hexc[i:i + 2], 16) for i in (1, 3, 5))
    steps = [0, 95, 135, 175, 215, 255]
    cands = [(16 + 36 * i + 6 * j + k, (steps[i], steps[j], steps[k]))
             for i in range(6) for j in range(6) for k in range(6)]
    cands += [(232 + n, (8 + 10 * n,) * 3) for n in range(24)]
    return "colour%d" % min(cands, key=lambda c: sum((a - x) ** 2 for a, x in zip(c[1], (r, g, b))))[0]


def pill(bg, fgc, text):
    return f"#[fg={bg},bg=default]{L}#[fg={fgc},bg={bg}]{text}#[fg={bg},bg=default]{R}"


ICON = icon_format()
FLAGS = f"#{{?window_zoomed_flag, {I_ZOOM},}}#{{?window_bell_flag, {I_BELL},}}"

# Pílula da sessão muda de cor/ícone: prefix (vermelho) · copy mode (secundária) · normal
mode_bg = f"#{{?client_prefix,{error},#{{?pane_in_mode,{secondary},{primary}}}}}"
mode_icon = f"#{{?client_prefix,{I_PREFIX},#{{?pane_in_mode,{I_COPY},{I_SESSION}}}}}"
session = pill(mode_bg, on_primary, f" {mode_icon} #S ")

git = "#(~/.config/tmux/scripts/git-status.sh '#{pane_current_path}')"
sync = "#{?pane_synchronized," + pill(error, on_primary, f" {I_SYNC} sync ").replace(",", "#,") + " ,}"
clock = pill(tertiary, on_primary, f" {I_CAL} %a %d  {I_CLOCK} %H:%M ")

conf = f"""# Gerado por make-theme.py — não editar à mão
set -g status-style "bg=default,fg={fg}"
set -g status-justify left
set -g status-left-length 60
set -g status-right-length 120
set -g status-left "{session}  "
set -g status-right "{sync}{git}{clock}"

set -g window-status-separator " "
set -g window-status-format "{pill(surface, muted, f' #I {ICON} #W{FLAGS} ')}"
set -g window-status-current-format "{pill(primary, on_primary, f' #I {ICON} #W{FLAGS} ')}"
set -g window-status-bell-style "fg={error}"

set -g pane-border-style "fg={surface}"
set -g pane-active-border-style "fg={primary}"
set -g pane-border-lines single
set -g pane-border-indicators arrows

set -g message-style "bg={surface},fg={fg}"
set -g message-command-style "bg={surface},fg={fg}"
set -g mode-style "bg={primary},fg={on_primary}"
set -g copy-mode-match-style "bg={tertiary},fg={on_primary}"
set -g copy-mode-current-match-style "bg={error},fg={on_primary}"
set -g popup-style "bg=default"
set -g popup-border-style "fg={primary}"
set -g popup-border-lines rounded
set -g display-panes-active-colour "{primary}"
set -g display-panes-colour "{muted}"
set -g clock-mode-colour "{primary}"

# fingers (hints)
set -g @fingers-highlight-style "fg={to256(primary)},bold"
set -g @fingers-hint-style "fg={to256(error)},bold"
set -g @fingers-selected-hint-style "fg={to256(secondary)},bold"
set -g @fingers-backdrop-style "fg={to256(muted)}"
"""

with open(OUT, "w") as f:
    f.write(conf)

with open(COLORS_SH, "w") as f:
    f.write("# Gerado por make-theme.py — paleta do Noctalia pros scripts do tmux\n")
    for name, val in [("PRIMARY", primary), ("SECONDARY", secondary), ("TERTIARY", tertiary),
                      ("ON_PRIMARY", on_primary), ("SURFACE", surface), ("FG", fg),
                      ("MUTED", muted), ("ERROR", error)]:
        f.write(f'{name}="{val}"\n')

# Recarrega servidores tmux abertos (se houver)
subprocess.run(["tmux", "source-file", f"{HOME}/.config/tmux/tmux.conf"],
               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
print(f"theme.conf gerado com primária {primary}")
