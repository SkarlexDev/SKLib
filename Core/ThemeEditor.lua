local SKLib = assert(_G.SKLib, "SKLib must load before its theme editor")
local UI = SKLib.UI
local Theme = SKLib.Theme
local COLORS = Theme.colors

local ipairs = ipairs
local math_max = math.max
local unpack = unpack or table.unpack

local WINDOW_NAME = "SKLibThemeStudioWindow"
local studio = {
    frame = nil,
    presetCards = {},
    colorRows = {},
    groupHeaders = {},
    previewRefs = {},
}
SKLib.ThemeStudio = studio

local function ApplyCardStyle(widget, bg, border)
    if not widget then return end
    widget:SetBackdropColor(unpack(bg))
    widget:SetBackdropBorderColor(unpack(border))
end

local function CreatePresetCard(parent, preset, width, xOffset, yOffset)
    local card = UI:ButtonBuilder({
        parent = parent,
        width = width,
        height = 58,
        point = { "TOPLEFT", parent, "TOPLEFT", xOffset, yOffset },
        background = COLORS.panelRaised,
        hoverBackground = COLORS.panelHover,
        border = COLORS.border,
        hoverBorder = preset.colors.accent,
        onClickScript = function()
            SKLib:ApplyThemePreset(preset.id, false)
        end,
    })

    local strip = card:CreateTexture(nil, "ARTWORK")
    strip:SetHeight(3)
    strip:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
    strip:SetPoint("TOPRIGHT", card, "TOPRIGHT", -1, -1)
    strip:SetColorTexture(unpack(preset.colors.accent))

    local label = UI:FontBuilder({
        parent = card,
        template = "GameFontNormal",
        text = preset.label,
        point = { "TOPLEFT", card, "TOPLEFT", 10, -12 },
        color = COLORS.text,
        justifyH = "LEFT",
        wordWrap = false,
    })
    label:SetPoint("RIGHT", card, "RIGHT", -8, 0)
    card.title = label

    local dotKeys = { "background", "panelRaised", "accent", "green", "danger" }
    for i, key in ipairs(dotKeys) do
        local c = preset.colors[key]
        UI:CreateBackdropFrame({
            parent = card,
            width = 13,
            height = 13,
            point = { "BOTTOMLEFT", card, "BOTTOMLEFT", 10 + (i - 1) * 17, 10 },
            backgroundColor = c,
            borderColor = preset.colors.borderStrong or COLORS.border,
            backdrop = { insets = false },
        })
    end

    card.preset = preset
    return card
end

