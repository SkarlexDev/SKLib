local SKLib = assert(_G.SKLib, "SKLib must load before its support module")
local Support = SKLib.Support or {}
SKLib.Support = Support

local unpack = unpack or table.unpack
local COLORS = SKLib.Theme.colors
local WHITE_TEXTURE = "Interface\\Buttons\\WHITE8x8"

-- Shared Discord invite for every Skarlex addon.
Support.discordURL = "https://discord.gg/bPewYaEgnV"

local POPUP_PREFIX = "SKLIB_DISCORD_INVITE_"

-- Registers (once) a StaticPopup that shows the invite link in a copyable edit box.
-- Returns the dialog ID so callers can use StaticPopup_Show.
function Support:RegisterDiscordPopup(dialogID, addonTitle)
    dialogID = dialogID or (POPUP_PREFIX .. (addonTitle or "ADDON"))
    if StaticPopupDialogs[dialogID] then
        return dialogID
    end

    local title = addonTitle or "this addon"
    StaticPopupDialogs[dialogID] = {
        text = ("Join the %s Discord community. Press Ctrl+C to copy the invite link."):format(title),
        button1 = CLOSE,
        hasEditBox = true,
        editBoxWidth = 260,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
        OnShow = function(dialog, url)
            local editBox = dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox
            if not editBox then return end
            editBox:SetText(url or Support.discordURL)
            editBox:SetAutoFocus(true)
            editBox:HighlightText()
        end,
        OnHide = function(dialog)
            local editBox = dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox
            if not editBox then return end
            editBox:SetText("")
            editBox:ClearFocus()
        end,
    }
    return dialogID
end

-- Shows the copyable Discord invite popup for a given addon.
function Support:ShowDiscordPopup(addonTitle, dialogID)
    dialogID = self:RegisterDiscordPopup(dialogID, addonTitle)
    StaticPopup_Show(dialogID, nil, nil, self.discordURL)
end

-- Builds a small accent-styled button used inside support cards.
local function CreateDiscordButton(parent, labelText, onClick, width, height)
    local button = SKLib.UI:ButtonBuilder({
        parent = parent,
        width = width or 160,
        height = height or 34,
        text = labelText or "Join Discord",
        background = COLORS.panelRaised,
        hoverBackground = COLORS.panelHover,
        border = COLORS.border,
        hoverBorder = COLORS.accent,
        onClickScript = onClick,
    })
    return button
end

-- Reusable support card: icon + title + description + "Join Discord" button.
-- params: parent, width, height, addonTitle, description, icon, point, x, y,
--         dialogID, buttonWidth, buttonHeight, buttonLabel
function Support:CreateCard(params)
    params = params or {}
    local parent = assert(params.parent, "SKLib.Support:CreateCard requires a parent")
    local width = params.width or 360
    local height = params.height or 190
    local addonTitle = params.addonTitle or "addon"
    local dialogID = params.dialogID

    local card = SKLib.UI:FrameBuilder({
        parent = parent,
        width = width,
        height = height,
        point = params.point or { "TOPLEFT", parent, "TOPLEFT", params.x or 0, params.y or 0 },
        background = params.background or COLORS.panel,
        border = params.border or COLORS.border,
    })

    local iconSize = params.iconSize or 48
    local icon = card:CreateTexture(nil, "ARTWORK")
    icon:SetSize(iconSize, iconSize)
    icon:SetPoint("TOPLEFT", card, "TOPLEFT", 20, -22)
    icon:SetTexture(params.icon or "Interface\\Icons\\INV_Misc_GroupLooking")

    local title = SKLib.UI:CreateFont(card, "Join our Discord", "GameFontNormalLarge",
        "TOPLEFT", icon, "TOPRIGHT", 14, -2, COLORS.text)
    title:SetText(params.title or "Join our Discord")

    local descriptionText = params.description
        or "Get help with the addon, report problems, and talk with other players."
    local description = SKLib.UI:CreateFont(card, descriptionText, "GameFontHighlight",
        "TOPLEFT", title, "BOTTOMLEFT", 0, -6, COLORS.muted)
    description:SetWidth(math.max(width - 68, 1))
    description:SetJustifyH("LEFT")
    description:SetWordWrap(true)

    local button = CreateDiscordButton(card, params.buttonLabel or "Join Discord", function()
        Support:ShowDiscordPopup(addonTitle, dialogID)
    end, params.buttonWidth or 160, params.buttonHeight or 34)
    button:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 20, 18)

    -- Expose parts for callers that need to resize or re-theme.
    card.icon = icon
    card.title = title
    card.description = description
    card.button = button
    card.SetWidthResize = function(w)
        card:SetWidth(w)
        description:SetWidth(math.max(w - 68, 1))
    end
    return card
end

-- Reusable support section with a heading, description, and a button.
-- Matches the layout used by InventoryCleanupAssistant's UI:CreateDiscordSupport.
-- params: parent, anchor, addonTitle, dialogID, heading, description, buttonLabel,
--         headingColor, descriptionColor, gap
function Support:CreateSection(params)
    params = params or {}
    local parent = assert(params.parent, "SKLib.Support:CreateSection requires a parent")
    local anchor = params.anchor or parent
    local addonTitle = params.addonTitle or "addon"
    local headingText = params.heading or "Support"
    local gap = params.gap or 18

    local heading = SKLib.UI:CreateFont(parent, headingText, "GameFontNormal",
        "TOPLEFT", anchor, "BOTTOMLEFT", 0, -gap, params.headingColor or COLORS.accent)

    local description = SKLib.UI:CreateFont(parent,
        params.description or "Need help, found an issue, or want to share feedback? Join the community on Discord.",
        "GameFontHighlightSmall", "TOPLEFT", heading, "BOTTOMLEFT", 0, -8,
        params.descriptionColor or COLORS.muted)
    description:SetWidth(params.width or 430)
    description:SetJustifyH("LEFT")
    description:SetWordWrap(true)

    local button = CreateDiscordButton(parent, params.buttonLabel or "Join Discord", function()
        Support:ShowDiscordPopup(addonTitle, params.dialogID)
    end, params.buttonWidth or 160, params.buttonHeight or 30)
    button:SetPoint("TOPLEFT", description, "BOTTOMLEFT", 0, -14)

    return heading, description, button
end

-- Returns a small support status line describing where to report issues.
function Support:GetStatusText()
    return ("Support & Discord: %s"):format(self.discordURL)
end
