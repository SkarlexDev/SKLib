local SKLib = assert(_G.SKLib, "SKLib must load before its utilities")
local Util = SKLib.Util or {}
SKLib.Util = Util

local math_floor = math.floor
local math_max = math.max
local math_min = math.min
local string_format = string.format
local tonumber = tonumber
local tostring = tostring
local ipairs = ipairs
local pairs = pairs
local type = type

local DEFAULT_NUMBER_UNITS = {
    { threshold = 1e9, suffix = "B", format = "%.2f" },
    { threshold = 1e6, suffix = "M", format = "%.2f" },
    { threshold = 1e3, suffix = "K", format = "%.0f" },
}

function Util.Clamp(value, minValue, maxValue)
    return math_max(minValue, math_min(maxValue, value))
end

function Util.RGBToHex(r, g, b)
    local cr = math_floor(Util.Clamp(r or 1, 0, 1) * 255 + 0.5)
    local cg = math_floor(Util.Clamp(g or 1, 0, 1) * 255 + 0.5)
    local cb = math_floor(Util.Clamp(b or 1, 0, 1) * 255 + 0.5)
    return string_format("%02x%02x%02x", cr, cg, cb)
end

function Util.ColorHex(hex, text)
    if not hex or hex == "" then
        return tostring(text or "")
    end
    return "|cff" .. hex .. tostring(text or "") .. "|r"
end

function Util.ColorText(color, text)
    return "|cn" .. color .. ":" .. tostring(text or "") .. "|r"
end

function Util.DeepCopy(source)
    if type(source) ~= "table" then
        return source
    end
    local copy = {}
    for k, v in pairs(source) do
        copy[k] = type(v) == "table" and Util.DeepCopy(v) or v
    end
    return copy
end

function Util.FormatNumber(value, units)
    local number = tonumber(value)
    if not number then
        return value
    end

    for _, unit in ipairs(units or DEFAULT_NUMBER_UNITS) do
        if number >= unit.threshold then
            return string_format(unit.format .. unit.suffix, number / unit.threshold)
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

    return string_format("%dg %02ds %02dc",
        math_floor(value / 10000),
        math_floor(value / 100) % 100,
        value % 100)
end
