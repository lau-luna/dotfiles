-- HyDE -> ~/.config/hypr/hyprland.conf (user editable, lua port)
-- Migrated 2026-08-29 from the hyprlang chain below.
-- In Hyprland 0.56 this file IS the config; the .conf chain is ignored.
-- Rollback: remove this file (and the other .lua modules) and `hyprctl reload`
-- to fall back to the previous hyprlang configuration.

local H = os.getenv("HOME") or "/home/lau"
local SH = (os.getenv("XDG_DATA_HOME") or H .. "/.local/share") .. "/hypr"
local CF = (os.getenv("XDG_CONFIG_HOME") or H .. "/.config") .. "/hypr"

-- GPU session environment: Intel (card1) renders, NVIDIA (card0) only drives the HDMI output.
-- Use prime-run / __NV_PRIME_RENDER_OFFLOAD=1 per-app when the dGPU is needed.
hl.env("AQ_DRM_DEVICES", CF .. "/intel-igpu:" .. CF .. "/nvidia-dgpu")
hl.env("LIBVA_DRIVER_NAME", "iHD")
-- hl.env("GBM_BACKEND", "nvidia-drm")
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

-- HyDE base chain (~/.local/share/hypr/hyprland.conf order)
dofile(SH .. "/env.lua")
dofile(SH .. "/defaults.lua")
dofile(SH .. "/windowrules.lua")
dofile(SH .. "/dynamic.lua")

-- # hyprlang if SCREEN_SHADER_COMPILED
local shader = CF .. "/shaders/.compiled.cache.glsl"
local fh = io.open(shader, "r")
if fh then
    fh:close()
    hl.config({ decoration = { screen_shader = shader } })
end

dofile(SH .. "/startup.lua")

-- User files (~/.config/hypr)
dofile(CF .. "/keybindings.lua")
dofile(CF .. "/windowrules-user.lua")
dofile(CF .. "/monitors.lua")
dofile(CF .. "/userprefs.lua")

hl.env("LIBVA_DRIVER_NAME", "iHD")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "mesa")
