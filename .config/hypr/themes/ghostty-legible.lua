-- ghostty-legible para Hyprland
--
-- Misma paleta que ~/.config/kitty/themes/ghostty-legible.conf.
-- Se carga desde userprefs.lua, después de los temas de HyDE, así que
-- estos colores ganan sobre los que genera wallbash.
--
-- Para volver al look anterior, comentá el dofile correspondiente en
-- userprefs.lua (los bordes/groupbar vuelven a los colores de HyDE).

local c = {
    bg = "050505",
    fg = "f0f0f0",

    black   = "24262a",
    red     = "e06c75",
    green   = "b8c46a",
    yellow  = "f0c674",
    blue    = "8fb4e0",
    magenta = "c39ac9",
    cyan    = "8abeb7",
    white   = "d8dbd9",
    gray    = "8a8d92",
    dark_gray = "55595e",

    red_bright     = "ef7d86",
    green_bright   = "cbd95c",
    yellow_bright  = "f5d76e",
    blue_bright    = "a3c6f0",
    magenta_bright = "d4a8dc",
    cyan_bright    = "9fd4cc",
    white_bright   = "f2f2f2",
}

local function rgba(hex, alpha)
    return "rgba(" .. hex .. (alpha or "ff") .. ")"
end

hl.config({
    general = {
        col = {
            -- Ventana activa: gris oscuro, sobrio pero visible.
            active_border = {
                colors = { rgba(c.dark_gray) },
                angle = 0,
            },
            -- Ventana inactiva: negro -> gris, bien discreta.
            inactive_border = {
                colors = { rgba(c.black, "cc"), rgba(c.gray, "cc") },
                angle = 45,
            },
        },
    },

    group = {
        col = {
            border_active = {
                colors = { rgba(c.dark_gray) },
                angle = 0,
            },
            border_inactive = {
                colors = { rgba(c.black, "cc"), rgba(c.gray, "cc") },
                angle = 45,
            },
            border_locked_active = {
                colors = { rgba(c.red), rgba(c.yellow) },
                angle = 45,
            },
            border_locked_inactive = {
                colors = { rgba(c.gray, "cc"), rgba(c.gray, "cc") },
                angle = 45,
            },
        },

        groupbar = {
            col = {
                active          = rgba(c.blue, "ee"),
                inactive        = rgba(c.black, "ee"),
                locked_active   = rgba(c.magenta, "ee"),
                locked_inactive = rgba(c.yellow, "ee"),
            },
            text_color          = rgba(c.white_bright, "ee"),
            text_color_inactive = rgba(c.gray, "ee"),
        },
    },
})
