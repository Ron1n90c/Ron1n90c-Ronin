-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- Ronin 4.5: ONE version for every level on WoW: Forever, chosen by GSE itself ("All levels (auto)").
-- Pilot 4.4.5-beta1 (Forever Druid) tested in game by Ron1n and players on 3 Dec 2026; 4.5 extends it to every
-- WoW: Forever sequence.
-- GSE evaluates an If block when it compiles a sequence - always OUT OF COMBAT (its out-of-combat queue, about 7 s
-- after the event) and again on level up, new spells, talent changes and login. So the If below picks the steps by what
-- the character IS and KNOWS (level, stance, form). Nothing is decided in combat: that stays with Blizzard's macro
-- conditionals. The branches are exactly the level versions (1-10, 10-40, 40-60), so every Ronin check of those
-- versions still covers them. Since 5.7 GSE gets only the auto version (Ronin.TrimVersions); the level steps stay here for the checks.
local _, Ronin = ...

Ronin.AUTO_LABEL = "All levels (auto)"

-- A range whose stance or form you have not learned yet (WoW: Forever quests) stays on the range before it.
-- key -> { [version index] = spell ID that version needs }
local GATE = {
    RoninForever_Warrior         = { [2] = 71, [3] = 71 },     -- Defensive Stance (quest at 10)
    RoninForever_Warrior_AoE     = { [2] = 71, [3] = 71 },
    RoninFDPS_Warrior_Fury       = { [3] = 2458 },              -- Berserker Stance (quest at 30)
    RoninFDPS_Warrior_Fury_AoE   = { [3] = 2458 },
    -- 4.5.2: a 40-60 range built on its talent tree's key talent waits for that talent (no talent = 10-40 steps)
    RoninFDPS_Rogue_Assassin     = { [3] = 399956 },            -- Mutilate
    RoninFDPS_Rogue_Subtlety     = { [3] = 16511 },             -- Hemorrhage
    RoninFDPS_Priest             = { [3] = 15407 },             -- Mind Flay
    RoninFDPS_Mage_Arcane        = { [3] = 400574 },            -- Arcane Blast
    -- 5.6: the PvP macros have two ranges: 10-40 and 40-60
    RoninFPVP_Warrior_Fury       = { [2] = 2458 },
    RoninFPVP_Rogue_Assassin     = { [2] = 399956 },
    RoninFPVP_Rogue_Subtlety     = { [2] = 16511 },
    RoninFPVP_Priest_Shadow      = { [2] = 15407 },
    RoninFPVP_Mage_Arcane        = { [2] = 400574 },
    RoninFPVP_Druid_Cat          = { [2] = 768 },               -- Cat Form
}

-- Proven in the pilot (keep exactly): the druid forms decide, not the level.
Ronin.AUTO = {
    RoninForever_Druid     = { { "IsPlayerSpell(9634)", 3 }, { "IsPlayerSpell(5487)", 2 }, { nil, 1 } },  -- Dire Bear, Bear
    RoninForever_Druid_AoE = { { "IsPlayerSpell(9634)", 3 }, { "IsPlayerSpell(5487)", 2 }, { nil, 1 } },
    RoninFDPS_Druid_Cat    = { { "IsPlayerSpell(768) and UnitLevel('player') >= 40", 3 }, { "IsPlayerSpell(768)", 2 }, { nil, 1 } },
}