local function CreatePreviewCard(parent, width, anchor)
    local card = UI:CardBuilder({
        parent = parent,
        width = width,
        height = 84,
        point = { "TOPLEFT", anchor, "BOTTOMLEFT", 0, -10 },
        background = COLORS.panelRaised,
        border = COLORS.border,
        accentColor = COLORS.accent,
        title = "Live Preview",
    })

    local liveBadge = UI:CreateBackdropFrame({
        parent = card,
        width = 58,
        height = 20,
        point = { "TOPRIGHT", card, "TOPRIGHT", -12, -9 },
        backgroundColor = COLORS.greenSoft,
        borderColor = COLORS.green,
        backdrop = { insets = false },
    })
    local liveDot = liveBadge:CreateTexture(nil, "ARTWORK")
    liveDot:SetSize(6, 6)
    liveDot:SetPoint("LEFT", liveBadge, "LEFT", 10, 0)
    liveDot:SetColorTexture(unpack(COLORS.green))
    SKLib:TrackTextureTheme(liveDot, COLORS.green)

    local liveText = UI:FontBuilder({
        parent = liveBadge,
        template = "GameFontHighlightSmall",
        text = "LIVE",
        point = { "LEFT", liveDot, "RIGHT", 6, 0 },
        color = COLORS.green,
        wordWrap = false,
    })

    local primaryBtn = UI:ButtonBuilder({
        parent = card,
        width = 92,
        height = 26,
        point = { "BOTTOMLEFT", card, "BOTTOMLEFT", 14, 14 },
        text = "Primary",
        fontTemplate = "GameFontNormalSmall",
        background = COLORS.accentSoft,
        hoverBackground = COLORS.panelHover,
        border = COLORS.accent,
        hoverBorder = COLORS.accentHover,
        textColor = COLORS.accent,
        hoverTextColor = COLORS.text,
    })

    local successPill = UI:CreateBackdropFrame({
        parent = card,
        width = 66,
        height = 26,
        point = { "LEFT", primaryBtn, "RIGHT", 8, 0 },
        backgroundColor = COLORS.greenSoft,
        borderColor = COLORS.green,
        backdrop = { insets = false },
    })
    local successLabel = UI:FontBuilder({
        parent = successPill,
        template = "GameFontNormalSmall",
        text = "Success",
        point = { "CENTER", successPill, "CENTER", 0, 0 },
        color = COLORS.green,
        wordWrap = false,
    })

    local dangerPill = UI:CreateBackdropFrame({
        parent = card,
        width = 64,
        height = 26,
        point = { "LEFT", successPill, "RIGHT", 8, 0 },
        backgroundColor = COLORS.dangerSoft,
        borderColor = COLORS.danger,
        backdrop = { insets = false },
    })
    local dangerLabel = UI:FontBuilder({
        parent = dangerPill,
        template = "GameFontNormalSmall",
        text = "Danger",
        point = { "CENTER", dangerPill, "CENTER", 0, 0 },
        color = COLORS.danger,
        wordWrap = false,
    })

    local goldText = UI:FontBuilder({
        parent = card,
        template = "GameFontNormal",
        text = SKLib.Util.FormatMoney(1245080),
        point = { "BOTTOMRIGHT", card, "BOTTOMRIGHT", -14, 19 },
        color = COLORS.gold,
        wordWrap = false,
    })

    studio.previewRefs = {
        card = card,
        liveBadge = liveBadge,
        liveDot = liveDot,
        liveText = liveText,
        primaryBtn = primaryBtn,
        successPill = successPill,
        successLabel = successLabel,
        dangerPill = dangerPill,
        dangerLabel = dangerLabel,
        goldText = goldText,
    }
    return card
end

