-- NOTE: SKLib UI builders have been split into Core/UI/Base.lua and Core/UI/Widgets.lua.
-- This file is no longer loaded by SKLib.toc (kept for reference only).
local SKLib = assert(_G.SKLib, "SKLib must load before its UI builders")
local UI = SKLib.UI or {}
SKLib.UI = UI

local COLORS = SKLib.Theme.colors
local WHITE_TEXTURE = "Interface\\Buttons\\WHITE8X8"
local DEFAULT_INSETS = { left = 1, right = 1, top = 1, bottom = 1 }
local widgetSequence = 0
UI.DEFAULT_INSETS = DEFAULT_INSETS

local function NextWidgetName(kind)
    widgetSequence = widgetSequence + 1
    return ("SKLib%s%d"):format(kind, widgetSequence)
end

local function FormatSliderValue(value, step)
    if step < 1 then
        return ("%.2f"):format(value)
    end
    return tostring(math.floor(value + 0.5))
end

local function ApplyInterfaceFont(fontString, template, fontPath, size, flags)
    local _, templateSize = fontString:GetFont()
    local templateName = type(template) == "string" and template or ""
    local typography = SKLib.Theme.typography or {}
    local defaultSize = typography.body or templateSize or 12
    if templateName:find("Large", 1, true) then
        defaultSize = typography.heading or templateSize or defaultSize
    elseif templateName:find("Small", 1, true) then
        defaultSize = typography.small or templateSize or defaultSize
    end
    local fonts = SKLib.Theme.fonts or {}
    fontString:SetFont(
        fontPath or fonts.interface or STANDARD_TEXT_FONT,
        size or defaultSize or templateSize or 12,
        flags or "")
    local shadow = typography.shadow
    local shadowOffset = typography.shadowOffset
    if shadow and shadowOffset then
        fontString:SetShadowColor(unpack(shadow))
        fontString:SetShadowOffset(unpack(shadowOffset))
    else
        fontString:SetShadowColor(0, 0, 0, 0)
        fontString:SetShadowOffset(0, 0)
    end
end

function UI:ConfigureFrame(widget, params, defaultCenter)
    params = params or {}
    if params.width ~= nil then
        widget:SetWidth(params.width)
    end
    if params.height ~= nil then
        widget:SetHeight(params.height)
    end

    widget:ClearAllPoints()
    if params.points then
        for _, point in ipairs(params.points) do
            widget:SetPoint(unpack(point))
        end
        return
    end

    local point = params.point
    if type(point) == "table" then
        if point[1] then
            widget:SetPoint(unpack(point))
        else
            local position = point.pos or "CENTER"
            if point.relativeTo then
                widget:SetPoint(position, point.relativeTo, point.relativePoint or position,
                    point.x or 0, point.y or 0)
            else
                widget:SetPoint(position, point.x or 0, point.y or 0)
            end
        end
    elseif type(point) == "string" then
        widget:SetPoint(point)
    elseif defaultCenter ~= false then
        widget:SetPoint("CENTER")
    end
end

function UI:ApplyBackdrop(widget, params)
    params = params or {}
    widget:SetBackdrop({
        bgFile = params.bgFile or WHITE_TEXTURE,
        edgeFile = params.edgeFile or WHITE_TEXTURE,
        tileEdge = false,
        edgeSize = params.edgeSize or 1,
        insets = params.insets or DEFAULT_INSETS,
    })
    widget:SetBackdropColor(unpack(params.background or COLORS.panel))
    widget:SetBackdropBorderColor(unpack(params.border or COLORS.border))
end

function UI:FrameBuilder(params)
    params = params or {}
    local widget = CreateFrame(
        params.frameType or "Frame",
        params.frameName,
        params.parent,
        "BackdropTemplate")
    self:ConfigureFrame(widget, params, true)
    self:ApplyBackdrop(widget, params)
    return widget
end

