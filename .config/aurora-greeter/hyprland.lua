-- Hyprland mínimo que solo muestra la pantalla de inicio de Aurora (usuario "greeter")

hl.monitor({
    output   = "eDP-1",
    mode     = "2560x1600@165",
    position = "0x0",
    scale    = "1.25",
})
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")

hl.config({
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        touchpad = { natural_scroll = false },
    },
    misc = {
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
    },
    xwayland = { enabled = false },
})

-- Al terminar (sesión iniciada), cerrar este Hyprland para dar paso al tuyo
hl.on("hyprland.start", function ()
    hl.exec_cmd("sh -c 'quickshell -p /etc/greetd/aurora; hyprctl dispatch \"hl.dsp.exit()\"'")
end)
