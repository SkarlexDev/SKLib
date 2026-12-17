local SKLib = assert(_G.SKLib, "SKLib must load before its UI builders")
local UI = SKLib.UI

local COLORS = SKLib.Theme.colors
local WHITE_TEXTURE = "Interface\\Buttons\\WHITE8X8"
local DEFAULT_INSETS = UI.DEFAULT_INSETS

-- Cache frequently used globals for the widget builder path
local math_floor = math.floor
local unpack = unpack or table.unpack
local tostring = tostring

local widgetSequence = 0

local function NextWidgetName(kind)
    widgetSequence = widgetSequence + 1
    return ("SKLib%s%d"):format(kind, widgetSequence)
end

local function FormatSliderValue(value, step)
    if step < 1 then
        return ("%.2f"):format(value)
    end
    return tostring(math_floor(value + 0.5))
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

    local hovered = false
    local function Refresh()
        local enabled = params.getValue and params.getValue() == true or false
        local switchColor = enabled and (params.switchOnColor or COLORS.accentSoft)
            or (params.switchBackground or COLORS.background)
        local thumbColor = enabled and (params.thumbOnColor or COLORS.accent)
            or (params.thumbOffColor or COLORS.muted)

        if hovered then
            switchColor = enabled and (params.switchHoverOnColor or switchColor)
                or (params.switchHoverOffColor or COLORS.panelHover)
            thumbColor = params.thumbHoverColor or COLORS.text
        end

        switch:SetBackdropColor(unpack(switchColor))
        switch:SetBackdropBorderColor(unpack(
            hovered and (params.switchHoverBorder or COLORS.accent)
            or (params.switchBorder or COLORS.border)))
        switch:SetAlpha(hovered and 1 or (params.switchAlpha or 0.9))
        thumb:ClearAllPoints()
        thumb:SetPoint(enabled and "RIGHT" or "LEFT", switch,
            enabled and "RIGHT" or "LEFT", enabled and -3 or 3, 0)
        thumb:SetBackdropColor(unpack(thumbColor))
        thumb:SetBackdropBorderColor(unpack(thumbColor))
        thumb:SetAlpha(hovered and 1 or (params.thumbAlpha or 0.9))
    end

    row:HookScript("OnEnter", function()
        hovered = true
        Refresh()
    end)
    row:HookScript("OnLeave", function()
        hovered = false
        Refresh()
    end)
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
            local rounded = math_floor(value / step + 0.5) * step
            if step < 1 then
                rounded = math_floor(rounded * 100 + 0.5) / 100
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
        if ColorPickerFrame.SetupColorPickerAndShow then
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
        else
            -- Legacy clients (Forever / Classic / old retail) use the per-frame color picker API
            local function OnCancel()
                ApplyColor(oldRed, oldGreen, oldBlue)
            end
            ColorPickerFrame.hasOpacity = false
            ColorPickerFrame.opacity = nil
            ColorPickerFrame.previousValues = { r = oldRed, g = oldGreen, b = oldBlue }
            ColorPickerFrame.func = function()
                local r, g, b = ColorPickerFrame:GetColorRGB()
                ApplyColor(r, g, b)
            end
            ColorPickerFrame.cancelFunc = OnCancel
            ColorPickerFrame:SetColorRGB(oldRed, oldGreen, oldBlue)
            ColorPickerFrame:Show()
        end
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