function UI:FontBuilder(params)
    params = params or {}
    local template = params.template or "GameTooltipText"
    local label = params.parent:CreateFontString(nil, params.layer or "OVERLAY", template)
    self:ConfigureFrame(label, params, true)
    label:SetText(params.text or "")
    ApplyInterfaceFont(label, template, params.fontPath, params.size, params.flags)
    label:SetTextColor(unpack(params.color or COLORS.text))
    if params.justifyH then
        label:SetJustifyH(params.justifyH)
    end
    if params.wordWrap ~= nil then
        label:SetWordWrap(params.wordWrap)
    end
    return label
end

function UI:CreateFont(parent, text, template, point, relativeTo, relativePoint, x, y, color, fontPath, size, flags, layer)
    template = template or "GameTooltipText"
    local label = parent:CreateFontString(nil, layer or "OVERLAY", template)
    ApplyInterfaceFont(label, template, fontPath, size, flags)
    if type(point) == "table" then
        self:ConfigureFrame(label, { point = point }, false)
    elseif point then
        label:SetPoint(point, relativeTo, relativePoint, x, y)
    end
    label:SetText(text or "")
    if color then
        label:SetTextColor(unpack(color))
    end
    return label
end

function UI:CreateBackdropFrame(params, colors)
    params = params or {}
    local frame = CreateFrame(
        params.frameType or "Frame",
        params.name or params.frameName,
        params.parent,
        params.template or "BackdropTemplate")
    self:ConfigureFrame(frame, params, params.defaultCenter == true)

    if params.backdrop ~= false then
        local backdrop = params.backdrop or {}
        local backdropInfo = {
            bgFile = backdrop.bgFile or WHITE_TEXTURE,
            edgeFile = backdrop.edgeFile or WHITE_TEXTURE,
            edgeSize = backdrop.edgeSize or 1,
        }
        if backdrop.insets ~= false then
            backdropInfo.insets = backdrop.insets or DEFAULT_INSETS
        end
        frame:SetBackdrop(backdropInfo)
        local palette = colors or params.colors or COLORS
        frame:SetBackdropColor(unpack(params.backgroundColor or palette.panel))
        frame:SetBackdropBorderColor(unpack(params.borderColor or palette.border))
    end
    return frame
end

function UI:ButtonBuilder(params)
    params = params or {}
    local button = CreateFrame("Button", params.buttonName, params.parent, "BackdropTemplate")
    self:ConfigureFrame(button, params, params.defaultCenter ~= false)
    self:ApplyBackdrop(button, params)
    button:RegisterForClicks(unpack(params.clicks or { "LeftButtonUp" }))

    local label
    if params.text ~= nil then
        label = self:FontBuilder({
            parent = button,
            template = params.fontTemplate or "GameFontNormal",
            text = params.text,
            point = { "CENTER", button, "CENTER", 0, 0 },
            color = params.textColor or COLORS.text,
            wordWrap = false,
        })
        button.label = label
    end

    local normalBackground = params.background or COLORS.panel
    local hoverBackground = params.hoverBackground or COLORS.panelHover
    local normalBorder = params.border or COLORS.border
    local hoverBorder = params.hoverBorder or COLORS.accent
    local normalTextColor = params.textColor or COLORS.text
    local hoverTextColor = params.hoverTextColor or normalTextColor
    button:SetScript("OnEnter", function(widget)
        widget:SetBackdropColor(unpack(hoverBackground))
        widget:SetBackdropBorderColor(unpack(hoverBorder))
        if label then
            label:SetTextColor(unpack(hoverTextColor))
        end
        if params.onEnterScript then
            params.onEnterScript(widget)
        end
    end)
    button:SetScript("OnLeave", function(widget)
        widget:SetBackdropColor(unpack(normalBackground))
        widget:SetBackdropBorderColor(unpack(normalBorder))
        if label then
            label:SetTextColor(unpack(normalTextColor))
        end
        if params.onLeaveScript then
            params.onLeaveScript(widget)
        end
    end)
    if params.onClickScript then
        button:SetScript("OnClick", params.onClickScript)
    end
    return button
end

