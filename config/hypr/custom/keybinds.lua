hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

----------------------------------------------------------------
-- Atalhos antigos (workspaces por monitor + launchers)
-- Primeiro removo os atalhos do ii que colidem, depois recrio os meus.
----------------------------------------------------------------
local mainMod = "SUPER"

-- Digit d -> evdev keycode (1..9 => 10..18, 0 => 19); funciona em qualquer layout
local function digitCode(d)
    return "code:" .. (d == 0 and 19 or (9 + d))
end

-- Remove binds do ii que eu vou redefinir
for d = 0, 9 do
    hl.unbind(mainMod .. " + " .. d)
    hl.unbind(mainMod .. " + ALT + " .. d)
    hl.unbind(mainMod .. " + " .. digitCode(d))
    hl.unbind(mainMod .. " + ALT + " .. digitCode(d))
end
for _, k in ipairs({
    "SUPER + Return", "SUPER + T", "SUPER + C", "SUPER + W",
    "CTRL + SUPER + Left", "CTRL + SUPER + Right",
    "SUPER + mouse_down", "SUPER + mouse_up",
}) do
    hl.unbind(k)
end

-- Launchers
hl.bind(mainMod .. " + Return",         hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd("kitty --class kitty-float")) -- terminal flutuante
hl.bind(mainMod .. " + T",              hl.dsp.exec_cmd("gnome-text-editor --new-window"))
hl.bind(mainMod .. " + C",              hl.dsp.exec_cmd("gnome-calculator"))
hl.bind("XF86Calculator",               hl.dsp.exec_cmd("gnome-calculator"))
hl.bind(mainMod .. " + W",              hl.dsp.exec_cmd(browser)) -- primeiro navegador instalado (hyprland/variables.lua)
hl.bind("CONTROL + SHIFT + Escape",     hl.dsp.exec_cmd("kitty -e btop"))

-- SUPER + 1/2/3: foco no monitor
for m, monitor in ipairs(MONITORS) do
    hl.bind(mainMod .. " + " .. digitCode(m), hl.dsp.focus({ monitor = monitor }))
end

-- SUPER + SHIFT + 1/2/3: manda a janela para o monitor
for m, monitor in ipairs(MONITORS) do
    hl.bind(mainMod .. " + SHIFT + " .. digitCode(m), hl.dsp.window.move({ monitor = monitor }))
end

-- SUPER + ALT + 1..0: workspace absoluto 1..10 (os do monitor principal)
for i = 1, 10 do
    hl.bind(mainMod .. " + ALT + " .. digitCode(i % 10), hl.dsp.focus({ workspace = i }))
end

-- SUPER + CTRL + 1..0: n-ésimo workspace DA TELA ONDE VOCÊ ESTÁ (cria se não existir)
for i = 1, 10 do
    hl.bind(mainMod .. " + CONTROL + " .. digitCode(i % 10), function()
        hl.dispatch(hl.dsp.focus({ workspace = ws_in_active_monitor(i) }))
    end)
end

-- Mover janela para o n-ésimo workspace da tela (SHIFT+CTRL = seguir, SHIFT+ALT = sem seguir)
for i = 1, 10 do
    hl.bind(mainMod .. " + SHIFT + CONTROL + " .. digitCode(i % 10), function()
        hl.dispatch(hl.dsp.window.move({ workspace = ws_in_active_monitor(i) }))
    end)
    hl.bind(mainMod .. " + SHIFT + ALT + " .. digitCode(i % 10), function()
        hl.dispatch(hl.dsp.window.move({ workspace = ws_in_active_monitor(i), follow = false }))
    end)
end

-- Workspace anterior/próximo dentro da tela
hl.bind(mainMod .. " + CONTROL + Right", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + CONTROL + Left",  hl.dsp.focus({ workspace = "m-1" }))

-- SUPER + CTRL + ↓: cria um workspace novo NESTA tela (até WS_BLOCK por tela)
-- SUPER + SHIFT + CTRL + ↓: cria e leva a janela ativa para ele
hl.bind(mainMod .. " + CONTROL + Down", function()
    local n = next_free_ws_in_active_monitor()
    if n then hl.dispatch(hl.dsp.focus({ workspace = n })) end
end)
hl.bind(mainMod .. " + SHIFT + CONTROL + Down", function()
    local n = next_free_ws_in_active_monitor()
    if n then hl.dispatch(hl.dsp.window.move({ workspace = n })) end
end)

-- Scroll do mouse percorre os workspaces da tela
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "m+1" }))

-- SUPER + SHIFT + scroll: manda janela para outro monitor
hl.bind(mainMod .. " + SHIFT + mouse_up",   hl.dsp.window.move({ monitor = "-1" }))
hl.bind(mainMod .. " + SHIFT + mouse_down", hl.dsp.window.move({ monitor = "+1" }))

-- Settings do end4-pC (abre/fecha; Esc também fecha)
hl.bind("SUPER + Escape", hl.dsp.global("quickshell:settingsToggle"), { description = "Toggle settings" })

----------------------------------------------------------------
-- Super+Tab é do hyprshell (alternador de janelas, ele registra o atalho sozinho).
-- A grade de workspaces do shell vai para Super+Ctrl+Tab
-- (Super+Shift+Tab não serve: dentro do alternador, Shift+Tab volta uma janela).
----------------------------------------------------------------
hl.unbind("SUPER + Tab")
hl.bind("SUPER + CONTROL + Tab", hl.dsp.global("quickshell:overviewWorkspacesToggle"), { description = "Shell: Toggle overview" })