function studio:Repaint()
    local frame = self.frame
    if not frame then return end

    ApplyCardStyle(frame, COLORS.background, COLORS.borderStrong or COLORS.border)
    ApplyCardStyle(frame.header, COLORS.panel, COLORS.border)
    frame.headerAccent:SetColorTexture(unpack(COLORS.accent))
    frame.title:SetTextColor(unpack(COLORS.accent))
    frame.subtitle:SetTextColor(unpack(COLORS.muted))
    ApplyCardStyle(frame.closeButton, COLORS.panelRaised, COLORS.border)
    frame.closeLabel:SetTextColor(unpack(COLORS.muted))
    frame.presetHeading:SetTextColor(unpack(COLORS.accent))
    frame.colorsHeading:SetTextColor(unpack(COLORS.accent))

    local activePreset = Theme.activePreset
    for _, card in ipairs(self.presetCards) do
        local isSelected = card.preset.id == activePreset
        local borderColor = isSelected and card.preset.colors.accent or COLORS.border
        local bgColor = isSelected and COLORS.panelHover or COLORS.panelRaised
        card.normalBackgroundColor = bgColor
        card.normalBorderColor = borderColor
        card.hoverBorderColor = card.preset.colors.accent
        card.title:SetTextColor(unpack(isSelected and COLORS.text or COLORS.muted))
        ApplyCardStyle(card, bgColor, borderColor)
    end

    for _, hdr in ipairs(self.groupHeaders) do
        hdr.label:SetTextColor(unpack(COLORS.subtle or COLORS.muted))
        hdr.line:SetColorTexture(unpack(COLORS.border))
    end

    for _, row in ipairs(self.colorRows) do
        row.normalBackgroundColor = COLORS.panelRaised
        row.hoverBackgroundColor = COLORS.panelHover
        row.normalBorderColor = COLORS.border
        row.hoverBorderColor = COLORS.accent
        ApplyCardStyle(row, COLORS.panelRaised, COLORS.border)
        if row.RefreshColor then
            row.RefreshColor()
        end
        if row.hexLabel then
            row.hexLabel:SetTextColor(unpack(COLORS.subtle or COLORS.muted))
        end
        if row.swatchFrame then
            row.swatchFrame:SetBackdropBorderColor(unpack(COLORS.borderStrong or COLORS.border))
        end
    end

    local p = self.previewRefs
    if p.card then
        ApplyCardStyle(p.card, COLORS.panelRaised, COLORS.border)
        p.card.accentBar:SetColorTexture(unpack(COLORS.accent))
        p.card.title:SetTextColor(unpack(COLORS.text))
        ApplyCardStyle(p.liveBadge, COLORS.greenSoft, COLORS.green)
        if p.liveDot then p.liveDot:SetColorTexture(unpack(COLORS.green)) end
        p.liveText:SetTextColor(unpack(COLORS.green))
        p.primaryBtn.normalBackgroundColor = COLORS.accentSoft
        p.primaryBtn.normalBorderColor = COLORS.accent
        p.primaryBtn.hoverBorderColor = COLORS.accentHover
        p.primaryBtn.normalTextColor = COLORS.accent
        p.primaryBtn.hoverTextColor = COLORS.text
        ApplyCardStyle(p.primaryBtn, COLORS.accentSoft, COLORS.accent)
        p.primaryBtn.label:SetTextColor(unpack(COLORS.accent))
        ApplyCardStyle(p.successPill, COLORS.greenSoft, COLORS.green)
        p.successLabel:SetTextColor(unpack(COLORS.green))
        ApplyCardStyle(p.dangerPill, COLORS.dangerSoft, COLORS.danger)
        p.dangerLabel:SetTextColor(unpack(COLORS.danger))
        p.goldText:SetTextColor(unpack(COLORS.gold))
    end

    if frame.resetButton then
        frame.resetButton.normalBackgroundColor = COLORS.panelRaised
        frame.resetButton.hoverBackgroundColor = COLORS.dangerSoft
        frame.resetButton.normalBorderColor = COLORS.danger
        frame.resetButton.hoverBorderColor = COLORS.danger
        frame.resetButton.normalTextColor = COLORS.danger
        frame.resetButton.hoverTextColor = COLORS.text
        ApplyCardStyle(frame.resetButton, COLORS.panelRaised, COLORS.danger)
        frame.resetButton.label:SetTextColor(unpack(COLORS.danger))
    end
    if frame.reloadButton then
        frame.reloadButton.normalBackgroundColor = COLORS.accentSoft
        frame.reloadButton.hoverBackgroundColor = COLORS.panelHover
        frame.reloadButton.normalBorderColor = COLORS.accent
        frame.reloadButton.hoverBorderColor = COLORS.accentHover
        frame.reloadButton.normalTextColor = COLORS.accent
        frame.reloadButton.hoverTextColor = COLORS.text
        ApplyCardStyle(frame.reloadButton, COLORS.accentSoft, COLORS.accent)
        frame.reloadButton.label:SetTextColor(unpack(COLORS.accent))
    end
end