function UI:ToggleBuilder(params)
    params = params or {}
    local width = params.width or 360
    local description = params.description
    local row = self:ButtonBuilder({
        parent = params.parent,
        width = width,
        height = params.height or (description and 56 or 42),
        point = params.point,
        background = params.background or COLORS.panelRaised,
        hoverBackground = params.hoverBackground or COLORS.panelHover,
        border = params.border or COLORS.border,
        hoverBorder = params.hoverBorder,
    })

    local label = self:FontBuilder({
        parent = row,
        template = params.fontTemplate or "GameFontNormal",
        text = params.label or "",
        point = { "TOPLEFT", row, "TOPLEFT", 12, -9 },
        color = params.textColor or COLORS.text,
        justifyH = "LEFT",
    })
    label:SetWidth(width - (params.labelRightPadding or 78))

    if description then
        local help = self:FontBuilder({
            parent = row,
            template = params.descriptionFontTemplate or "GameFontHighlightSmall",
            text = description,
            point = { "TOPLEFT", row, "TOPLEFT", 12, -29 },
            color = params.descriptionColor or COLORS.muted,
            justifyH = "LEFT",
            wordWrap = true,
        })
        help:SetWidth(width - (params.labelRightPadding or 78))
    end

    local switch = self:FrameBuilder({
        parent = row,
        width = params.switchWidth or 38,
        height = params.switchHeight or 20,
        point = {
            "RIGHT", row, "RIGHT",
            -(params.switchRightInset or 12), 0,
        },
        background = params.switchBackground or COLORS.background,
        border = params.switchBorder or COLORS.border,
    })
    switch:EnableMouse(false)

    local thumb = self:FrameBuilder({
        parent = switch,
        width = params.thumbSize or 14,
        height = params.thumbSize or 14,
        background = params.thumbOffColor or COLORS.muted,
        border = params.thumbOffColor or COLORS.muted,
    })
    thumb:EnableMouse(false)

    local function Refresh()
        local enabled = params.getValue and params.getValue() == true or false
        local switchColor = enabled and (params.switchOnColor or COLORS.accentSoft)
            or (params.switchBackground or COLORS.background)
        local thumbColor = enabled and (params.thumbOnColor or COLORS.accent)
            or (params.thumbOffColor or COLORS.muted)
        switch:SetBackdropColor(unpack(switchColor))
        thumb:ClearAllPoints()
        thumb:SetPoint(enabled and "RIGHT" or "LEFT", switch,
            enabled and "RIGHT" or "LEFT", enabled and -3 or 3, 0)
        thumb:SetBackdropColor(unpack(thumbColor))
        thumb:SetBackdropBorderColor(unpack(thumbColor))
    end

    row:SetScript("OnClick", function()
        local enabled = params.getValue and params.getValue() == true or false
        if params.onValueChanged then
            params.onValueChanged(not enabled)
        end
        Refresh()
    end)
    return row, Refresh
end

function UI:SliderRowBuilder(params)
    params = params or {}
    local minimum = params.min or 1
    local maximum = params.max or 20
    local step = params.step or 1
    local width = params.width or 360
    local row = self:FrameBuilder({
        parent = params.parent,
        width = width,
        height = params.height or 54,
        point = params.point,
        background = params.background or COLORS.panelRaised,
        border = params.border or COLORS.border,
    })

    self:FontBuilder({
        parent = row,
        template = params.fontTemplate or "GameFontNormal",
        text = params.label or "",
        point = { "TOPLEFT", row, "TOPLEFT", 12, -10 },
        color = params.textColor or COLORS.text,
    })
    local valueLabel = self:FontBuilder({
        parent = row,
        template = params.valueFontTemplate or "GameFontHighlight",
        text = "",
        point = { "TOPRIGHT", row, "TOPRIGHT", -12, -10 },
        color = params.valueColor or COLORS.accent,
    })

    local slider = self:SliderBuilder({
        parent = row,
        width = width - (params.sliderHorizontalPadding or 28),
        height = params.sliderHeight or 12,
        point = {
            "TOPLEFT", row, "TOPLEFT",
            params.sliderLeftInset or 12, params.sliderTopOffset or -31,
        },
        min = minimum,
        max = maximum,
        step = step,
        value = params.getValue and params.getValue() or minimum,
        onValueChanged = function(_, value)
            local rounded = math.floor(value / step + 0.5) * step
            if step < 1 then
                rounded = math.floor(rounded * 100 + 0.5) / 100
            end
            valueLabel:SetText(params.formatter and params.formatter(rounded)
                or FormatSliderValue(rounded, step))
            if params.onValueChanged then
                params.onValueChanged(rounded)
            end
        end,
        onMouseUpScript = params.onCommit,
    })

    local track = slider:CreateTexture(nil, "BACKGROUND")
    local trackColor = params.trackColor or COLORS.border
    track:SetColorTexture(trackColor[1], trackColor[2], trackColor[3], trackColor[4] or 1)
    track:SetPoint("LEFT", slider, "LEFT", 0, 0)
    track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
    track:SetHeight(params.trackHeight or 3)

    local function Refresh()
        local value = params.getValue and params.getValue() or minimum
        slider:SetCurrentValue(value)
        valueLabel:SetText(params.formatter and params.formatter(value)
            or FormatSliderValue(value, step))
    end
    Refresh()
    return row, Refresh, slider
