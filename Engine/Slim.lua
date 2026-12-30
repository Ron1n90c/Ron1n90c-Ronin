-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- Every macro of every class comes with Ronin. Only yours stay in memory: a Paladin does not carry the steps of twelve other classes and of another game.
local _, Ronin = ...
function Ronin.Slim(packs)
    local tag = type(UnitClass) == "function" and select(2, UnitClass("player")) or nil
    if type(tag) ~= "string" then return 0 end                                   -- not sure who you are: keep everything
    local retail = WOW_PROJECT_ID and WOW_PROJECT_MAINLINE and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
    if retail == nil then retail = (tonumber((select(4, GetBuildInfo()))) or 0) >= 100000 end
    local keep, any = {}, false
    if retail then
        if type(GetSpecializationInfoByID) ~= "function" then return 0 end
        for _, p in pairs(packs) do if (p.world or p.key) == "retail" then for _, g in ipairs(p.groups or {}) do
            local ok, _, _, _, _, _, class = pcall(GetSpecializationInfoByID, g.specID or 0)
            if ok and class == tag then any = true; for _, k in ipairs(g.seqs) do keep[k] = true end end
        end end end
    else
        local word = tag == "DEATHKNIGHT" and "DeathKnight" or tag:sub(1, 1) .. tag:sub(2):lower()
        for k in pairs(Ronin.Sequences) do if k:find("^RoninF") and k:find("_" .. word, 1, true) then keep[k] = true; any = true end end
    end
    if not any then return 0 end
    local n = 0
    for k, s in pairs(Ronin.Sequences) do
        if not keep[k] then s.Versions = {}; n = n + 1; if Ronin.Meta then Ronin.Meta[k] = nil end; if Ronin.LAYOUTS then Ronin.LAYOUTS[k] = nil end; if Ronin.RHYTHM then Ronin.RHYTHM[k] = nil end end
    end
    return n
end
