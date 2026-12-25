local addonName = ...

local SKLib = _G.SKLib or {}
_G.SKLib = SKLib

SKLib.name = addonName
SKLib.version = "2.0.0"
SKLib.apiVersion = 2
-- 110200 = original WoW interface scheme, 120000+ = modern versioned interface scheme
SKLib.interface = select(4, GetBuildInfo()) or 120107
SKLib.isLegacyInterface = (tonumber(SKLib.interface) or 120107) < 120000

SKLib._themeCallbacks = SKLib._themeCallbacks or {}
-- Weak-keyed registry: destroyed frames are garbage-collected automatically (zero leaks).
SKLib._liveFrames = SKLib._liveFrames or setmetatable({}, { __mode = "k" })
SKLib._liveFonts = SKLib._liveFonts or setmetatable({}, { __mode = "k" })
SKLib._liveTextures = SKLib._liveTextures or setmetatable({}, { __mode = "k" })
SKLib._liveButtons = SKLib._liveButtons or setmetatable({}, { __mode = "k" })
SKLib._colorKeyByTable = SKLib._colorKeyByTable or {}

local unpack = unpack or table.unpack
local pairs = pairs
local pcall = pcall
local type = type

function SKLib:ResolveColorKey(colorTable)
    if type(colorTable) ~= "table" then
        return nil
    end
    return self._colorKeyByTable[colorTable]
end

function SKLib:TrackFrameTheme(widget, bgTable, borderTable)
    if not widget or not widget.SetBackdropColor then
        return
    end
    local bgKey = self:ResolveColorKey(bgTable)
    local borderKey = self:ResolveColorKey(borderTable)
    if not bgKey and not borderKey then
        return
    end
    local entry = self._liveFrames[widget] or {}
    if bgKey then entry.bg = bgKey end
    if borderKey then entry.border = borderKey end
    self._liveFrames[widget] = entry
end

function SKLib:TrackFontTheme(fontString, colorTable)
    if not fontString or not fontString.SetTextColor then
        return
    end
    local key = self:ResolveColorKey(colorTable)
    if key then
        self._liveFonts[fontString] = key
    end
end

function SKLib:TrackTextureTheme(texture, colorTable, alphaOverride)
    if not texture or not texture.SetColorTexture then
        return
    end
    local key = self:ResolveColorKey(colorTable)
    if key then
        self._liveTextures[texture] = { key = key, alpha = alphaOverride }
    end
end

function SKLib:TrackButtonTheme(button, bg, hoverBg, border, hoverBorder, text, hoverText)
    if not button then return end
    local entry = {
        bg = self:ResolveColorKey(bg),
        hoverBg = self:ResolveColorKey(hoverBg),
        border = self:ResolveColorKey(border),
        hoverBorder = self:ResolveColorKey(hoverBorder),
        text = self:ResolveColorKey(text),
        hoverText = self:ResolveColorKey(hoverText),
    }
    if entry.bg or entry.hoverBg or entry.border or entry.hoverBorder or entry.text or entry.hoverText then
        self._liveButtons[button] = entry
    end
end

function SKLib:RegisterThemeCallback(key, fn)
    if type(fn) ~= "function" then
        return
    end
    self._themeCallbacks[key or fn] = fn
end

function SKLib:UnregisterThemeCallback(key)
    if key then
        self._themeCallbacks[key] = nil
    end
end

function SKLib:RepaintTrackedWidgets()
    local colors = self.Theme and self.Theme.colors
    if not colors then return end

    for widget, entry in pairs(self._liveFrames) do
        if entry.bg and colors[entry.bg] and widget.SetBackdropColor then
            widget:SetBackdropColor(unpack(colors[entry.bg]))
        end
        if entry.border and colors[entry.border] and widget.SetBackdropBorderColor then
            widget:SetBackdropBorderColor(unpack(colors[entry.border]))
        end
    end

    for fontString, key in pairs(self._liveFonts) do
        local c = colors[key]
        if c and fontString.SetTextColor then
            fontString:SetTextColor(unpack(c))
        end
    end

    for texture, entry in pairs(self._liveTextures) do
        local c = colors[entry.key]
        if c and texture.SetColorTexture then
            texture:SetColorTexture(c[1], c[2], c[3], entry.alpha or c[4] or 1)
        end
    end

    for button, entry in pairs(self._liveButtons) do
        local bg = entry.bg and colors[entry.bg]
        local border = entry.border and colors[entry.border]
        local text = entry.text and colors[entry.text]
        if bg and button.SetBackdropColor then
            button:SetBackdropColor(unpack(bg))
        end
        if border and button.SetBackdropBorderColor then
            button:SetBackdropBorderColor(unpack(border))
        end
        if text and button.label and button.label.SetTextColor then
            button.label:SetTextColor(unpack(text))
        end
    end
end

function SKLib:NotifyThemeChanged()
    self:RepaintTrackedWidgets()
    for _, fn in pairs(self._themeCallbacks) do
        local ok, err = pcall(fn, self.Theme)
        if not ok and geterrorhandler then
            geterrorhandler()(err)
        end
    end
end

local bootFrame = CreateFrame("Frame")
bootFrame:RegisterEvent("ADDON_LOADED")
bootFrame:SetScript("OnEvent", function(self, event, loadedAddon)
    if event == "ADDON_LOADED" and loadedAddon == addonName then
        if SKLib.InitializeThemeDB then
            SKLib:InitializeThemeDB()
        end
        self:UnregisterEvent("ADDON_LOADED")
    end
end)
