

-- Cada tela tem um bloco de WS_BLOCK workspaces; os NUM_WPM primeiros são fixos
hl.workspace_rule({ workspace = "name:gaming", monitor = PRIMARY_MONITOR })

for m, monitor in ipairs(MONITORS) do
    for j = 1, WS_BLOCK do
        local n = (m - 1) * WS_BLOCK + j
        hl.workspace_rule({
            workspace  = tostring(n),
            monitor    = monitor,
            default    = (j == 1),        -- o 1º de cada tela aparece ao iniciar
            persistent = (j <= NUM_WPM),  -- os NUM_WPM primeiros existem sempre; o resto, sob demanda
        })
    end
end

-- hyprshell: blur atrás do alternador (o styles.css usa fundo com 60% de opacidade)
hl.layer_rule({ match = { namespace = "hyprshell_.*" }, blur = true })
hl.layer_rule({ match = { namespace = "hyprshell_.*" }, ignore_alpha = 0 })
