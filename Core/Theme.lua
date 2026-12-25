local SKLib = assert(_G.SKLib, "SKLib must load before its theme")
local Util = SKLib.Util

local pairs = pairs
local type = type
local ipairs = ipairs

-- Curated Warcraft-inspired modern dark palettes (2026-2027).
-- Calibrated for low eye fatigue, crisp hierarchy, and unmistakable WoW identity.
local PRESETS = {
    sklib_default = {
        id = "sklib_default",
        label = "SKLib Default",
        description = "Original SKLib dark slate & teal palette.",
        colors = {
            background   = { 0.028, 0.034, 0.046, 0.99 },
            panel        = { 0.050, 0.062, 0.079, 0.99 },
            panelRaised  = { 0.064, 0.078, 0.098, 1.00 },
            panelHover   = { 0.076, 0.094, 0.116, 1.00 },
            accent       = { 0.340, 0.730, 0.680, 1.00 },
            accentHover  = { 0.440, 0.800, 0.750, 1.00 },
            accentSoft   = { 0.170, 0.400, 0.380, 1.00 },
            text         = { 0.910, 0.930, 0.960, 1.00 },
            muted        = { 0.720, 0.770, 0.820, 1.00 },
            subtle       = { 0.500, 0.550, 0.620, 1.00 },
            border       = { 0.160, 0.190, 0.230, 1.00 },
            borderStrong = { 0.240, 0.285, 0.345, 1.00 },
            green        = { 0.300, 0.590, 0.450, 1.00 },
            success      = { 0.300, 0.590, 0.450, 1.00 },
            greenSoft    = { 0.100, 0.220, 0.170, 0.92 },
            danger       = { 0.880, 0.350, 0.380, 1.00 },
            dangerSoft   = { 0.320, 0.120, 0.140, 0.92 },
            warning      = { 0.940, 0.720, 0.260, 1.00 },
            warningSoft  = { 0.290, 0.220, 0.090, 0.92 },
            info         = { 0.373, 0.659, 0.961, 1.00 },
            gold         = { 1.000, 0.820, 0.200, 1.00 },
        },
    },
    midnight_void = {
        id = "midnight_void",
        label = "Midnight Void",
        description = "Deep Void indigo with luminous Xal'atath iris glow.",
        colors = {
            background   = { 0.039, 0.035, 0.071, 0.97 }, -- #0A0912
            panel        = { 0.067, 0.063, 0.118, 0.99 }, -- #11101E
            panelRaised  = { 0.098, 0.090, 0.165, 1.00 }, -- #19172A
            panelHover   = { 0.137, 0.125, 0.227, 1.00 }, -- #23203A
            accent       = { 0.639, 0.486, 1.000, 1.00 }, -- #A37CFF (Void Iris)
            accentHover  = { 0.741, 0.616, 1.000, 1.00 }, -- #BD9DFF
            accentSoft   = { 0.200, 0.145, 0.345, 0.94 }, -- #332558
            text         = { 0.941, 0.941, 0.984, 1.00 }, -- #F0F0FB
            muted        = { 0.627, 0.639, 0.761, 1.00 }, -- #A0A3C2
            subtle       = { 0.459, 0.471, 0.600, 1.00 }, -- #757899
            border       = { 0.192, 0.180, 0.286, 0.92 }, -- #312E49
            borderStrong = { 0.314, 0.290, 0.455, 1.00 }, -- #504A74
            green        = { 0.286, 0.855, 0.663, 1.00 }, -- #49DAA9
            success      = { 0.286, 0.855, 0.663, 1.00 },
            greenSoft    = { 0.094, 0.247, 0.200, 0.92 },
            danger       = { 0.961, 0.376, 0.502, 1.00 }, -- #F56080
            dangerSoft   = { 0.306, 0.114, 0.153, 0.92 },
            warning      = { 0.980, 0.761, 0.314, 1.00 },
            warningSoft  = { 0.294, 0.220, 0.094, 0.92 },
            info         = { 0.361, 0.882, 0.902, 1.00 }, -- #5CE1E6 (Arcane Cyan)
            gold         = { 0.984, 0.824, 0.388, 1.00 },
        },
    },
    fel_emerald = {
        id = "fel_emerald",
        label = "Fel Emerald",
        description = "Dark Legion charcoal accented with crisp Fel jade.",
        colors = {
            background   = { 0.035, 0.055, 0.047, 0.97 }, -- #090E0C
            panel        = { 0.059, 0.090, 0.075, 0.99 }, -- #0F1713
            panelRaised  = { 0.086, 0.125, 0.106, 1.00 }, -- #16201B
            panelHover   = { 0.118, 0.173, 0.145, 1.00 }, -- #1E2C25
            accent       = { 0.259, 0.878, 0.584, 1.00 }, -- #42E095 (Fel Jade)
            accentHover  = { 0.420, 0.925, 0.678, 1.00 }, -- #6BECAD
            accentSoft   = { 0.086, 0.259, 0.176, 0.92 }, -- #16422D
            text         = { 0.925, 0.965, 0.945, 1.00 }, -- #ECF6F1
            muted        = { 0.588, 0.706, 0.651, 1.00 }, -- #96B4A6
            subtle       = { 0.420, 0.525, 0.478, 1.00 }, -- #6B867A
            border       = { 0.161, 0.231, 0.196, 0.92 }, -- #293B32
            borderStrong = { 0.251, 0.357, 0.306, 1.00 }, -- #405B4E
            green        = { 0.306, 0.898, 0.588, 1.00 }, -- #4EE596
            success      = { 0.306, 0.898, 0.588, 1.00 },
            greenSoft    = { 0.094, 0.263, 0.180, 0.92 },
            danger       = { 0.945, 0.380, 0.400, 1.00 }, -- #F16166
            dangerSoft   = { 0.294, 0.114, 0.122, 0.92 },
            warning      = { 0.941, 0.753, 0.306, 1.00 }, -- #F0C04E
            warningSoft  = { 0.282, 0.220, 0.090, 0.92 },
            info         = { 0.388, 0.761, 0.945, 1.00 },
            gold         = { 0.965, 0.824, 0.365, 1.00 },
        },
    },
    frostmourne_ice = {
        id = "frostmourne_ice",
        label = "Frostmourne Ice",
        description = "Glacial Death Knight navy with runeblade frost blue.",
        colors = {
            background   = { 0.031, 0.051, 0.078, 0.97 }, -- #080D14
            panel        = { 0.055, 0.082, 0.125, 0.99 }, -- #0E1520
            panelRaised  = { 0.078, 0.118, 0.173, 1.00 }, -- #141E2C
            panelHover   = { 0.110, 0.161, 0.235, 1.00 }, -- #1C293C
            accent       = { 0.404, 0.761, 1.000, 1.00 }, -- #67C2FF (Runeblade Frost)
            accentHover  = { 0.557, 0.835, 1.000, 1.00 }, -- #8ED5FF
            accentSoft   = { 0.106, 0.227, 0.349, 0.92 }, -- #1B3A59
            text         = { 0.922, 0.953, 0.988, 1.00 }, -- #EBF3FC
            muted        = { 0.596, 0.690, 0.796, 1.00 }, -- #98B0CB
            subtle       = { 0.427, 0.514, 0.620, 1.00 }, -- #6D839E
            border       = { 0.157, 0.220, 0.302, 0.92 }, -- #28384D
            borderStrong = { 0.247, 0.341, 0.467, 1.00 }, -- #3F5777
            green        = { 0.286, 0.824, 0.663, 1.00 }, -- #49D2A9
            success      = { 0.286, 0.824, 0.663, 1.00 },
            greenSoft    = { 0.094, 0.247, 0.204, 0.92 },
            danger       = { 0.945, 0.400, 0.478, 1.00 }, -- #F1667A
            dangerSoft   = { 0.294, 0.118, 0.145, 0.92 },
            warning      = { 0.973, 0.773, 0.341, 1.00 },
            warningSoft  = { 0.286, 0.220, 0.102, 0.92 },
            info         = { 0.451, 0.796, 1.000, 1.00 },
            gold         = { 0.980, 0.827, 0.380, 1.00 },
        },
    },
}