-- Minimal themed scrollbar with scrolling, track paging, and thumb dragging.
function UI:ScrollbarBuilder(params)
    params = params or {}
    local scrollFrame = params.scrollFrame
    assert(scrollFrame, "ScrollbarBuilder requires a scroll frame")

    local parent = params.parent or scrollFrame
    local width = params.width or 8
    local offset = params.offset or 4
    local thumbInset = params.thumbInset or 1
    local minimumThumbHeight = params.minimumThumbHeight or 24
    local trackColor = params.trackColor or COLORS.border
    local thumbColor = params.thumbColor or COLORS.accentSoft
    local thumbHoverColor = params.thumbHoverColor or COLORS.accent
    local trackAlpha = params.trackAlpha or 0.2
    local thumbAlpha = params.thumbAlpha or 0.35
    local thumbHoverAlpha = params.thumbHoverAlpha or 0.8

    local scrollbar = CreateFrame("Frame", nil, parent)
    scrollbar:SetWidth(width)
    scrollbar:SetPoint("TOPLEFT", scrollFrame, "TOPRIGHT", offset, 0)
    scrollbar:SetPoint("BOTTOMLEFT", scrollFrame, "BOTTOMRIGHT", offset, 0)
    scrollbar:Hide()

    local track = scrollbar:CreateTexture(nil, "BACKGROUND")
    track:SetColorTexture(unpack(trackColor))
    track:SetAlpha(trackAlpha)
    track:SetPoint("TOP", scrollbar, "TOP", 0, -2)
    track:SetPoint("BOTTOM", scrollbar, "BOTTOM", 0, 2)
    track:SetWidth(params.trackWidth or 2)

    local thumb = CreateFrame("Button", nil, scrollbar)
    thumb:EnableMouse(true)
    local thumbTexture = thumb:CreateTexture(nil, "ARTWORK")
    thumbTexture:SetAllPoints()
    thumbTexture:SetColorTexture(unpack(thumbColor))
    thumbTexture:SetAlpha(thumbAlpha)
    thumb.texture = thumbTexture
    thumb:SetPoint("TOPLEFT", scrollbar, "TOPLEFT", thumbInset, 0)
    thumb:SetPoint("TOPRIGHT", scrollbar, "TOPRIGHT", -thumbInset, 0)
    thumb:SetHeight(minimumThumbHeight)
    scrollbar.thumb = thumb

    local function SetThumbAppearance(hovered)
        if hovered then
            thumbTexture:SetColorTexture(unpack(thumbHoverColor))
            thumbTexture:SetAlpha(thumbHoverAlpha)
        else
            thumbTexture:SetColorTexture(unpack(thumbColor))
            thumbTexture:SetAlpha(thumbAlpha)
        end
    end

    local function UpdateThumb()
        local viewHeight = scrollFrame:GetHeight()
        local content = scrollFrame:GetScrollChild()
        local contentHeight = content and content:GetHeight() or viewHeight
        local scrollRange = scrollFrame:GetVerticalScrollRange()

        if viewHeight <= 0 or contentHeight <= viewHeight or scrollRange <= 0 then
            scrollbar:Hide()
            return
        end

        scrollbar:Show()

        local thumbHeight = math.min(
            math.max(viewHeight / contentHeight * viewHeight, minimumThumbHeight),
            viewHeight
        )
        local maxThumbOffset = math.max(viewHeight - thumbHeight, 0)
        local scrollPosition = math.max(0, math.min(scrollFrame:GetVerticalScroll() / scrollRange, 1))
        local thumbOffset = maxThumbOffset * scrollPosition

        thumb:ClearAllPoints()
        thumb:SetPoint("TOPLEFT", scrollbar, "TOPLEFT", thumbInset, -thumbOffset)
        thumb:SetPoint("TOPRIGHT", scrollbar, "TOPRIGHT", -thumbInset, -thumbOffset)
        thumb:SetHeight(thumbHeight)
    end

    local isDragging = false
    local dragStartY = 0
    local dragStartOffset = 0

    thumb:SetScript("OnEnter", function()
        SetThumbAppearance(true)
    end)
    thumb:SetScript("OnLeave", function()
        if not isDragging then
            SetThumbAppearance(false)
        end
    end)
    thumb:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then
            return
        end

        isDragging = true
        SetThumbAppearance(true)
        local _, cursorY = GetCursorPosition()
        local scale = scrollbar:GetEffectiveScale()
        dragStartY = cursorY / scale
        dragStartOffset = scrollbar:GetTop() - thumb:GetTop()

        scrollbar:SetScript("OnUpdate", function(self)
            if not IsMouseButtonDown("LeftButton") then
                isDragging = false
                self:SetScript("OnUpdate", nil)
                SetThumbAppearance(thumb:IsMouseOver())
                return
            end

            local _, currentCursorY = GetCursorPosition()
            local currentY = currentCursorY / scale
            local maxThumbOffset = math.max(scrollbar:GetHeight() - thumb:GetHeight(), 1)
            local newThumbOffset = math.max(0, math.min(
                dragStartOffset + dragStartY - currentY,
                maxThumbOffset
            ))
            local scrollRange = scrollFrame:GetVerticalScrollRange()
            scrollFrame:SetVerticalScroll(newThumbOffset / maxThumbOffset * scrollRange)
        end)
    end)
    thumb:SetScript("OnMouseUp", function()
        isDragging = false
        scrollbar:SetScript("OnUpdate", nil)
        SetThumbAppearance(thumb:IsMouseOver())
    end)

    scrollbar:EnableMouse(true)
    scrollbar:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" or isDragging then
            return
        end

        local _, cursorY = GetCursorPosition()
        local clickY = cursorY / scrollbar:GetEffectiveScale()
        local thumbTop = thumb:GetTop()
        local thumbBottom = thumb:GetBottom()
        local scrollAmount = params.pageStep or scrollFrame:GetHeight()
        local currentScroll = scrollFrame:GetVerticalScroll()
        local scrollRange = scrollFrame:GetVerticalScrollRange()

        if clickY > thumbTop then
            scrollFrame:SetVerticalScroll(math.max(0, currentScroll - scrollAmount))
        elseif clickY < thumbBottom then
            scrollFrame:SetVerticalScroll(math.min(scrollRange, currentScroll + scrollAmount))
        end
    end)

    if params.mouseWheel ~= false then
        scrollFrame:EnableMouseWheel(true)
        scrollFrame:HookScript("OnMouseWheel", function(frame, delta)
            local scrollRange = frame:GetVerticalScrollRange()
            local step = params.scrollStep or math.max(frame:GetHeight() / 10, 1)
            local currentScroll = frame:GetVerticalScroll()
            frame:SetVerticalScroll(math.max(0, math.min(
                scrollRange,
                currentScroll - delta * step
            )))
        end)
    end

    scrollFrame:HookScript("OnVerticalScroll", UpdateThumb)
    scrollFrame:HookScript("OnSizeChanged", UpdateThumb)
    scrollFrame:HookScript("OnShow", function(frame)
        frame:UpdateScrollChildRect()
        UpdateThumb()
    end)
    if scrollFrame:GetScrollChild() then
        scrollFrame:GetScrollChild():HookScript("OnSizeChanged", UpdateThumb)
    end

    scrollbar.Update = UpdateThumb
    UpdateThumb()
    return scrollbar, thumb
end