-- EXEMPLO (não é carregado). Configuração de monitores do Rafael, para referência.
--
-- Para usar algo assim:
--   1. copie para ~/.config/hypr/monitors.lua (esse nome o hyprland.lua carrega);
--   2. troque os "desc:" pelos seus monitores: rode `hyprctl monitors` e use
--      "desc:<description>" (identifica pelo modelo + serial, não pela porta);
--   3. ajuste mode, position e scale. Regra da posição: a largura que uma tela
--      ocupa é largura_em_pixels ÷ scale (ex.: 1920 ÷ 1.333333 = 1440), e a tela
--      à direita começa exatamente nesse x.
-- Sem monitors.lua, o Hyprland usa a resolução preferida e posição automática.
--
-- Presets por lugar (casa/escritório): no ~/.config/hypr/custom/general.lua, troque
-- a detecção automática de MONITORS por algo como o bloco comentado no final.

-- Notebook (os dois lugares)
hl.monitor({
    output = "eDP-1",
    mode = "1920x1080@60.0",
    position = "0x80",
    scale = 1.333333,
    vrr = 0
})

-- Casa: AOC 27G2E1 central, horizontal
hl.monitor({
    output = "desc:AOC 27G2E1 SERIAL_DO_MONITOR_1",
    mode = "1920x1080@100.0",
    position = "1440x80",
    scale = 1.0,
    vrr = 0
})

-- Casa: AOC 27G2E1 à direita, vertical
hl.monitor({
    output = "desc:AOC 27G2E1 SERIAL_DO_MONITOR_2",
    mode = "1920x1080@100.0",
    position = "3360x-520",
    scale = 1.0,
    vrr = 0,
    transform = 3
})

-- Escritório: LG 21" à direita do notebook, horizontal
hl.monitor({
    output = "desc:LG Electronics LG FULL HD SERIAL_DO_MONITOR_3",
    mode = "1920x1080@74.97",
    position = "1440x80",
    scale = 1.0,
    vrr = 0
})

--[[ Preset por lugar, no custom/general.lua, no lugar de connected_outputs():
local AOC_CENTRAL   = "desc:AOC 27G2E1 SERIAL_DO_MONITOR_1"
local AOC_VERTICAL  = "desc:AOC 27G2E1 SERIAL_DO_MONITOR_2"
local LG_ESCRITORIO = "desc:LG Electronics LG FULL HD SERIAL_DO_MONITOR_3"
local NOTEBOOK      = "eDP-1"

local h = io.popen([[for f in /sys/class/drm/card*-*; do [ "$(cat "$f/status" 2>/dev/null)" = connected ] && strings "$f/edid" 2>/dev/null; done]])
local edid = h and h:read("*a") or ""; if h then h:close() end
if edid:find("27G2E1", 1, true) then
    MONITOR_PRESET = "casa";       MONITORS = { AOC_CENTRAL, AOC_VERTICAL, NOTEBOOK }
elseif edid:find("LG FULL HD", 1, true) then
    MONITOR_PRESET = "escritorio"; MONITORS = { LG_ESCRITORIO, NOTEBOOK }
else
    MONITOR_PRESET = "notebook";   MONITORS = { NOTEBOOK }
end
]]
