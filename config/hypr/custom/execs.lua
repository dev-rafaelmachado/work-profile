

-- Vigia: religa o shell (qs) se ele crashar
hl.on("hyprland.start", function ()
    hl.exec_cmd("$HOME/.config/hypr/custom/scripts/qs-watchdog.sh")
end)

-- Solaar (mouses Logitech, ex.: gestos do MX Master), só se estiver instalado.
-- Janela escondida; espera o shell subir para o ícone da bandeja aparecer.
hl.on("hyprland.start", function ()
    hl.exec_cmd("bash -c 'command -v solaar >/dev/null && { sleep 5; solaar --window=hide; }'")
end)

-- hyprshell: alternador de janelas (Super+Tab), config em ~/.config/hyprshell/config.ron.
-- Sobe só no Hyprland (o hyprshell.service do pacote também subiria no GNOME).
hl.on("hyprland.start", function ()
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hyprshell run")
end)

-- Monitor conectado/desconectado: recarrega a config depois de 2 s.
--  * redetecta os monitores (MONITORS, workspaces e atalhos por tela);
--  * limpa os binds que o hyprshell duplica a cada hotplug (issue H3rmt/hyprshell#526);
--    depois do reload ele registra o Super+Tab de novo, uma vez só.
-- flock evita vários reloads seguidos quando vários monitores mudam juntos.
local function reload_after_hotplug()
    hl.exec_cmd("flock -n ${XDG_RUNTIME_DIR:-/tmp}/hypr-hotplug-reload.lock sh -c 'sleep 2; hyprctl reload'")
end
hl.on("monitor.added", reload_after_hotplug)
hl.on("monitor.removed", reload_after_hotplug)

-- 1º login: se ainda não existe paleta de cores, gera a partir do wallpaper padrão
-- (matugen, ícones, GTK/Qt, hyprshell). Depois disso, quem gera é a troca de wallpaper.
hl.on("hyprland.start", function ()
    hl.exec_cmd([[bash -c '[ -f "$HOME/.local/state/quickshell/user/generated/colors.json" ] || { sleep 5; "$HOME/.config/quickshell/end4-pC/scripts/colors/switchwall.sh" --image "$HOME/.config/quickshell/end4-pC/assets/images/default_wallpaper.png"; }']])
end)
