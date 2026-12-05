local SKLib = assert(_G.SKLib, "SKLib must load before its theme")

SKLib.Theme = {
    fonts = {
        interface = "Interface\\AddOns\\SKLib\\Media\\Fonts\\PT_Sans-Narrow-Web-Bold.ttf",
    },
    typography = {
        small = 12,
        body = 13,
        heading = 16,
        display = 19,
        shadow = { 0, 0, 0, 0.4 },
        shadowOffset = { 1, -1 },
    },
    spacing = {
        xs = 4,
        sm = 8,
        md = 12,
        lg = 16,
    },
    colors = {
        background = { 0.028, 0.034, 0.046, 0.99 },
        panel = { 0.050, 0.062, 0.079, 0.99 },
        panelHover = { 0.076, 0.094, 0.116, 1 },
        panelRaised = { 0.064, 0.078, 0.098, 1 },
        accent = { 0.34, 0.73, 0.68, 1 },
        accentSoft = { 0.17, 0.40, 0.38, 1 },
        text = { 0.91, 0.93, 0.96, 1 },
        muted = { 0.72, 0.77, 0.82, 1 },
        border = { 0.16, 0.19, 0.23, 1 },
        green = { 0.30, 0.59, 0.45, 1 },
    },
    textColors = {
        green = "PURE_GREEN_COLOR",
        red = "RED_FONT_COLOR",
        yellow = "YELLOW_FONT_COLOR",
        white = "WHITE_FONT_COLOR",
    },
}
