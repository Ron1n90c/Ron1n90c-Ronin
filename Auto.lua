-- Ronin 4.4.5 PILOT (Ron1n, 3 Dec 2026): ONE version for every level, chosen by GSE itself.
-- GSE evaluates an If block when it compiles a sequence - always OUT OF COMBAT (its out-of-combat queue) and again on
-- level up, new spells, talent changes and login. So the If below picks the steps by what the character KNOWS
-- (Bear Form, Dire Bear Form, Cat Form). Nothing is decided in combat: that stays with Blizzard's macro conditionals.
-- The branches are the same steps as the level versions (1-10, 10-40, 40-60), so every Ronin check of those versions
-- still covers them. The level versions stay in the sequence as a fallback.
local _, Ronin = ...

-- key -> ordered list of { condition (plain Lua, evaluated by GSE), level version index }; the last entry has no condition
Ronin.AUTO = {
    RoninForever_Druid     = { { "IsPlayerSpell(9634)", 3 }, { "IsPlayerSpell(5487)", 2 }, { nil, 1 } },  -- Dire Bear, Bear
    RoninForever_Druid_AoE = { { "IsPlayerSpell(9634)", 3 }, { "IsPlayerSpell(5487)", 2 }, { nil, 1 } },
    RoninFDPS_Druid_Cat    = { { "IsPlayerSpell(768) and UnitLevel('player') >= 40", 3 }, { "IsPlayerSpell(768)", 2 }, { nil, 1 } },
}
Ronin.AUTO_LABEL = "All levels (auto)"

local function Copy(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = Copy(v) end
    return c
end

-- the If chain: If(c1) then v[a] else If(c2) then v[b] else v[c]
local function Chain(seq, list, n)
    local entry = list[n]
    local src = seq.Versions[entry[2]]
    local body = Copy(src and src.Actions or {})
    if not entry[1] or n == #list then return body end
    return { { Type = "If", Variable = entry[1], [1] = body, [2] = Chain(seq, list, n + 1) } }
end

-- adds the auto version (once) to every AUTO sequence in seqs; returns how many were added
function Ronin.AddAutoVersions(seqs)
    local added = 0
    for key, list in pairs(Ronin.AUTO) do
        local seq = type(seqs) == "table" and seqs[key]
        if type(seq) == "table" and type(seq.Versions) == "table" then
            local has
            for _, v in pairs(seq.Versions) do if type(v) == "table" and v.Auto then has = true end end
            if not has then
                local first = seq.Versions[1] or {}
                seq.Versions[#seq.Versions + 1] = {
                    Label = Ronin.AUTO_LABEL, Auto = true,
                    Actions = Chain(seq, list, 1),
                    InbuiltVariables = Copy(first.InbuiltVariables),
                }
                added = added + 1
            end
        end
    end
    return added
end