local function Copy(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = Copy(v) end
    return c
end

-- the lowest level of a "Level 10-40" label, or nil
local function LowLevel(v)
    return type(v) == "table" and tonumber(tostring(v.Label or ""):match("^Level%s+(%d+)%s*%-%s*%d+")) or nil
end

-- the If list for a sequence whose versions are all level ranges: highest range first, the lowest one has no condition
function Ronin.AutoList(key, seq)
    if Ronin.AUTO[key] then return Ronin.AUTO[key] end
    if type(key) ~= "string" or not key:find("^RoninF") then return nil end
    if type(seq) ~= "table" or type(seq.Versions) ~= "table" then return nil end
    local ranges = {}
    for i, v in pairs(seq.Versions) do
        if type(i) == "number" and not (type(v) == "table" and v.Auto) then
            local lo = LowLevel(v)
            if not lo then return nil end                      -- not a level sequence: no auto version
            ranges[#ranges + 1] = { i = i, lo = lo }
        end
    end
    if #ranges < 2 then return nil end
    table.sort(ranges, function(a, b) return a.lo > b.lo end)
    local gate, list = GATE[key] or {}, {}
    for n, r in ipairs(ranges) do
        if n == #ranges then
            list[#list + 1] = { nil, r.i }
        else
            local cond = "UnitLevel('player') >= " .. r.lo
            if gate[r.i] then cond = cond .. " and IsPlayerSpell(" .. gate[r.i] .. ")" end
            list[#list + 1] = { cond, r.i }
        end
    end
    return list
end

-- the If chain: If(c1) then v[a] else If(c2) then v[b] else v[c]
local function Chain(seq, list, n)
    local entry = list[n]
    local src = seq.Versions[entry[2]]
    local body = Copy(src and src.Actions or {})
    if not entry[1] or n == #list then return body end
    return { { Type = "If", Variable = entry[1], [1] = body, [2] = Chain(seq, list, n + 1) } }
end

-- adds the auto version (once) to every WoW: Forever level sequence in seqs; returns how many were added
function Ronin.AddAutoVersions(seqs)
    local added = 0
    if type(seqs) ~= "table" then return 0 end
    for key, seq in pairs(seqs) do
        local list = Ronin.AutoList(key, seq)
        if list and type(seq) == "table" and type(seq.Versions) == "table" then
            local has
            for _, v in pairs(seq.Versions) do if type(v) == "table" and v.Auto then has = true end end
            if not has then
                local first = seq.Versions[1] or {}
                seq.Versions[#seq.Versions + 1] = {
                    Label = Ronin.AUTO_LABEL, Auto = true,
                    Actions = Chain(seq, list, 1),
                    InbuiltVariables = Copy(first.InbuiltVariables),
                }
                -- 4.5: the shipped Default is the auto version, so it is right for every class GSE keeps on the account
                -- (GSE stores sequences per class for the whole account; another class's login no longer has to fix it)
                if type(seq.MetaData) == "table" then seq.MetaData.Default = #seq.Versions end
                added = added + 1
            end
        end
    end
    return added
end

-- 5.7 (Ron1n, 25 Dec 2026: "quality, not quantity"): what GSE gets.
-- WoW: Forever = ONE version, "All levels (auto)"; its If blocks hold the steps of every level.
-- Retail = Mythic+, Raid and Delve. An old Default that pointed to a version that is gone cannot stay: Update writes the
-- whole macro new, with the Default of this package.
Ronin.LEVELS = Ronin.LEVELS or {}
local KEEP = { ["Mythic+"] = true, ["Mythic"] = true, ["Raid"] = true, ["Delve"] = true }
function Ronin.TrimVersions(seqs)
    local gone = 0
    for key, seq in pairs(type(seqs) == "table" and seqs or {}) do
        if type(seq) == "table" and type(seq.Versions) == "table" and not Ronin.LEVELS[key] then
            local all, auto, new, map = seq.Versions, nil, {}, {}
            for _, v in ipairs(all) do if type(v) == "table" and v.Auto then auto = v end end
            for i, v in ipairs(all) do
                if (auto and v == auto) or (not auto and KEEP[v.Label]) then
                    if v.Label == "Mythic" then v.Label = "Mythic+" end                -- the tank macros said Mythic for the same thing
                    new[#new + 1] = v; map[i] = #new
                end
            end
            if #new > 0 and #new < #all then
                Ronin.LEVELS[key] = all
                gone = gone + #all - #new
                seq.Versions = new
                for k, v in pairs(type(seq.MetaData) == "table" and seq.MetaData or {}) do
                    if type(v) == "number" and (k == "Default" or k == "MythicPlus" or k == "Heroic" or k == "Dungeon" or k == "Timewalking"
                        or k == "Mythic" or k == "PVP" or k == "Raid" or k == "Scenario" or k == "Arena" or k == "Party") then
                        seq.MetaData[k] = map[v] or 1
                    end
                end
            end
        end
    end
    return gone
end
-- every version of a macro, also the level steps that live inside the auto version
function Ronin.AllVersions(key)
    local seq = Ronin.Sequences and Ronin.Sequences[key]
    return Ronin.LEVELS[key] or (type(seq) == "table" and seq.Versions) or {}
end
