-- Navegador padrão para programas de terminal (gh, vercel, etc.): o primeiro instalado.
local function first_available(cmds)
    for _, c in ipairs(cmds) do
        local h = io.popen("command -v " .. c .. " 2>/dev/null")
        if h then
            local path = h:read("*l"); h:close()
            if path and path ~= "" then return c end
        end
    end
    return nil
end
local default_browser = first_available({ "zen-browser", "firefox", "google-chrome-stable", "chromium", "brave-browser" })
if default_browser then hl.env("BROWSER", default_browser) end

-- GPU híbrida (Intel/AMD + NVIDIA): se houver monitor externo ligado na NVIDIA,
-- ela vira a GPU principal (renderiza e mostra direto nos externos; só a tela do
-- notebook recebe cópia). Sem monitor externo, fica no padrão (iGPU) e economiza bateria.
-- As GPUs são achadas pelo driver; a numeração cardN pode mudar entre boots.
-- Em máquinas sem NVIDIA este bloco não faz nada.
local function drm_cards_by_driver()
    local h = io.popen([[for c in /sys/class/drm/card[0-9]*; do case "$c" in *-*) continue;; esac; d=$(basename "$(readlink -f "$c/device/driver")" 2>/dev/null); echo "/dev/dri/$(basename "$c") $d"; done]])
    if not h then return {} end
    local cards = {}
    for line in h:lines() do
        local dev, drv = line:match("^(%S+)%s+(%S+)$")
        if dev and drv then table.insert(cards, { dev = dev, driver = drv }) end
    end
    h:close()
    return cards
end

local function has_connected_output(dev)
    local name = dev:match("([^/]+)$")
    local h = io.popen("cat /sys/class/drm/" .. name .. "-*/status 2>/dev/null")
    if not h then return false end
    local out = h:read("*a") or ""; h:close()
    return out:find("^connected") ~= nil or out:find("\nconnected") ~= nil
end

local dgpu, igpu
for _, c in ipairs(drm_cards_by_driver()) do
    if c.driver == "nvidia" then dgpu = c.dev
    elseif c.driver == "i915" or c.driver == "xe" or c.driver == "amdgpu" then igpu = igpu or c.dev end
end
if dgpu and igpu and has_connected_output(dgpu) then
    hl.env("AQ_DRM_DEVICES", dgpu .. ":" .. igpu)
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
end