end

function UI:ColorPickerRowBuilder(params)
    params = params or {}
    local row = self:ButtonBuilder({
        parent = params.parent,
        width = params.width or 360,
        height = params.height or 46,
        point = params.point,
        background = params.background or COLORS.panelRaised,
        hoverBackground = params.hoverBackground or COLORS.panelHover,
        border = params.border or COLORS.border,
    })
    self:FontBuilder({
        parent = row,
        template = params.fontTemplate or "GameFontNormal",
        text = params.label or "",
        point = { "LEFT", row, "LEFT", 12, 0 },
        color = params.textColor or COLORS.text,
    })

    local swatch = row:CreateTexture(nil, "ARTWORK")
    swatch:SetPoint("RIGHT", row, "RIGHT", -(params.swatchRightInset or 12), 0)
    swatch:SetSize(params.swatchWidth or 32, params.swatchHeight or 24)

    local function Refresh()
        local color = params.getColor and params.getColor()
        color = color or params.defaultColor or COLORS.accent
        swatch:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    end

    row:SetScript("OnClick", function()
        local color = params.getColor and params.getColor() or params.defaultColor or COLORS.accent
        local oldRed, oldGreen, oldBlue = color[1], color[2], color[3]
        local function ApplyColor(red, green, blue)
            if params.onColorChanged then
                params.onColorChanged(red, green, blue)
            elseif params.getColor then
                local current = params.getColor()
                current[1], current[2], current[3] = red, green, blue
            end
            Refresh()
        end
        ColorPickerFrame:SetupColorPickerAndShow({
            r = oldRed,
            g = oldGreen,
            b = oldBlue,
            hasOpacity = false,
            swatchFunc = function()
                ApplyColor(ColorPickerFrame:GetColorRGB())
            end,
            cancelFunc = function()
                ApplyColor(oldRed, oldGreen, oldBlue)
            end,
        })
    end)
    Refresh()
    return row, Refresh
end

function UI:SliderBuilder(params)
    params = params or {}
    local sliderName = params.sliderName or NextWidgetName("Slider")
    local slider = CreateFrame("Slider", sliderName, params.parent)
    self:ConfigureFrame(slider, params, true)

    local minimum = params.min or 1
    local maximum = params.max or 20
    slider:SetMinMaxValues(minimum, maximum)
    slider:SetValueStep(params.step or 1)
    slider:SetObeyStepOnDrag(true)

    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetColorTexture(unpack(COLORS.accent))
    thumb:SetSize(params.thumbWidth or 12, params.thumbHeight or 12)
    slider:SetThumbTexture(thumb)

    local updating = false
    slider:SetScript("OnValueChanged", function(widget, value)
        if not updating and params.onValueChanged then
            params.onValueChanged(widget, value)
        end
    end)
    slider.SetCurrentValue = function(widget, value)
        updating = true
        widget:SetValue(value)
        updating = false
    end

    if params.onMouseUpScript then
        slider:SetScript("OnMouseUp", params.onMouseUpScript)
    end
    slider:SetCurrentValue(params.value or minimum)
    return slider
end