local PRESET_ORDER = { "sklib_default", "midnight_void", "fel_emerald", "frostmourne_ice" }
local DEFAULT_PRESET = "sklib_default"

local EDITABLE_GROUPS = {
    {
        title = "SURFACES",
        keys = {
            { key = "background",  label = "Canvas Background" },
            { key = "panel",       label = "Panel / Header" },
            { key = "panelRaised", label = "Card / Row" },
            { key = "panelHover",  label = "Hover Lift" },
        },
    },
    {
        title = "BRAND & BORDERS",
        keys = {
            { key = "accent",       label = "Primary Accent" },
            { key = "accentHover",  label = "Accent Hover" },
            { key = "accentSoft",   label = "Accent Soft Fill" },
            { key = "border",       label = "Hairline Border" },
            { key = "borderStrong", label = "Focus Border" },
        },
    },
    {
        title = "TYPOGRAPHY",
        keys = {
            { key = "text",   label = "Primary Text" },
            { key = "muted",  label = "Muted Text" },
            { key = "subtle", label = "Subtle / Meta" },
        },
    },
    {
        title = "SEMANTIC STATUS",
        keys = {
            { key = "green",   label = "Success / ON" },
            { key = "danger",  label = "Danger / Destroy" },
            { key = "warning", label = "Warning" },
            { key = "info",    label = "Info" },
            { key = "gold",    label = "Gold Currency" },
        },
    },
}

