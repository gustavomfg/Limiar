-- UMBRA: o primeiro frame do Hyprland é o mesmo wallpaper nítido em que o
-- greeter terminou. Carregue no topo do ~/.config/caelestia/hypr-user.lua:
--
--     pcall(dofile, "/usr/share/umbra/hyprland/umbra-handoff.lua")
--
-- 1. misc:background_color = cor média do wallpaper (gravada pelo
--    umbra-wallpaper-sync), para que nem o fundo do compositor seja preto;
-- 2. sem logo e sem splash do Hyprland;
-- 3. umbra-handoff pinta o wallpaper na camada background antes do Caelestia.

local color = "1d1733"
local f = io.open("/var/lib/umbra/wallpaper.color", "r")
if f then
    local c = f:read("*l")
    f:close()
    if c and c:match("^%x%x%x%x%x%x$") then color = c end
end

hl.config({
    misc = {
        background_color         = "rgb(" .. color .. ")",
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
    },
})

hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/umbra/umbra-handoff")
end)
