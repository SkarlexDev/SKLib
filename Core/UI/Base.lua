local SKLib = assert(_G.SKLib, "SKLib must load before its UI builders")
local UI = SKLib.UI or {}
SKLib.UI = UI

local COLORS = SKLib.Theme.colors
local WHITE_TEXTURE = "Interface\\Buttons\\WHITE8X8"
local DEFAULT_INSETS = { left = 1, right = 1, top = 1, bottom = 1 }
UI.DEFAULT_INSETS = DEFAULT_INSETS

-- Cache frequently used globals for the UI builder path
local math_floor = math.floor
local tostring = tostring
local unpack = unpack or table.unpack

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

    if widget.ClearAllPoints then
        widget:ClearAllPoints()
    end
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