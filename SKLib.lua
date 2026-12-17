local addonName = ...


local SKLib = _G.SKLib or {}

SKLib.name = addonName
SKLib.apiVersion = 1
-- 110200 = original WoW interface scheme, 120000+ = modern versioned interface scheme
SKLib.interface = select(4, GetBuildInfo())
SKLib.isLegacyInterface = tonumber(SKLib.interface) < 120000

_G.SKLib = SKLib
