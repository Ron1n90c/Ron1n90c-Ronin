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

-- 5.7.2 (28 Dec 2026, a level 60 Rogue: "Mutilate never comes"): on WoW: Forever only the HIGHEST rank of a spell counts as known. The ID of
-- rank 1 is gone as soon as rank 2 is learned, so the gate has to ask for every rank (tools/forever_levels.py keeps this list).
local RANKS = {
    [399956] = { 1241582, 1241584 },                            -- Mutilate 40, 50, 60
    [15407]  = { 17311, 17312, 17313, 17314, 18807 },           -- Mind Flay 20, 28, 36, 44, 52, 60
    [23922]  = { 23923, 23924, 23925 },                         -- Shield Slam 40, 48, 54, 60
    [12294]  = { 21551, 21552, 21553 },                         -- Mortal Strike
    [23881]  = { 23892, 23893, 23894 },                         -- Bloodthirst
    [400574] = { 1239696, 1239697, 1239699, 1239700 },          -- Arcane Blast 20, 30, 40, 50, 60
}
local function Knows(id)
    local c = "IsPlayerSpell(" .. id .. ")"
    if not RANKS[id] then return c end
    for _, r in ipairs(RANKS[id]) do c = c .. " or IsPlayerSpell(" .. r .. ")" end
    return "(" .. c .. ")"
end

-- 5.7.2 (29 Dec 2026, R-UCTK97Z4: a Warrior of level 39 already had Shield Slam): WoW: Forever gives extra talent points, so the big talent of a tree can
-- come before level 40. These macros are built on it and all their other steps are known by then: with the talent their best steps begin at once.
local EARLY = {
    RoninForever_Warrior = 23922, RoninForever_Warrior_AoE = 23922, RoninFDPS_Warrior_Fury = 23881, RoninFDPS_Warrior_Fury_AoE = 23881,
    RoninFPVP_Warrior_Arms = 12294, RoninFPVP_Warrior_Fury = 23881, RoninFDPS_Rogue_Assassin = 399956, RoninFPVP_Rogue_Assassin = 399956,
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
            if r.lo == 40 and EARLY[key] then cond = "(" .. cond .. " or " .. Knows(EARLY[key]) .. ")" end
            if gate[r.i] then cond = cond .. " and " .. Knows(gate[r.i]) end
            list[#list + 1] = { cond, r.i }
        end
    end
    return list
end

-- 5.7.2 (Ron1n, 29 Dec 2026): a step that waits for its spell. While you do not know the spell that leads a step, another good step of the same macro
-- plays in its place, and the step comes by itself when you learn the spell. Only where the simulator found it better at
-- every level before that, with no spell coming less often (rust/wait_search.py): the other steps already play the best thing until then.
-- Every rank stands here (knowledge/forever_ranks.json); tools/wait_check.py keeps the list and plays every level through GSE's compiler.
local W = {
    DEMO  = { 1160, 6190, 11554, 11555, 11556 },             -- Demoralizing Shout 14
    CLEAV = { 845, 7369, 11608, 11609, 20569 },              -- Cleave 20
    SIPH  = { 18265, 18879, 18880, 18881 },                  -- Siphon Life, talent
    EXHA  = { 18223 },                                       -- Curse of Exhaustion, talent
    AIMED = { 19434, 20900, 20901, 20902, 20903, 20904 },    -- Aimed Shot, talent
    RAPID = { 3045 },                                        -- Rapid Fire 26
    SWIPE = { 779, 780, 769, 9754, 9908 },                    -- Swipe 16
}
-- the steps of level 10 to 40: { the spell, the spells of the step that plays until then, or "=ID": the same step with this spell,
-- or "~ID": this spell in every step that has it, also behind another one }
Ronin.WAIT = {
    RoninForever_Druid_AoE      = { { W.SWIPE, "~6807" } },
    RoninForever_Warrior_AoE    = { { W.DEMO, "2687>6343>7386" } },
    RoninFDPS_Warrior_AoE       = { { W.CLEAV, "=78" } },
    RoninFDPS_Warlock_Aff       = { { W.SIPH, "980>686" } },
    RoninFDPS_Hunter_MM         = { { W.AIMED, "1978>19434>3044" } },
    RoninFDPS_Hunter_MM_AoE     = { { W.RAPID, "3044" } },
    RoninFPVP_Warlock_Aff       = { { W.EXHA, "980>686" } },
}
-- the spells a plain press of a step can play, in their order: "2687>6572>7386"
function Ronin.StepSpells(macro)
    local t = {}
    for line in (tostring(macro or "") .. "\n"):gmatch("(.-)\n") do
        if line:find("^/cast") and not (line:find("mod:", 1, true) or line:find("nostance", 1, true) or line:find("noform", 1, true) or line:find("nopet", 1, true)) then
            t[#t + 1] = line:gsub("%b[]", ""):gsub("reset=%S+", ""):match("(%d+)")
        end
    end
    return table.concat(t, ">")
end
local function Find(spells, actions)
    for _, a in ipairs(actions) do
        if type(a) == "table" then
            if a.macro then
                if Ronin.StepSpells(a.macro) == spells then return a.macro end
            else
                local m = Find(spells, a)
                if m then return m end
            end
        end
    end
end
local function Swap(list, all, actions)
    for i, a in ipairs(actions) do
        if type(a) == "table" and not a.macro then
            Swap(list, all, a)
        elseif type(a) == "table" then
            local lead = tonumber(Ronin.StepSpells(a.macro):match("^%d+"))
            for _, w in ipairs(list) do
                local own = w[2]:match("^[=~](%d+)$")
                local other = own and a.macro:gsub("%f[%d]" .. w[1][1] .. "%f[%D]", own) or Find(w[2], all)
                if other and (lead == w[1][1] or w[2]:sub(1, 1) == "~" and other ~= a.macro) then
                    local c = {}
                    for n, id in ipairs(w[1]) do c[n] = "IsPlayerSpell(" .. id .. ")" end
                    local b = Copy(a)
                    b.macro = other
                    actions[i] = { Type = "If", Variable = table.concat(c, " or "), [1] = { a }, [2] = { b } }
                end
            end
        end
    end
end
local function Wait(key, label, actions)
    if Ronin.WAIT[key] and tostring(label or ""):find("^Level 10%-40") then Swap(Ronin.WAIT[key], Copy(actions), actions) end
    return actions
end

-- the If chain: If(c1) then v[a] else If(c2) then v[b] else v[c]
local function Chain(key, seq, list, n)
    local entry = list[n]
    local src = seq.Versions[entry[2]]
    local body = Wait(key, src and src.Label, Copy(src and src.Actions or {}))
    if not entry[1] or n == #list then return body end
    return { { Type = "If", Variable = entry[1], [1] = body, [2] = Chain(key, seq, list, n + 1) } }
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
                    Actions = Chain(key, seq, list, 1),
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
