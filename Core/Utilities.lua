local SKLib = assert(_G.SKLib, "SKLib must load before its utilities")
local Util = SKLib.Util or {}
SKLib.Util = Util

local DEFAULT_NUMBER_UNITS = {
    { threshold = 1e9, suffix = "B", format = "%.2f" },
    { threshold = 1e6, suffix = "M", format = "%.2f" },
    { threshold = 1e3, suffix = "K", format = "%.0f" },
}

function Util.ColorText(color, text)
    return "|cn" .. color .. ":" .. text .. "|r"
end

function Util.FormatNumber(value, units)
    local number = tonumber(value)
    if not number then
        return value
    end

    for _, unit in ipairs(units or DEFAULT_NUMBER_UNITS) do
        if number >= unit.threshold then
            return string.format(unit.format .. unit.suffix, number / unit.threshold)
        end
    end
    return tostring(number)
end

function Util.FormatGoldAmount(text, units)
    local rawNumber = text:match("(%d[%d,]*%d)")
    if not rawNumber then
        return text
    end

    local normalizedNumber = rawNumber:gsub(",", "")
    local number = tonumber(normalizedNumber)
    if not number then
        return text
    end

    return text:gsub(rawNumber, Util.FormatNumber(number, units))
end

function Util.FormatMoney(value)
    if type(GetMoneyString) == "function" then
        local formatted = GetMoneyString(value, true)
        if formatted then
            return formatted
        end
    end

    return ("%dg %02ds %02dc"):format(
        math.floor(value / 10000),
        math.floor(value / 100) % 100,
        value % 100)
end