local EDITABLE_KEYS = {}
for _, group in ipairs(EDITABLE_GROUPS) do
    for _, item in ipairs(group.keys) do
        EDITABLE_KEYS[#EDITABLE_KEYS + 1] = { key = item.key, label = item.label, group = group.title }
    end
end

local function RGBToHex(r, g, b)
    if Util and Util.RGBToHex then
        return Util.RGBToHex(r, g, b)
    end
    local function ch(v)
        v = v or 1
        if v < 0 then v = 0 elseif v > 1 then v = 1 end
        return math.floor(v * 255 + 0.5)
    end
    return ("%02x%02x%02x"):format(ch(r), ch(g), ch(b))
end

local function CloneTable(src)
    local dst = {}
    for k, v in pairs(src) do
        dst[k] = { v[1], v[2], v[3], v[4] or 1 }
    end
    return dst
end

local activeColors = CloneTable(PRESETS[DEFAULT_PRESET].colors)
local activeHex = {}

-- Populate reverse lookup map so SKLib.UI auto-tracks every widget using a Theme color table.
for key, tbl in pairs(activeColors) do
    SKLib._colorKeyByTable[tbl] = key
    activeHex[key] = RGBToHex(tbl[1], tbl[2], tbl[3])
end

local Theme = {
    fonts = {
        interface = "Interface\\AddOns\\SKLib\\Media\\Fonts\\PT_Sans-Narrow-Web-Bold.ttf",
    },
    typography = {
        caption = 11,
        small = 12,
        body = 13,
        heading = 16,
        display = 19,
        shadow = { 0, 0, 0, 0.55 },
        shadowOffset = { 1, -1 },
    },
    spacing = {
        xs = 4,
        sm = 8,
        md = 12,
        lg = 16,
        xl = 20,
    },
    colors = activeColors,
    hex = activeHex,
    presets = PRESETS,
    presetOrder = PRESET_ORDER,
    editableGroups = EDITABLE_GROUPS,
    editableKeys = EDITABLE_KEYS,
    activePreset = DEFAULT_PRESET,
    textColors = {
        green = "PURE_GREEN_COLOR",
        red = "RED_FONT_COLOR",
        yellow = "YELLOW_FONT_COLOR",
        white = "WHITE_FONT_COLOR",
    },
}

SKLib.Theme = Theme

-- Mutates colors[key] IN PLACE so every consumer holding `local COLORS = SKLib.Theme.colors` sees updates immediately.
local function WriteColorInPlace(key, r, g, b, a)
    local target = activeColors[key]
    if not target then
        target = { r, g, b, a or 1 }
        activeColors[key] = target
        SKLib._colorKeyByTable[target] = key
    else
        target[1] = r
        target[2] = g
        target[3] = b
        target[4] = a ~= nil and a or (target[4] or 1)
    end
    activeHex[key] = RGBToHex(r, g, b)
    if key == "green" then
        WriteColorInPlace("success", r, g, b, target[4])
    end
end

function SKLib:GetThemeDB()
    if type(SKLibDB) ~= "table" then
        SKLibDB = {}
    end
    if type(SKLibDB.theme) ~= "table" then
        SKLibDB.theme = {
            preset = DEFAULT_PRESET,
            customByPreset = {},
        }
    end
    if type(SKLibDB.theme.customByPreset) ~= "table" then
        SKLibDB.theme.customByPreset = {}
    end
    -- Migrate any legacy flat custom overrides into the active preset bucket
    if type(SKLibDB.theme.custom) == "table" then
        local presetKey = PRESETS[SKLibDB.theme.preset] and SKLibDB.theme.preset or DEFAULT_PRESET
        local bucket = SKLibDB.theme.customByPreset[presetKey]
        if type(bucket) ~= "table" then
            bucket = {}
            SKLibDB.theme.customByPreset[presetKey] = bucket
        end
        for k, v in pairs(SKLibDB.theme.custom) do
            if bucket[k] == nil then
                bucket[k] = v
            end
        end
        SKLibDB.theme.custom = nil
    end
    SKLibDB.theme.profiles = nil
    SKLibDB.theme.activeProfile = nil
    if not PRESETS[SKLibDB.theme.preset] then
        SKLibDB.theme.preset = DEFAULT_PRESET
    end
    return SKLibDB.theme
end

function SKLib:ApplyThemePreset(presetID, clearCustom)
    local preset = PRESETS[presetID]
    if not preset then
        return false
    end
    local db = self:GetThemeDB()
    db.preset = presetID
    db.activeProfile = nil
    if type(db.customByPreset[presetID]) ~= "table" then
        db.customByPreset[presetID] = {}
    end
    if clearCustom == true then
        wipe(db.customByPreset[presetID])
    end
    Theme.activePreset = presetID

    for key, rgba in pairs(preset.colors) do
        WriteColorInPlace(key, rgba[1], rgba[2], rgba[3], rgba[4] or 1)
    end
    for key, rgba in pairs(db.customByPreset[presetID]) do
        if type(rgba) == "table" and type(rgba[1]) == "number" then
            WriteColorInPlace(key, rgba[1], rgba[2], rgba[3], rgba[4])
        end
    end

    self:NotifyThemeChanged()
    return true
end

function SKLib:SetThemeColor(key, r, g, b, a)
    if not activeColors[key] then
        return
    end
    local db = self:GetThemeDB()
    local presetID = Theme.activePreset or db.preset or DEFAULT_PRESET
    if type(db.customByPreset[presetID]) ~= "table" then
        db.customByPreset[presetID] = {}
    end
    local alpha = a ~= nil and a or (activeColors[key][4] or 1)
    db.customByPreset[presetID][key] = { r, g, b, alpha }
    WriteColorInPlace(key, r, g, b, alpha)
    self:NotifyThemeChanged()
end

function SKLib:ResetThemeColors()
    local db = self:GetThemeDB()
    local presetID = Theme.activePreset or db.preset or DEFAULT_PRESET
    if type(db.customByPreset[presetID]) == "table" then
        wipe(db.customByPreset[presetID])
    end
    return self:ApplyThemePreset(presetID, true)
end

function SKLib:InitializeThemeDB()
    local db = self:GetThemeDB()
    self:ApplyThemePreset(db.preset or DEFAULT_PRESET, false)
end

function Theme:GetPresetList()
    local list = {}
    for _, id in ipairs(PRESET_ORDER) do
        list[#list + 1] = PRESETS[id]
    end
    return list
end
