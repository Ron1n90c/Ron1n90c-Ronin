-- Ronin 4.7.1: the GSE structure of each version, chosen by Ronin Simulation (x/structsim: every structure is played in
-- the exact click order GSE's own compiler makes, under the press model measured in real combat logs).
-- Up to 4.7.0 every version was ONE Loop with StepFunction "Priority". Now a version can be:
--   Sequential / ReversePriority : the same loop, another step function;
--   RepeatPriority                : Loop Sequential { Repeat(step k, Interval N), Loop Priority(the other steps) }:
--                                   step k comes every N+1 clicks, the rest walk 1 | 1 2 | 1 2 3 ... as before.
-- The steps themselves do not change. Ronin.LAYOUTS below is written by the build (ui/build_beta.py) from
-- x/structsim/layouts.json: { [sequence] = { [version label] = { fn, k, interval } } }.
local _, Ronin = ...

local function Copy(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = Copy(v) end
    return c
end

function Ronin.ApplyLayouts(seqs)
    local n = 0
    for name, byLabel in pairs(Ronin.LAYOUTS or {}) do
        local s = seqs and seqs[name]
        if type(s) == "table" and type(s.Versions) == "table" then
            for _, v in pairs(s.Versions) do
                local L = type(v) == "table" and byLabel[v.Label]
                local loop = L and type(v.Actions) == "table" and v.Actions[1]
                if loop and loop.Type == "Loop" and loop.StepFunction == "Priority" then
                    if L.fn == "Sequential" or L.fn == "ReversePriority" then
                        loop.StepFunction = L.fn
                        n = n + 1
                    elseif L.fn == "RepeatPriority" and type(loop[L.k]) == "table" then
                        local rep = Copy(loop[L.k])
                        rep.Type = "Repeat"; rep.Interval = L.interval
                        local inner = { Type = "Loop", StepFunction = "Priority", Repeat = "1" }
                        local i = 1
                        while loop[i] do
                            if i ~= L.k then inner[#inner + 1] = loop[i] end
                            i = i + 1
                        end
                        v.Actions[1] = { Type = "Loop", StepFunction = "Sequential", Repeat = "1", rep, inner }
                        n = n + 1
                    end
                end
            end
        end
    end
    return n
end

Ronin.LAYOUTS = {
    ["RoninDH_Vengeance_Annihil"] = { ["Beginner"] = { fn = "RepeatPriority", k = 5, interval = 3 } },
    ["RoninDPS_Aff_Hellcaller"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 3 } },
    ["RoninDPS_Aff_SoulHarvester"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 6, interval = 3 } },
    ["RoninDPS_Arc_Sunfury"] = { ["Mythic+"] = { fn = "Sequential" }, ["Raid"] = { fn = "Sequential" }, ["Delve"] = { fn = "Sequential" }, ["Beginner"] = { fn = "Sequential" } },
    ["RoninDPS_Arms_Colossus"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 3 } },
    ["RoninDPS_Arms_Slayer"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 2 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 2 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 2 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 2 } },
    ["RoninDPS_Arms_Slayer_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 6, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 5, interval = 3 } },
    ["RoninDPS_Balance_Elune"] = { ["Mythic+"] = { fn = "Sequential" }, ["Raid"] = { fn = "Sequential" } },
    ["RoninDPS_Balance_Keeper"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 6, interval = 2 }, ["Beginner"] = { fn = "RepeatPriority", k = 6, interval = 2 } },
    ["RoninDPS_DH_Dev_Annih_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 1 } },
    ["RoninDPS_DH_Dev_VScar_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Delve"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Beginner"] = { fn = "RepeatPriority", k = 2, interval = 2 } },
    ["RoninDPS_DH_Hav_Aldr_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 2, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 2, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 2, interval = 3 } },
    ["RoninDPS_DH_Hav_Fel_AoE"] = { ["Mythic+"] = { fn = "ReversePriority" }, ["Raid"] = { fn = "ReversePriority" }, ["Beginner"] = { fn = "ReversePriority" } },
    ["RoninDPS_DH_Havoc_Aldrachi"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 1 } },
    ["RoninDPS_DH_Havoc_FelScarred"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 1 } },
    ["RoninDPS_DK_Frost_Dbr_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 3 } },
    ["RoninDPS_DK_Frost_Deathbr"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 6, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 6, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 7, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 6, interval = 3 } },
    ["RoninDPS_DK_Frost_Rider"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 3 } },
    ["RoninDPS_DK_Frost_Rider_AoE"] = { ["Raid"] = { fn = "ReversePriority" }, ["Delve"] = { fn = "ReversePriority" } },
    ["RoninDPS_DK_Unh_Rider_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 5, interval = 2 }, ["Raid"] = { fn = "RepeatPriority", k = 5, interval = 2 }, ["Delve"] = { fn = "RepeatPriority", k = 6, interval = 2 } },
    ["RoninDPS_DK_Unh_Sanlayn_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 6, interval = 3 } },
    ["RoninDPS_DK_Unholy_Sanlayn"] = { ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 3 } },
    ["RoninDPS_Demo_Diab_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 3, interval = 3 } },
    ["RoninDPS_Demo_Diabolist"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 1 } },
    ["RoninDPS_Demo_SoulH_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 3, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 2, interval = 1 } },
    ["RoninDPS_Demo_SoulHarvester"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 3, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 2, interval = 3 } },
    ["RoninDPS_Destro_Diab_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 1 } },
    ["RoninDPS_Destro_Hell_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 6, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 6, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 7, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 6, interval = 3 } },
    ["RoninDPS_Destro_Hellcaller"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 2 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 2 } },
    ["RoninDPS_Ele_Storm_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 6, interval = 2 } },
    ["RoninDPS_Enh_Storm_AoE"] = { ["Mythic+"] = { fn = "ReversePriority" }, ["Beginner"] = { fn = "ReversePriority" } },
    ["RoninDPS_Enh_Totemic_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 5, interval = 2 }, ["Raid"] = { fn = "RepeatPriority", k = 5, interval = 2 }, ["Delve"] = { fn = "RepeatPriority", k = 6, interval = 2 }, ["Beginner"] = { fn = "RepeatPriority", k = 5, interval = 2 } },
    ["RoninDPS_Feral_Claw"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 3 } },
    ["RoninDPS_Feral_Claw_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 6, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 6, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 7, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 6, interval = 1 } },
    ["RoninDPS_Feral_Wild_AoE"] = { ["Mythic+"] = { fn = "Sequential" }, ["Raid"] = { fn = "Sequential" }, ["Delve"] = { fn = "Sequential" }, ["Beginner"] = { fn = "Sequential" } },
    ["RoninDPS_Feral_Wildstalker"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 3 } },
    ["RoninDPS_Fire_Frostfire"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 6, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 6, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 7, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 6, interval = 1 } },
    ["RoninDPS_Fire_Sun_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Delve"] = { fn = "RepeatPriority", k = 3, interval = 2 } },
    ["RoninDPS_Fire_Sunfury"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 1 } },
    ["RoninDPS_Frost_FF_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 6, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 5, interval = 3 } },
    ["RoninDPS_Frost_Frostfire"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 3 } },
    ["RoninDPS_Frost_Spell_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 5, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 5, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 6, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 5, interval = 1 } },
    ["RoninDPS_Frost_Spellslinger"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 5, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 5, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 6, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 5, interval = 1 } },
    ["RoninDPS_Fury_Slayer"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 3 }, ["Beginner"] = { fn = "RepeatPriority", k = 4, interval = 3 } },
    ["RoninDPS_Fury_Slayer_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Beginner"] = { fn = "RepeatPriority", k = 2, interval = 2 } },
    ["RoninDPS_Fury_Thane"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 6, interval = 3 }, ["Raid"] = { fn = "RepeatPriority", k = 6, interval = 3 }, ["Delve"] = { fn = "RepeatPriority", k = 7, interval = 3 } },
    ["RoninDPS_MM_Sentinel"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Delve"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Beginner"] = { fn = "RepeatPriority", k = 2, interval = 2 } },
    ["RoninDPS_MM_Sentinel_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 4, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 5, interval = 1 } },
    ["RoninDPS_Monk_WW_Cond_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 2 }, ["Beginner"] = { fn = "RepeatPriority", k = 2, interval = 2 } },
    ["RoninDPS_Monk_WW_Conduit"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 3, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 2, interval = 1 } },
    ["RoninDPS_Monk_WW_SPan_AoE"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 1, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 1, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 1, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 1, interval = 1 } },
    ["RoninDPS_Monk_WW_ShadoPan"] = { ["Mythic+"] = { fn = "RepeatPriority", k = 3, interval = 1 }, ["Raid"] = { fn = "RepeatPriority", k = 3, interval = 1 }, ["Delve"] = { fn = "RepeatPriority", k = 3, interval = 1 }, ["Beginner"] = { fn = "RepeatPriority", k = 2, interval = 1 } },
    ["RoninFDPS_Druid_Cat"] = { ["Level 10-40"] = { fn = "RepeatPriority", k = 2, interval = 1 }, ["Level 40-60"] = { fn = "RepeatPriority", k = 2, interval = 1 } },
    ["RoninFDPS_Hunter"] = { ["Level 40-60"] = { fn = "RepeatPriority", k = 3, interval = 3 } },
    ["RoninFDPS_Hunter_MM"] = { ["Level 10-40"] = { fn = "RepeatPriority", k = 3, interval = 3 } },
    ["RoninFDPS_Mage_Arcane"] = { ["Level 1-10"] = { fn = "RepeatPriority", k = 1, interval = 3 } },
    ["RoninFDPS_Paladin_Ret"] = { ["Level 40-60"] = { fn = "ReversePriority" } },
    ["RoninFDPS_Paladin_Ret_AoE"] = { ["Level 40-60"] = { fn = "RepeatPriority", k = 3, interval = 1 } },
    ["RoninFDPS_Shaman_Enh"] = { ["Level 1-10"] = { fn = "ReversePriority" } },
    ["RoninFDPS_Shaman_Enh_AoE"] = { ["Level 1-10"] = { fn = "ReversePriority" } },
    ["RoninFDPS_Warrior_AoE"] = { ["Level 10-40"] = { fn = "RepeatPriority", k = 2, interval = 1 } },
    ["RoninForever_Druid"] = { ["Level 40-60"] = { fn = "RepeatPriority", k = 5, interval = 1 } },
    ["RoninForever_Paladin"] = { ["Level 40-60"] = { fn = "RepeatPriority", k = 4, interval = 1 } },
    ["RoninForever_Paladin_AoE"] = { ["Level 40-60"] = { fn = "RepeatPriority", k = 5, interval = 1 } },
    ["RoninForever_Warrior"] = { ["Level 10-40"] = { fn = "RepeatPriority", k = 6, interval = 1 }, ["Level 40-60"] = { fn = "RepeatPriority", k = 1, interval = 1 } },
    ["RoninForever_Warrior_AoE"] = { ["Level 10-40"] = { fn = "RepeatPriority", k = 1, interval = 1 } },
}