function studio:Create()
    if self.frame then
        return self.frame
    end

    local winWidth = 600
    local winHeight = 560
    local innerWidth = winWidth - 28

    local frame = UI:CreateBackdropFrame({
        name = WINDOW_NAME,
        parent = UIParent,
        width = winWidth,
        height = winHeight,
        point = { "CENTER" },
        backgroundColor = COLORS.background,
        borderColor = COLORS.borderStrong or COLORS.border,
        backdrop = { insets = false },
    })
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:SetToplevel(true)
    frame:Hide()
    table.insert(UISpecialFrames, WINDOW_NAME)
    self.frame = frame

    -- Header
    local header = UI:CreateBackdropFrame({
        parent = frame,
        height = 52,
        points = {
            { "TOPLEFT", frame, "TOPLEFT", 14, -14 },
            { "TOPRIGHT", frame, "TOPRIGHT", -14, -14 },
        },
        backgroundColor = COLORS.panel,
        borderColor = COLORS.border,
        backdrop = { insets = false },
    })
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() frame:StartMoving() end)
    header:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)
    frame.header = header

    local headerAccent = header:CreateTexture(nil, "ARTWORK")
    headerAccent:SetWidth(3)
    headerAccent:SetPoint("TOPLEFT", header, "TOPLEFT", 1, -8)
    headerAccent:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 1, 8)
    headerAccent:SetColorTexture(unpack(COLORS.accent))
    frame.headerAccent = headerAccent

    local closeButton = CreateFrame("Button", nil, header, "BackdropTemplate")
    closeButton:SetSize(28, 28)
    closeButton:SetPoint("RIGHT", header, "RIGHT", -10, 0)
    UI:ApplyBackdrop(closeButton, {
        background = COLORS.panelRaised,
        border = COLORS.border,
    })
    local closeLabel = UI:CreateFont(closeButton, "×", "GameFontNormalLarge",
        "CENTER", closeButton, "CENTER", 0, 0, COLORS.muted)
    closeButton:SetScript("OnEnter", function(btn)
        ApplyCardStyle(btn, COLORS.dangerSoft, COLORS.danger)
        closeLabel:SetTextColor(unpack(COLORS.danger))
    end)
    closeButton:SetScript("OnLeave", function(btn)
        ApplyCardStyle(btn, COLORS.panelRaised, COLORS.border)
        closeLabel:SetTextColor(unpack(COLORS.muted))
    end)
    closeButton:SetScript("OnClick", function() frame:Hide() end)
    frame.closeButton = closeButton
    frame.closeLabel = closeLabel

    local title = UI:CreateFont(header, "SKLib Theme Studio", "GameFontNormalLarge",
        "TOPLEFT", header, "TOPLEFT", 14, -9, COLORS.accent)
    title:SetPoint("RIGHT", closeButton, "LEFT", -10, 0)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    frame.title = title

    local subtitle = UI:CreateFont(header, "Warcraft dark-modern palettes  ·  Live sync for all Skarlex addons  ·  /sklib", "GameFontHighlightSmall",
        "BOTTOMLEFT", header, "BOTTOMLEFT", 14, 9, COLORS.muted)
    subtitle:SetPoint("RIGHT", closeButton, "LEFT", -10, 0)
    subtitle:SetJustifyH("LEFT")
    subtitle:SetWordWrap(false)
    frame.subtitle = subtitle

    -- Presets (4-across)
    local presetHeading = UI:CreateFont(frame, "WARCRAFT PRESETS", "GameFontNormalSmall",
        "TOPLEFT", header, "BOTTOMLEFT", 2, -14, COLORS.accent)
    frame.presetHeading = presetHeading

    local presets = Theme:GetPresetList()
    local cardGap = 8
    local cardWidth = (innerWidth - cardGap * 3) / 4
    self.presetCards = {}
    for i, preset in ipairs(presets) do
        local xOff = (i - 1) * (cardWidth + cardGap)
        self.presetCards[i] = CreatePresetCard(frame, preset, cardWidth, 14 + xOff, -102)
    end

    -- Live preview card
    local previewCard = CreatePreviewCard(frame, innerWidth, self.presetCards[1])

    -- Grouped scrollable color editor
    local colorsHeading = UI:CreateFont(frame, "CUSTOMIZE COLORS", "GameFontNormalSmall",
        "TOPLEFT", previewCard, "BOTTOMLEFT", 2, -14, COLORS.accent)
    frame.colorsHeading = colorsHeading

    local scroll = CreateFrame("ScrollFrame", "SKLibThemeStudioScroll", frame)
    scroll:SetPoint("TOPLEFT", colorsHeading, "BOTTOMLEFT", -2, -8)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -24, 54)

    local content = CreateFrame("Frame", nil, scroll)
    scroll:SetScrollChild(content)
    local contentWidth = innerWidth - 14
    content:SetWidth(contentWidth)

    self.colorRows = {}
    self.groupHeaders = {}
    local y = 0
    local rowHeight = 36
    local rowGap = 4

    for _, group in ipairs(Theme.editableGroups) do
        local gLabel = UI:CreateFont(content, group.title, "GameFontHighlightSmall",
            "TOPLEFT", content, "TOPLEFT", 2, -(y + 6), COLORS.subtle or COLORS.muted)
        local gLine = content:CreateTexture(nil, "ARTWORK")
        gLine:SetHeight(1)
        gLine:SetPoint("LEFT", gLabel, "RIGHT", 8, 0)
        gLine:SetPoint("RIGHT", content, "RIGHT", 0, 0)
        gLine:SetColorTexture(unpack(COLORS.border))
        self.groupHeaders[#self.groupHeaders + 1] = { label = gLabel, line = gLine }
        y = y + 24

        for _, entry in ipairs(group.keys) do
            local key = entry.key
            local row = UI:ColorPickerRowBuilder({
                parent = content,
                width = contentWidth,
                height = rowHeight,
                label = entry.label,
                point = { "TOPLEFT", content, "TOPLEFT", 0, -y },
                showHex = true,
                getColor = function()
                    return COLORS[key]
                end,
                onColorChanged = function(r, g, b)
                    SKLib:SetThemeColor(key, r, g, b)
                end,
            })
            self.colorRows[#self.colorRows + 1] = row
            y = y + rowHeight + rowGap
        end
        y = y + 6
    end
    content:SetHeight(math_max(y, 1))

    UI:ScrollbarBuilder({
        scrollFrame = scroll,
        parent = frame,
    })

    -- Footer
    local resetButton = UI:ButtonBuilder({
        parent = frame,
        width = 128,
        height = 30,
        point = { "BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 14 },
        text = "Reset preset",
        fontTemplate = "GameFontNormalSmall",
        background = COLORS.panelRaised,
        hoverBackground = COLORS.dangerSoft,
        border = COLORS.danger,
        hoverBorder = COLORS.danger,
        textColor = COLORS.danger,
        hoverTextColor = COLORS.text,
        onClickScript = function()
            SKLib:ResetThemeColors()
        end,
    })
    frame.resetButton = resetButton

    local reloadButton = UI:ButtonBuilder({
        parent = frame,
        width = 128,
        height = 30,
        point = { "BOTTOMRIGHT", frame, "BOTTOMRIGHT", -14, 14 },
        text = "Reload UI",
        fontTemplate = "GameFontNormalSmall",
        background = COLORS.accentSoft,
        hoverBackground = COLORS.panelHover,
        border = COLORS.accent,
        hoverBorder = COLORS.accentHover,
        textColor = COLORS.accent,
        hoverTextColor = COLORS.text,
        onClickScript = function()
            ReloadUI()
        end,
    })
    frame.reloadButton = reloadButton

    local footerNote = UI:CreateFont(frame, "Live-synced across all Skarlex addons  ·  Saved in SKLibDB", "GameFontHighlightSmall",
        "LEFT", resetButton, "RIGHT", 12, 0, COLORS.subtle or COLORS.muted)
    footerNote:SetPoint("RIGHT", reloadButton, "LEFT", -12, 0)
    footerNote:SetJustifyH("CENTER")
    footerNote:SetWordWrap(false)

    SKLib:RegisterThemeCallback("SKLibThemeStudio", function()
        studio:Repaint()
    end)

    self:Repaint()
    return frame
end

function studio:Toggle()
    local frame = self:Create()
    if frame:IsShown() then
        frame:Hide()
    else
        self:Repaint()
        frame:Show()
    end
end

SLASH_SKLIB1 = "/sklib"
SlashCmdList.SKLIB = function()
    studio:Toggle()
end
