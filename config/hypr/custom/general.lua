-- Personal overrides (loaded after hyprland/general.lua)

hl.config({
    input = {
        kb_layout = "br",
        kb_variant = "abnt2",
        accel_profile = "flat",
    },
})

-- Monitores: detectados automaticamente ao carregar a config.
-- Ordem: monitores externos primeiro, tela do notebook (eDP/LVDS) por último.
-- Cada um recebe um bloco de workspaces (veja WS_BLOCK abaixo).
-- Quer presets fixos por lugar (casa/escritório, por modelo+serial)? Veja o
-- exemplo em ~/.config/hypr/monitors.example.lua.
local function connected_outputs()
    local h = io.popen([[for f in /sys/class/drm/card*-*; do [ "$(cat "$f/status" 2>/dev/null)" = connected ] && basename "$f"; done]])
    if not h then return {} end
    local external, internal = {}, {}
    for line in h:lines() do
        local name = line:gsub("^card%d+%-", "")
        if name:match("^eDP") or name:match("^LVDS") or name:match("^DSI") then
            table.insert(internal, name)
        else
            table.insert(external, name)
        end
    end
    h:close()
    for _, n in ipairs(internal) do table.insert(external, n) end
    return external
end

MONITOR_PRESET = "auto"
MONITORS = connected_outputs()
if #MONITORS == 0 then MONITORS = { "eDP-1" } end
MONITOR1, MONITOR2, MONITOR3 = MONITORS[1], MONITORS[2], MONITORS[3]
PRIMARY_MONITOR = MONITORS[1]

-- Workspaces por monitor: cada tela tem um bloco de WS_BLOCK números
-- (1ª tela 1-10, 2ª 11-20, 3ª 21-30). Os NUM_WPM primeiros existem sempre;
-- os demais são criados sob demanda (SUPER+CTRL+↓ ou SUPER+CTRL+número).
NUM_WPM = 5
WS_BLOCK = 10
workspaceGroupSize = WS_BLOCK -- o workspace_in_group() do ii e a barra seguem o bloco

-- Índice (1-based) do monitor ativo dentro de MONITORS
function active_monitor_index()
    local mon = hl.get_active_monitor()
    if not mon then return 1 end
    for m, entry in ipairs(MONITORS) do
        if entry:sub(1, 5) == "desc:" then
            if mon.description == entry:sub(6) then return m end
        elseif mon.name == entry then
            return m
        end
    end
    return 1
end

-- Número absoluto do n-ésimo workspace (1..WS_BLOCK) do monitor ativo
function ws_in_active_monitor(n)
    return (active_monitor_index() - 1) * WS_BLOCK + n
end

-- Primeiro número livre no bloco do monitor ativo (nil se o bloco está cheio)
function next_free_ws_in_active_monitor()
    local used = {}
    for _, w in ipairs(hl.get_workspaces()) do used[w.id] = true end
    local base = (active_monitor_index() - 1) * WS_BLOCK
    for n = 1, WS_BLOCK do
        if not used[base + n] then return base + n end
    end
    return nil
end
