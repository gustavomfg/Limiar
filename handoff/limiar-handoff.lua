-- Limiar: o primeiro frame do Hyprland é o mesmo wallpaper nítido em que o
-- greeter terminou, para a passagem greeter -> desktop não mostrar preto.
--
-- Carregue no ~/.config/caelestia/hypr-user.lua com pcall (sem o arquivo,
-- nada acontece e o Hyprland segue normal):
--
--     pcall(dofile, "<repo>/handoff/limiar-handoff.lua")
--
-- 1. misc:background_color = cor média do wallpaper, lida de
--    /var/lib/limiar/wallpaper.color (sem o arquivo, a cor do Caelestia fica);
-- 2. sem logo e sem splash do Hyprland;
-- 3. no hyprland.start, limiar-handoff pinta o wallpaper na camada
--    background (Quickshell) até o Caelestia abrir o dele por cima.

local state = os.getenv("LIMIAR_STATE_DIR") or "/var/lib/limiar"

-- Pasta deste arquivo, para achar o lançador ao lado dele.
local here = "."
do
    local info = debug and debug.getinfo and debug.getinfo(1, "S")
    if info and type(info.source) == "string" and info.source:sub(1, 1) == "@" then
        here = info.source:sub(2):match("^(.*)/[^/]*$") or "."
    end
end

local misc = {
    disable_hyprland_logo    = true,
    disable_splash_rendering = true,
    force_default_wallpaper  = 0,
}

local f = io.open(state .. "/wallpaper.color", "r")
if f then
    local c = (f:read("*l") or ""):match("^%s*(%x%x%x%x%x%x)")
    f:close()
    if c then misc.background_color = "rgb(" .. c:lower() .. ")" end
end

hl.config({ misc = misc })

hl.on("hyprland.start", function()
    hl.exec_cmd("'" .. here:gsub("'", "'\\''") .. "/limiar-handoff'")
end)
