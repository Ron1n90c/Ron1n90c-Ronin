-- Ronin DPS - Retail (Midnight) + WoW: Forever.
-- Built from OUR tank packs, in the same style: Priority loop, small steps, every step
-- <= 250 characters once compiled, no trinkets, no big defensives.
-- Retail modifiers (same as the tank packs + Ctrl): Shift = heal, Alt = CC, Ctrl = AoE (every step has an AoE line: hold Ctrl and it casts the AoE spell of that
-- step, without Ctrl it casts the single-target spells).
-- Forever modifiers: Shift = heal, Ctrl = CC, Alt = interrupt (no AoE key).
-- A spell you did not talent is simply skipped.
local _, Ronin = ...

local function S(spell, flags) return { spell = spell, flags = flags or "" } end
local function R(line) return { raw = line, spell = "", flags = "" } end

local THANKS = ""
-- Same engine as the tank packs: Priority loop, small steps, [nochanneling] gates on
-- channelers, castsequences with reset=4, every step <= 250 characters once compiled.
local function CastLine(e, nomod, gate)
    if e.raw then return e.raw end
    if e.flags:find("s", 1, true) then
        return "/castsequence [nomod" .. (gate and ("," .. gate) or "") .. "] reset=12/target " .. e.spell .. ", Null, Null"
    end
    local conds = {}
    if gate then conds[#conds + 1] = gate end
    if e.flags:find("c", 1, true) then conds[#conds + 1] = "combat" end
    if e.flags:find("p", 1, true) then conds[#conds + 1] = "@player" end
    if #conds == 0 then return "/cast " .. e.spell end
    return "/cast [" .. table.concat(conds, ",") .. "]" .. e.spell
end
local function BuildMacro(spec, tier, list, raid)
    local lines = {}
    if tier == 1 then
        lines[#lines + 1] = raid and "/targetenemy [noexists]" or "/targetenemy [noharm][dead]"
        if not spec.preall then for _, p in ipairs(spec.pre or {}) do lines[#lines + 1] = p end end
    end
    if spec.preall then for _, p in ipairs(spec.pre or {}) do lines[#lines + 1] = p end end
    for _, u in ipairs(spec.util) do lines[#lines + 1] = u end
    for _, e in ipairs(list) do lines[#lines + 1] = CastLine(e, spec.nomod, spec.gate) end
    return table.concat(lines, "\n")
end
local function BuildActions(spec, tiers, raid)
    local loop = { Type = "Loop", StepFunction = "Priority", Repeat = "1" }
    for i, list in ipairs(tiers) do
        loop[i] = { Type = "Action", type = "macro", macro = BuildMacro(spec, i, list, raid) }
    end
    return { loop }
end
local function Copy(t) local o = {} for i, v in ipairs(t) do o[i] = v end return o end
-- Raid: the cooldown step (always the LAST one) is pressed second most.
local function RaidOrder(list)
    local o = Copy(list)
    local cd = table.remove(o)
    table.insert(o, 2, cd)
    return o
end
-- Mythic+: the cooldown step (always the LAST one) moves to step 2, so it fires right at the pull.
local function MplusOrder(list) return RaidOrder(list) end
-- Delve (solo): cooldowns at step 2 like Mythic+, plus the class defensives at step 4.
local function DelveOrder(list, def)
    local o = MplusOrder(list)
    table.insert(o, 4, def)
    return o
end
-- Beginner: the big defensives are in the macro too (step 3), press and forget.
local function BeginnerOrder(list, def)
    local o = Copy(list)
    table.insert(o, 3, def)
    return o
end
local function DPS(name, specID, spec, list, def, notes, lvl)
    return {
        MetaData = {
            Name = name, Author = "Ronin", SpecID = specID, Default = 1,
            MythicPlus = 1, Heroic = 1, Dungeon = 1, Timewalking = 1, Mythic = 1,
            PVP = 1, Raid = 2, Scenario = 3, Notes = notes, Help = notes,
        },
        Versions = {
            [1] = { Label = "Mythic+",  Actions = BuildActions(spec, MplusOrder(list)), InbuiltVariables = { Combat = true } },
            [2] = { Label = "Raid",     Actions = BuildActions(spec, RaidOrder(list), true), InbuiltVariables = { Combat = true } },
            [3] = { Label = "Delve",    Actions = BuildActions(spec, DelveOrder(list, def)), InbuiltVariables = { Combat = true } },
            [4] = { Label = "Beginner", Actions = BuildActions(spec, BeginnerOrder(list, def)), InbuiltVariables = { Combat = true } },
            [5] = { Label = "Leveling", Actions = BuildActions(spec, lvl), InbuiltVariables = { Combat = true } },
        },
    }
end

local C_DK = { stop = false, util = { "/cast [mod:shift]Death Strike;[mod:alt]Asphyxiate" } }
local D_DK = { S("Anti-Magic Shell", "c") }

local C_DKU = { stop = false, pre = { "/cast [nopet]Raise Dead" }, util = { "/cast [mod:shift]Death Strike;[mod:alt]Asphyxiate" } }
local D_DKU = { S("Anti-Magic Shell", "c") }

local C_DH = { gate = "nochanneling", stop = false, util = { "/cast [mod:shift]Disrupt;[mod:alt]Chaos Nova" } }
local D_DH = { S("Blur", "c") }

local C_DEV = { gate = "nochanneling", stop = false, util = { "/cast [mod:shift]Disrupt;[mod:alt,@cursor]Sigil of Misery" } }
local D_DEV = { S("Blur", "c") }

local C_SHA = { stop = false, util = { "/cast [mod:shift,@player]Healing Surge;[mod:alt]Capacitor Totem" } }
local D_SHA = { S("Astral Shift", "c") }

local C_HUNP = { stop = false, pre = { "/cast [@pet,dead]Revive Pet;[nopet]Call Pet 1", "/petattack" }, util = { "/cast [mod:shift]Exhilaration;[mod:alt]Intimidation" } }
local D_HUNP = { S("Survival of the Fittest", "c") }

local C_HUNM = { gate = "nochanneling", stop = false, util = { "/cast [mod:shift]Exhilaration;[mod:alt,@cursor]Binding Shot" } }
local D_HUNM = { S("Survival of the Fittest", "c") }

local C_PAL = { stop = false, util = { "/cast [mod:shift,@player]Word of Glory;[mod:alt]Hammer of Justice" } }
local D_PAL = { S("Shield of Vengeance", "c") }

local C_WAR = { stop = false, util = { "/cast [mod:shift]Impending Victory;[mod:alt]Storm Bolt" } }
local D_WAR = { S("Die by the Sword", "c") }

local C_WARF = { stop = false, util = { "/cast [mod:shift]Impending Victory;[mod:alt]Storm Bolt" } }
local D_WARF = { S("Enraged Regeneration", "c") }

local C_MONK = { gate = "nochanneling", stop = false, util = { "/cast [mod:shift,@player]Vivify;[mod:alt]Leg Sweep" } }
local D_MONK = { S("Touch of Karma", "c") }

local C_FERAL = { stop = false, preall = true, pre = { "/cast [noform]Cat Form" }, util = { "/cast [mod:shift,@player]Regrowth;[mod:alt]Mighty Bash" } }
local D_FERAL = { S("Barkskin", "c") }

local C_BAL = { stop = false, preall = true, pre = { "/cast [noform]Moonkin Form" }, util = { "/cast [mod:shift,@player]Regrowth;[mod:alt]Mighty Bash" } }
local D_BAL = { S("Barkskin", "c") }

local C_WART = { stop = false, util = { "/cast [mod:shift]Impending Victory;[mod:alt]Storm Bolt" } }
local D_WART = { S("Rallying Cry", "c") }

local C_ROG = { stop = false, util = { "/cast [mod:shift]Crimson Vial;[mod:alt]Kidney Shot" } }
local D_ROG = { S("Evasion", "c") }

local C_LOCK = { gate = "nochanneling", stop = false, util = { "/cast [mod:shift]Drain Life;[mod:alt]Mortal Coil" } }
local D_LOCK = { S("Unending Resolve", "c") }

local C_LOCKA = { gate = "nochanneling", stop = false, util = { "/cast [mod:shift]Drain Life;[mod:alt]Mortal Coil" } }
local D_LOCKA = { S("Unending Resolve", "c") }

local C_LOCKD = { gate = "nochanneling", stop = false, util = { "/cast [mod:shift]Drain Life;[mod:alt]Mortal Coil" } }
local D_LOCKD = { S("Unending Resolve", "c") }

local C_DEMO = { gate = "nochanneling", stop = false, preall = true, pre = { "/cast [nopet,nodead]Summon Felguard" }, util = { "/cast [mod:shift]Drain Life;[mod:alt,@cursor]Shadowfury" } }
local D_DEMO = { S("Unending Resolve", "c") }

local C_MAGE = { gate = "nochanneling", stop = false, util = { "/cast [mod:shift,@player]Prismatic Barrier;[mod:alt]Frost Nova" } }
local D_MAGE = { S("Mirror Image", "c") }

local C_MAGF = { gate = "nochanneling", stop = false, util = { "/cast [mod:shift,@player]Blazing Barrier;[mod:alt]Frost Nova" } }
local D_MAGF = { S("Mirror Image", "c") }

local C_MAGI = { gate = "nochanneling", stop = false, util = { "/cast [mod:shift,@player]Ice Barrier;[mod:alt]Frost Nova" } }
local D_MAGI = { S("Mirror Image", "c") }

local Retail = {}

Retail.RoninDPS_DK_Unholy_Rider = DPS("RoninDPS_DK_Unholy_Rider", 252, C_DKU, {
    { S("Putrefy"), S("Outbreak"), S("Dark Transformation", "c"), S("Death Coil") },
    { S("Festering Scythe"), S("Soul Reaper"), S("Necrotic Coil"), S("Death Coil") },
    { S("Scourge Strike"), S("Festering Strike"), S("Death Coil") },
    { R("/castsequence reset=5 Festering Strike, Scourge Strike, Scourge Strike"), S("Death Coil"), S("Festering Strike") },
    { S("Death Coil"), S("Scourge Strike"), S("Festering Strike") },
    { S("Summon Gargoyle", "c"), S("Army of the Dead", "c"), S("Scourge Strike") },
}, { S("Anti-Magic Shell", "c"), S("Death Coil") }, "Unholy DK, Rider of the Apocalypse. Raid and Delve: Rider of the Apocalypse (Army of the Dead, Summon Gargoyle, Dark Transformation). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Death Strike, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Outbreak"), S("Putrefy"), S("Festering Strike"), S("Death Coil") },
    { S("Dark Transformation", "c"), S("Festering Scythe"), S("Scourge Strike"), S("Death Coil") },
    { S("Soul Reaper"), S("Death and Decay", "p"), S("Festering Strike"), S("Death Coil") },
})

Retail.RoninDPS_DK_Unh_Rider_AoE = DPS("RoninDPS_DK_Unh_Rider_AoE", 252, C_DKU, {
    { S("Putrefy"), S("Outbreak"), S("Dark Transformation", "c"), S("Epidemic") },
    { S("Death and Decay", "p"), S("Festering Scythe"), S("Soul Reaper"), S("Epidemic") },
    { S("Epidemic"), S("Scourge Strike"), S("Festering Strike") },
    { R("/castsequence reset=5 Festering Strike, Scourge Strike, Scourge Strike"), S("Epidemic"), S("Festering Strike") },
    { S("Scourge Strike"), S("Festering Strike"), S("Epidemic") },
    { S("Summon Gargoyle", "c"), S("Army of the Dead", "c"), S("Epidemic") },
}, { S("Anti-Magic Shell", "c"), S("Epidemic") }, "Unholy DK, Rider of the Apocalypse. Raid and Delve: Rider of the Apocalypse (Army of the Dead, Summon Gargoyle, Dark Transformation). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DK_Unholy_Rider (Talents button in /ronin). Keys: Shift = Death Strike, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Outbreak"), S("Death and Decay", "p"), S("Epidemic") },
    { S("Dark Transformation", "c"), S("Festering Scythe"), S("Festering Strike"), S("Epidemic") },
    { S("Putrefy"), S("Scourge Strike"), S("Epidemic"), S("Death Coil") },
})

Retail.RoninDPS_DK_Unholy_Sanlayn = DPS("RoninDPS_DK_Unholy_Sanlayn", 252, C_DKU, {
    { S("Putrefy"), S("Outbreak"), S("Dark Transformation", "c"), S("Death Coil") },
    { S("Festering Scythe"), S("Soul Reaper"), S("Necrotic Coil"), S("Death Coil") },
    { S("Vampiric Strike"), S("Scourge Strike"), S("Festering Strike") },
    { R("/castsequence reset=5 Festering Strike, Scourge Strike, Scourge Strike"), S("Death Coil"), S("Festering Strike") },
    { S("Vampiric Strike"), S("Death Coil"), S("Scourge Strike") },
    { S("Summon Gargoyle", "c"), S("Army of the Dead", "c"), S("Scourge Strike") },
}, { S("Anti-Magic Shell", "c"), S("Death Coil") }, "Unholy DK, San'layn. Mythic+: San'layn (Vampiric Strike, Essence of the Blood Queen, Dark Transformation windows). No Death and Decay on single target. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Death Strike, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Outbreak"), S("Putrefy"), S("Festering Strike"), S("Death Coil") },
    { S("Dark Transformation", "c"), S("Festering Scythe"), S("Scourge Strike"), S("Death Coil") },
    { S("Soul Reaper"), S("Death and Decay", "p"), S("Festering Strike"), S("Death Coil") },
})

Retail.RoninDPS_DK_Unh_Sanlayn_AoE = DPS("RoninDPS_DK_Unh_Sanlayn_AoE", 252, C_DKU, {
    { S("Putrefy"), S("Outbreak"), S("Dark Transformation", "c"), S("Epidemic") },
    { S("Death and Decay", "p"), S("Festering Scythe"), S("Soul Reaper"), S("Epidemic") },
    { S("Epidemic"), S("Vampiric Strike"), S("Scourge Strike") },
    { R("/castsequence reset=5 Festering Strike, Scourge Strike, Scourge Strike"), S("Epidemic"), S("Festering Strike") },
    { S("Vampiric Strike"), S("Scourge Strike"), S("Epidemic") },
    { S("Summon Gargoyle", "c"), S("Army of the Dead", "c"), S("Epidemic") },
}, { S("Anti-Magic Shell", "c"), S("Epidemic") }, "Unholy DK, San'layn. Mythic+: San'layn (Vampiric Strike, Essence of the Blood Queen, Dark Transformation windows). No Death and Decay on single target. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DK_Unholy_Sanlayn (Talents button in /ronin). Keys: Shift = Death Strike, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Outbreak"), S("Death and Decay", "p"), S("Epidemic") },
    { S("Dark Transformation", "c"), S("Festering Scythe"), S("Festering Strike"), S("Epidemic") },
    { S("Putrefy"), S("Scourge Strike"), S("Epidemic"), S("Death Coil") },
})

Retail.RoninDPS_DK_Frost_Deathbr = DPS("RoninDPS_DK_Frost_Deathbr", 251, C_DK, {
    { S("Obliterate"), S("Frost Strike"), S("Howling Blast") },
    { S("Howling Blast"), S("Frost Strike"), S("Obliterate") },
    { S("Frost Strike"), S("Obliterate"), S("Howling Blast") },
    { R("/castsequence reset=5 Obliterate, Obliterate, Frost Strike"), S("Howling Blast"), S("Frost Strike") },
    { S("Reaper's Mark"), S("Empower Rune Weapon", "c"), S("Obliterate") },
    { S("Pillar of Frost", "c"), S("Breath of Sindragosa", "c"), S("Frostwyrm's Fury", "c"), S("Remorseless Winter", "c"), S("Frost Strike") },
}, { S("Anti-Magic Shell", "c"), S("Frost Strike") }, "Frost DK, Deathbringer. Raid and Mythic+: Deathbringer (Reaper's Mark before Pillar of Frost, Frostwyrm's Fury, Breath of Sindragosa). AoE uses Frostscythe and Glacial Advance. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Death Strike, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Obliterate"), S("Frost Strike"), S("Howling Blast") },
    { S("Howling Blast"), S("Obliterate"), S("Frost Strike") },
    { S("Pillar of Frost", "c"), S("Remorseless Winter", "c"), S("Frost Strike") },
})

Retail.RoninDPS_DK_Frost_Dbr_AoE = DPS("RoninDPS_DK_Frost_Dbr_AoE", 251, C_DK, {
    { S("Frostscythe"), S("Glacial Advance"), S("Howling Blast") },
    { S("Howling Blast"), S("Glacial Advance"), S("Frostscythe") },
    { S("Glacial Advance"), S("Frostscythe"), S("Frost Strike") },
    { S("Reaper's Mark"), S("Remorseless Winter", "c"), S("Frostscythe") },
    { S("Empower Rune Weapon", "c"), S("Frostscythe"), S("Howling Blast") },
    { S("Pillar of Frost", "c"), S("Frostwyrm's Fury", "c"), S("Breath of Sindragosa", "c"), S("Howling Blast") },
}, { S("Anti-Magic Shell", "c"), S("Howling Blast") }, "Frost DK, Deathbringer. Raid and Mythic+: Deathbringer (Reaper's Mark before Pillar of Frost, Frostwyrm's Fury, Breath of Sindragosa). AoE uses Frostscythe and Glacial Advance. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DK_Frost_Deathbr (Talents button in /ronin). Keys: Shift = Death Strike, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Frostscythe"), S("Howling Blast"), S("Obliterate") },
    { S("Remorseless Winter", "c"), S("Glacial Advance"), S("Frost Strike") },
    { S("Pillar of Frost", "c"), S("Obliterate"), S("Frost Strike") },
})

Retail.RoninDPS_DK_Frost_Rider = DPS("RoninDPS_DK_Frost_Rider", 251, C_DK, {
    { S("Obliterate"), S("Frost Strike"), S("Howling Blast") },
    { S("Howling Blast"), S("Frost Strike"), S("Obliterate") },
    { S("Frost Strike"), S("Obliterate"), S("Howling Blast") },
    { R("/castsequence reset=5 Obliterate, Obliterate, Frost Strike"), S("Howling Blast"), S("Frost Strike") },
    { S("Empower Rune Weapon", "c"), S("Obliterate") },
    { S("Pillar of Frost", "c"), S("Frostwyrm's Fury", "c"), S("Remorseless Winter", "c"), S("Frost Strike") },
}, { S("Anti-Magic Shell", "c"), S("Frost Strike") }, "Frost DK, Rider of the Apocalypse. Delve: Rider of the Apocalypse (Breath of Sindragosa, Frostbane, Remorseless Winter). AoE uses Frostscythe and Glacial Advance. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Death Strike, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Obliterate"), S("Frost Strike"), S("Howling Blast") },
    { S("Howling Blast"), S("Obliterate"), S("Frost Strike") },
    { S("Pillar of Frost", "c"), S("Remorseless Winter", "c"), S("Frost Strike") },
})

Retail.RoninDPS_DK_Frost_Rider_AoE = DPS("RoninDPS_DK_Frost_Rider_AoE", 251, C_DK, {
    { S("Frostscythe"), S("Glacial Advance"), S("Howling Blast") },
    { S("Howling Blast"), S("Glacial Advance"), S("Frostscythe") },
    { S("Glacial Advance"), S("Frostscythe"), S("Frost Strike") },
    { S("Remorseless Winter", "c"), S("Frostscythe"), S("Howling Blast") },
    { S("Empower Rune Weapon", "c"), S("Frostscythe"), S("Howling Blast") },
    { S("Pillar of Frost", "c"), S("Frostwyrm's Fury", "c"), S("Howling Blast") },
}, { S("Anti-Magic Shell", "c"), S("Howling Blast") }, "Frost DK, Rider of the Apocalypse. Delve: Rider of the Apocalypse (Breath of Sindragosa, Frostbane, Remorseless Winter). AoE uses Frostscythe and Glacial Advance. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DK_Frost_Rider (Talents button in /ronin). Keys: Shift = Death Strike, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Frostscythe"), S("Howling Blast"), S("Obliterate") },
    { S("Remorseless Winter", "c"), S("Glacial Advance"), S("Frost Strike") },
    { S("Pillar of Frost", "c"), S("Obliterate"), S("Frost Strike") },
})

Retail.RoninDPS_DH_Havoc_Aldrachi = DPS("RoninDPS_DH_Havoc_Aldrachi", 577, C_DH, {
    { S("Eye Beam"), S("Essence Break"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Immolation Aura"), S("Reaver's Glaive"), S("Chaos Strike"), S("Demon's Bite") },
    { S("The Hunt"), S("Blade Dance"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Felblade"), S("Throw Glaive"), S("Chaos Strike"), S("Demon's Bite") },
    { R("/castsequence [nochanneling] reset=4 Chaos Strike, Chaos Strike, Blade Dance"), S("Blade Dance"), S("Demon's Bite") },
    { S("Metamorphosis", "cp"), S("Sigil of Flame", "p"), S("Chaos Strike"), S("Demon's Bite") },
}, { S("Blur", "c"), S("Demon's Bite") }, "Havoc DH, Aldrachi Reaver. Raid: Aldrachi Reaver single target (Essence Break, Reaver's Glaive, Cycle of Hatred). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Disrupt, Alt = Chaos Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Demon's Bite"), S("Chaos Strike"), S("Blade Dance") },
    { S("Immolation Aura"), S("Felblade"), S("Throw Glaive"), S("Demon's Bite") },
    { S("Eye Beam"), S("Metamorphosis", "cp"), S("Chaos Strike"), S("Demon's Bite") },
})

Retail.RoninDPS_DH_Hav_Aldr_AoE = DPS("RoninDPS_DH_Hav_Aldr_AoE", 577, C_DH, {
    { S("Eye Beam"), S("Essence Break"), S("Blade Dance"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Immolation Aura"), S("Blade Dance"), S("Chaos Strike"), S("Demon's Bite") },
    { S("The Hunt"), S("Reaver's Glaive"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Blade Dance"), S("Felblade"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Throw Glaive"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Metamorphosis", "cp"), S("Sigil of Flame", "p"), S("Blade Dance"), S("Demon's Bite") },
}, { S("Blur", "c"), S("Demon's Bite") }, "Havoc DH, Aldrachi Reaver. Raid: Aldrachi Reaver single target (Essence Break, Reaver's Glaive, Cycle of Hatred). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DH_Havoc_Aldrachi (Talents button in /ronin). Keys: Shift = Disrupt, Alt = Chaos Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Blade Dance"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Immolation Aura"), S("Eye Beam"), S("Throw Glaive"), S("Demon's Bite") },
    { S("Immolation Aura"), S("Blade Dance"), S("The Hunt"), S("Felblade"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Metamorphosis", "cp"), S("Chaos Strike"), S("Demon's Bite") },
})

Retail.RoninDPS_DH_Havoc_FelScarred = DPS("RoninDPS_DH_Havoc_FelScarred", 577, C_DH, {
    { S("Immolation Aura"), S("Eye Beam"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Metamorphosis", "cp"), S("The Hunt"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Eye Beam"), S("Essence Break"), S("Blade Dance"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Felblade"), S("Throw Glaive"), S("Chaos Strike"), S("Demon's Bite") },
    { R("/castsequence [nochanneling] reset=4 Chaos Strike, Chaos Strike, Blade Dance"), S("Blade Dance"), S("Demon's Bite") },
    { S("Sigil of Flame", "p"), S("Immolation Aura"), S("Chaos Strike"), S("Demon's Bite") },
}, { S("Blur", "c"), S("Demon's Bite") }, "Havoc DH, Fel-Scarred. Mythic+ and Delve: Fel-Scarred AoE (Eye Beam, Immolation Aura, Demonsurge, A Fire Inside). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Disrupt, Alt = Chaos Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Demon's Bite"), S("Chaos Strike"), S("Blade Dance") },
    { S("Immolation Aura"), S("Felblade"), S("Throw Glaive"), S("Demon's Bite") },
    { S("Eye Beam"), S("Metamorphosis", "cp"), S("Chaos Strike"), S("Demon's Bite") },
})

Retail.RoninDPS_DH_Hav_Fel_AoE = DPS("RoninDPS_DH_Hav_Fel_AoE", 577, C_DH, {
    { S("Eye Beam"), S("Essence Break"), S("Blade Dance"), S("Immolation Aura"), S("Demon's Bite") },
    { S("Immolation Aura"), S("Blade Dance"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Metamorphosis", "cp"), S("Eye Beam"), S("Blade Dance"), S("Demon's Bite") },
    { S("Blade Dance"), S("The Hunt"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Throw Glaive"), S("Felblade"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Sigil of Flame", "p"), S("Immolation Aura"), S("Blade Dance"), S("Demon's Bite") },
}, { S("Blur", "c"), S("Demon's Bite") }, "Havoc DH, Fel-Scarred. Mythic+ and Delve: Fel-Scarred AoE (Eye Beam, Immolation Aura, Demonsurge, A Fire Inside). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DH_Havoc_FelScarred (Talents button in /ronin). Keys: Shift = Disrupt, Alt = Chaos Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Blade Dance"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Immolation Aura"), S("Eye Beam"), S("Throw Glaive"), S("Demon's Bite") },
    { S("Immolation Aura"), S("Blade Dance"), S("The Hunt"), S("Felblade"), S("Chaos Strike"), S("Demon's Bite") },
    { S("Metamorphosis", "cp"), S("Chaos Strike"), S("Demon's Bite") },
})

Retail.RoninDPS_DH_Devourer_Annih = DPS("RoninDPS_DH_Devourer_Annih", 1480, C_DEV, {
    { S("Collapsing Star"), S("Reap"), S("Cull"), S("Void Ray"), S("Consume") },
    { S("Collapsing Star"), S("Void Ray"), S("Consume") },
    { S("Reap"), S("Collapsing Star"), S("Consume") },
    { S("Void Ray"), S("Consume") },
    { S("Soul Immolation", "c"), S("Reap"), S("Consume") },
    { S("Void Metamorphosis", "c"), S("Voidblade"), S("Consume") },
}, { S("Blur", "c"), S("Consume") }, "Devourer DH, Annihilator. Annihilator hero tree (Voidfall stacks, Void Meteors, 4-5 Collapsing Stars per Void Metamorphosis). Raid single target and Mythic+ AoE. Void Ray and Collapsing Star are long casts: stand still while they run, the macro will not interrupt them. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Disrupt, Alt = Sigil of Misery. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Reap"), S("Void Ray"), S("Consume") },
    { S("Soul Immolation", "c"), S("Collapsing Star"), S("Consume") },
    { S("Void Metamorphosis", "c"), S("Void Ray"), S("Consume") },
})

Retail.RoninDPS_DH_Dev_Annih_AoE = DPS("RoninDPS_DH_Dev_Annih_AoE", 1480, C_DEV, {
    { S("Collapsing Star"), S("Void Ray"), S("Consume") },
    { S("Reap"), S("Cull"), S("Collapsing Star"), S("Consume") },
    { S("Void Ray"), S("Reap"), S("Consume") },
    { S("Soul Immolation", "c"), S("Collapsing Star"), S("Consume") },
    { S("Reap"), S("Void Ray"), S("Consume") },
    { S("Void Metamorphosis", "c"), S("Voidblade"), S("Consume") },
}, { S("Blur", "c"), S("Consume") }, "Devourer DH, Annihilator. Annihilator hero tree (Voidfall stacks, Void Meteors, 4-5 Collapsing Stars per Void Metamorphosis). Raid single target and Mythic+ AoE. Void Ray and Collapsing Star are long casts: stand still while they run, the macro will not interrupt them. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DH_Devourer_Annih (Talents button in /ronin). Keys: Shift = Disrupt, Alt = Sigil of Misery. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Reap"), S("Void Ray"), S("Consume") },
    { S("Soul Immolation", "c"), S("Collapsing Star"), S("Consume") },
    { S("Void Metamorphosis", "c"), S("Void Ray"), S("Consume") },
})

Retail.RoninDPS_DH_Dev_VoidScar = DPS("RoninDPS_DH_Dev_VoidScar", 1480, C_DEV, {
    { S("Collapsing Star"), S("Void Ray"), S("Consume") },
    { S("Reaper's Toll"), S("Cull"), S("Reap"), S("Consume") },
    { S("Hungering Slash"), S("Void Ray"), S("Consume") },
    { S("Pierce the Veil"), S("Predator's Wake"), S("Consume") },
    { S("Soul Immolation", "c"), S("Reap"), S("Consume") },
    { S("Voidblade"), S("Void Metamorphosis", "c"), S("The Hunt"), S("Consume") },
}, { S("Blur", "c"), S("Consume") }, "Devourer DH, Void-Scarred. Void-Scarred hero tree (Hungering Slash, Voidstep, Burning Blades; Voidblade and The Hunt become Pierce the Veil and Predator's Wake inside Void Metamorphosis). Melee build: easier to disrupt than Annihilator, so use it when you can stay on the boss. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Disrupt, Alt = Sigil of Misery. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Reap"), S("Void Ray"), S("Consume") },
    { S("Soul Immolation", "c"), S("Collapsing Star"), S("Consume") },
    { S("Void Metamorphosis", "c"), S("Void Ray"), S("Consume") },
})

Retail.RoninDPS_DH_Dev_VScar_AoE = DPS("RoninDPS_DH_Dev_VScar_AoE", 1480, C_DEV, {
    { S("Collapsing Star"), S("Void Ray"), S("Consume") },
    { S("Reaper's Toll"), S("Cull"), S("Eradicate"), S("Reap"), S("Consume") },
    { S("Hungering Slash"), S("Void Ray"), S("Consume") },
    { S("Pierce the Veil"), S("Predator's Wake"), S("Reap"), S("Consume") },
    { S("Soul Immolation", "c"), S("Cull"), S("Consume") },
    { S("Voidblade"), S("Void Metamorphosis", "c"), S("The Hunt"), S("Consume") },
}, { S("Blur", "c"), S("Consume") }, "Devourer DH, Void-Scarred. Void-Scarred hero tree (Hungering Slash, Voidstep, Burning Blades; Voidblade and The Hunt become Pierce the Veil and Predator's Wake inside Void Metamorphosis). Melee build: easier to disrupt than Annihilator, so use it when you can stay on the boss. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DH_Dev_VoidScar (Talents button in /ronin). Keys: Shift = Disrupt, Alt = Sigil of Misery. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Reap"), S("Void Ray"), S("Consume") },
    { S("Soul Immolation", "c"), S("Collapsing Star"), S("Consume") },
    { S("Void Metamorphosis", "c"), S("Void Ray"), S("Consume") },
})

Retail.RoninDPS_Ele_Farseer = DPS("RoninDPS_Ele_Farseer", 262, C_SHA, {
    { S("Lava Burst"), S("Elemental Blast"), S("Lightning Bolt") },
    { S("Ancestral Swiftness", "c"), S("Flame Shock", "s"), S("Lightning Bolt") },
    { S("Elemental Blast"), S("Earth Shock"), S("Lightning Bolt") },
    { S("Voltaic Blaze"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Earth Shock"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Stormkeeper", "c"), S("Ascendance", "c"), S("Fire Elemental", "c"), S("Lightning Bolt") },
}, { S("Astral Shift", "c"), S("Lightning Bolt") }, "Elemental Shaman, Farseer. Farseer hero tree (Ancestral Swiftness calls your Ancestors). Raid build: Flame Shock kept up, Lava Burst and Elemental Blast before Lightning Bolt. AoE: Earthquake at your cursor and Chain Lightning. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Healing Surge, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Flame Shock", "s"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Elemental Blast"), S("Earth Shock"), S("Lightning Bolt") },
    { S("Ascendance", "c"), S("Lava Burst"), S("Lightning Bolt") },
})

Retail.RoninDPS_Ele_Farseer_AoE = DPS("RoninDPS_Ele_Farseer_AoE", 262, C_SHA, {
    { S("Voltaic Blaze"), R("/cast [nochanneling,@cursor]Earthquake"), S("Chain Lightning") },
    { S("Ancestral Swiftness", "c"), S("Lava Burst"), S("Chain Lightning") },
    { S("Flame Shock", "s"), S("Elemental Blast"), S("Chain Lightning") },
    { R("/cast [nochanneling,@cursor]Earthquake"), S("Lava Burst"), S("Chain Lightning") },
    { S("Elemental Blast"), S("Chain Lightning") },
    { S("Stormkeeper", "c"), S("Ascendance", "c"), S("Fire Elemental", "c"), S("Chain Lightning") },
}, { S("Astral Shift", "c"), S("Chain Lightning") }, "Elemental Shaman, Farseer. Farseer hero tree (Ancestral Swiftness calls your Ancestors). Raid build: Flame Shock kept up, Lava Burst and Elemental Blast before Lightning Bolt. AoE: Earthquake at your cursor and Chain Lightning. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Ele_Farseer (Talents button in /ronin). Keys: Shift = Healing Surge, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Flame Shock", "s"), S("Lava Burst"), S("Chain Lightning") },
    { S("Earthquake", "p"), S("Chain Lightning") },
    { S("Ascendance", "c"), S("Lava Burst"), S("Chain Lightning") },
})

Retail.RoninDPS_Ele_Stormbringer = DPS("RoninDPS_Ele_Stormbringer", 262, C_SHA, {
    { S("Lava Burst"), S("Elemental Blast"), S("Lightning Bolt") },
    { S("Voltaic Blaze"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Elemental Blast"), S("Earth Shock"), S("Lightning Bolt") },
    { S("Flame Shock", "s"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Earth Shock"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Stormkeeper", "c"), S("Ascendance", "c"), S("Fire Elemental", "c"), S("Lightning Bolt") },
}, { S("Astral Shift", "c"), S("Lightning Bolt") }, "Elemental Shaman, Stormbringer. Stormbringer hero tree (Tempest replaces Lightning Bolt when it is ready). Mythic+ build: Voltaic Blaze for Flame Shock. AoE: Earthquake at your cursor and Chain Lightning. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Healing Surge, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Flame Shock", "s"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Elemental Blast"), S("Earth Shock"), S("Lightning Bolt") },
    { S("Ascendance", "c"), S("Lava Burst"), S("Lightning Bolt") },
})

Retail.RoninDPS_Ele_Storm_AoE = DPS("RoninDPS_Ele_Storm_AoE", 262, C_SHA, {
    { S("Voltaic Blaze"), R("/cast [nochanneling,@cursor]Earthquake"), S("Chain Lightning") },
    { S("Lava Burst"), S("Voltaic Blaze"), S("Chain Lightning") },
    { S("Flame Shock", "s"), S("Elemental Blast"), S("Chain Lightning") },
    { R("/cast [nochanneling,@cursor]Earthquake"), S("Lava Burst"), S("Chain Lightning") },
    { S("Elemental Blast"), S("Chain Lightning") },
    { S("Stormkeeper", "c"), S("Ascendance", "c"), S("Fire Elemental", "c"), S("Chain Lightning") },
}, { S("Astral Shift", "c"), S("Chain Lightning") }, "Elemental Shaman, Stormbringer. Stormbringer hero tree (Tempest replaces Lightning Bolt when it is ready). Mythic+ build: Voltaic Blaze for Flame Shock. AoE: Earthquake at your cursor and Chain Lightning. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Ele_Stormbringer (Talents button in /ronin). Keys: Shift = Healing Surge, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Flame Shock", "s"), S("Lava Burst"), S("Chain Lightning") },
    { S("Earthquake", "p"), S("Chain Lightning") },
    { S("Ascendance", "c"), S("Lava Burst"), S("Chain Lightning") },
})

Retail.RoninDPS_Enh_Stormbringer = DPS("RoninDPS_Enh_Stormbringer", 263, C_SHA, {
    { S("Voltaic Blaze"), S("Crash Lightning"), S("Stormstrike") },
    { S("Stormstrike"), S("Lava Lash"), S("Crash Lightning") },
    { S("Lightning Bolt"), S("Stormstrike") },
    { S("Lava Lash"), S("Stormstrike"), S("Voltaic Blaze") },
    { S("Stormstrike"), S("Crash Lightning"), S("Lava Lash") },
    { S("Doom Winds", "c"), S("Ascendance", "c"), S("Stormstrike") },
}, { S("Astral Shift", "c"), S("Lava Lash") }, "Enhancement Shaman, Stormbringer. Stormbringer hero tree (Tempest). Stormstrike, Lava Lash and Crash Lightning on cooldown build Maelstrom Weapon; the spender (Lightning Bolt / Tempest, AoE: Chain Lightning) comes about every 7th press so the stacks can build up first. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Healing Surge, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Stormstrike"), S("Lava Lash"), S("Voltaic Blaze") },
    { S("Crash Lightning"), S("Stormstrike"), S("Lava Lash") },
    { S("Lightning Bolt"), S("Stormstrike") },
})

Retail.RoninDPS_Enh_Storm_AoE = DPS("RoninDPS_Enh_Storm_AoE", 263, C_SHA, {
    { S("Crash Lightning"), S("Voltaic Blaze"), S("Stormstrike") },
    { S("Stormstrike"), S("Crash Lightning"), S("Lava Lash") },
    { S("Chain Lightning"), S("Crash Lightning") },
    { S("Voltaic Blaze"), S("Lava Lash"), S("Crash Lightning") },
    { S("Crash Lightning"), S("Stormstrike"), S("Lava Lash") },
    { S("Doom Winds", "c"), S("Ascendance", "c"), S("Crash Lightning") },
}, { S("Astral Shift", "c"), S("Crash Lightning") }, "Enhancement Shaman, Stormbringer. Stormbringer hero tree (Tempest). Stormstrike, Lava Lash and Crash Lightning on cooldown build Maelstrom Weapon; the spender (Lightning Bolt / Tempest, AoE: Chain Lightning) comes about every 7th press so the stacks can build up first. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Enh_Stormbringer (Talents button in /ronin). Keys: Shift = Healing Surge, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Crash Lightning"), S("Stormstrike"), S("Lava Lash") },
    { S("Voltaic Blaze"), S("Crash Lightning"), S("Stormstrike") },
    { S("Chain Lightning"), S("Crash Lightning") },
})

Retail.RoninDPS_Enh_Totemic = DPS("RoninDPS_Enh_Totemic", 263, C_SHA, {
    { S("Voltaic Blaze"), S("Lava Lash"), S("Crash Lightning") },
    { S("Stormstrike"), S("Lava Lash"), S("Crash Lightning") },
    { S("Primordial Storm"), S("Lightning Bolt"), S("Stormstrike") },
    { S("Lava Lash"), S("Stormstrike"), S("Voltaic Blaze") },
    { S("Sundering"), S("Stormstrike"), S("Lava Lash") },
    { S("Surging Totem", "cp"), S("Doom Winds", "c"), S("Sundering"), S("Lava Lash") },
}, { S("Astral Shift", "c"), S("Lava Lash") }, "Enhancement Shaman, Totemic. Totemic hero tree (Surging Totem at your feet, Primordial Storm). Lava Lash, Stormstrike and Crash Lightning on cooldown build Maelstrom Weapon; Primordial Storm / Lightning Bolt (AoE: Chain Lightning) come about every 7th press so the stacks can build up first. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Healing Surge, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Stormstrike"), S("Lava Lash"), S("Voltaic Blaze") },
    { S("Crash Lightning"), S("Stormstrike"), S("Lava Lash") },
    { S("Lightning Bolt"), S("Stormstrike") },
})

Retail.RoninDPS_Enh_Totemic_AoE = DPS("RoninDPS_Enh_Totemic_AoE", 263, C_SHA, {
    { S("Crash Lightning"), S("Voltaic Blaze"), S("Lava Lash") },
    { S("Stormstrike"), S("Crash Lightning"), S("Lava Lash") },
    { S("Primordial Storm"), S("Chain Lightning"), S("Crash Lightning") },
    { S("Voltaic Blaze"), S("Lava Lash"), S("Crash Lightning") },
    { S("Sundering"), S("Crash Lightning"), S("Stormstrike") },
    { S("Surging Totem", "cp"), S("Doom Winds", "c"), S("Sundering"), S("Crash Lightning") },
}, { S("Astral Shift", "c"), S("Crash Lightning") }, "Enhancement Shaman, Totemic. Totemic hero tree (Surging Totem at your feet, Primordial Storm). Lava Lash, Stormstrike and Crash Lightning on cooldown build Maelstrom Weapon; Primordial Storm / Lightning Bolt (AoE: Chain Lightning) come about every 7th press so the stacks can build up first. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Enh_Totemic (Talents button in /ronin). Keys: Shift = Healing Surge, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Crash Lightning"), S("Stormstrike"), S("Lava Lash") },
    { S("Voltaic Blaze"), S("Crash Lightning"), S("Stormstrike") },
    { S("Chain Lightning"), S("Crash Lightning") },
})

Retail.RoninDPS_BM_PackLeader = DPS("RoninDPS_BM_PackLeader", 253, C_HUNP, {
    { S("Barbed Shot"), S("Kill Command"), S("Cobra Shot") },
    { S("Kill Command"), S("Barbed Shot"), S("Cobra Shot") },
    { S("Hunter's Mark", "s"), S("Kill Command"), S("Cobra Shot") },
    { S("Barbed Shot"), S("Cobra Shot") },
    { S("Kill Command"), S("Cobra Shot") },
    { S("Bestial Wrath", "c"), S("Kill Command"), S("Barbed Shot"), S("Cobra Shot") },
}, { S("Survival of the Fittest", "c"), S("Cobra Shot") }, "Beast Mastery Hunter, Pack Leader. Pack Leader hero tree (Howl of the Pack Leader beasts from Kill Command). Barbed Shot and Kill Command never sit on 2 charges, Cobra Shot fills. AoE: Wild Thrash keeps Beast Cleave up. Calls / revives your pet by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Barbed Shot"), S("Kill Command"), S("Cobra Shot") },
    { S("Kill Command"), S("Cobra Shot") },
    { S("Bestial Wrath", "c"), S("Barbed Shot"), S("Cobra Shot") },
})

Retail.RoninDPS_BM_PackLeader_AoE = DPS("RoninDPS_BM_PackLeader_AoE", 253, C_HUNP, {
    { S("Wild Thrash"), S("Barbed Shot"), S("Kill Command") },
    { S("Kill Command"), S("Wild Thrash"), S("Cobra Shot") },
    { S("Barbed Shot"), S("Kill Command"), S("Cobra Shot") },
    { S("Wild Thrash"), S("Cobra Shot") },
    { S("Kill Command"), S("Barbed Shot"), S("Cobra Shot") },
    { S("Bestial Wrath", "c"), S("Wild Thrash"), S("Kill Command") },
}, { S("Survival of the Fittest", "c"), S("Cobra Shot") }, "Beast Mastery Hunter, Pack Leader. Pack Leader hero tree (Howl of the Pack Leader beasts from Kill Command). Barbed Shot and Kill Command never sit on 2 charges, Cobra Shot fills. AoE: Wild Thrash keeps Beast Cleave up. Calls / revives your pet by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_BM_PackLeader (Talents button in /ronin). Keys: Shift = Exhilaration, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Wild Thrash"), S("Barbed Shot"), S("Kill Command") },
    { S("Kill Command"), S("Cobra Shot") },
    { S("Bestial Wrath", "c"), S("Wild Thrash"), S("Cobra Shot") },
})

Retail.RoninDPS_BM_DarkRanger = DPS("RoninDPS_BM_DarkRanger", 253, C_HUNP, {
    { S("Black Arrow"), S("Barbed Shot"), S("Kill Command"), S("Cobra Shot") },
    { S("Kill Command"), S("Wailing Arrow"), S("Cobra Shot") },
    { S("Hunter's Mark", "s"), S("Black Arrow"), S("Cobra Shot") },
    { S("Barbed Shot"), S("Kill Command"), S("Cobra Shot") },
    { S("Black Arrow"), S("Cobra Shot") },
    { S("Bestial Wrath", "c"), S("Black Arrow"), S("Barbed Shot"), S("Cobra Shot") },
}, { S("Survival of the Fittest", "c"), S("Cobra Shot") }, "Beast Mastery Hunter, Dark Ranger. Dark Ranger hero tree (Black Arrow, Withering Fire after Bestial Wrath, Wailing Arrow). AoE: Wild Thrash keeps Beast Cleave up. Calls / revives your pet by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Barbed Shot"), S("Kill Command"), S("Cobra Shot") },
    { S("Kill Command"), S("Cobra Shot") },
    { S("Bestial Wrath", "c"), S("Barbed Shot"), S("Cobra Shot") },
})

Retail.RoninDPS_BM_DarkRanger_AoE = DPS("RoninDPS_BM_DarkRanger_AoE", 253, C_HUNP, {
    { S("Black Arrow"), S("Wild Thrash"), S("Kill Command") },
    { S("Wild Thrash"), S("Barbed Shot"), S("Kill Command") },
    { S("Black Arrow"), S("Wailing Arrow"), S("Cobra Shot") },
    { S("Kill Command"), S("Barbed Shot"), S("Cobra Shot") },
    { S("Wild Thrash"), S("Black Arrow"), S("Cobra Shot") },
    { S("Bestial Wrath", "c"), S("Wild Thrash"), S("Black Arrow") },
}, { S("Survival of the Fittest", "c"), S("Cobra Shot") }, "Beast Mastery Hunter, Dark Ranger. Dark Ranger hero tree (Black Arrow, Withering Fire after Bestial Wrath, Wailing Arrow). AoE: Wild Thrash keeps Beast Cleave up. Calls / revives your pet by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_BM_DarkRanger (Talents button in /ronin). Keys: Shift = Exhilaration, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Wild Thrash"), S("Barbed Shot"), S("Kill Command") },
    { S("Kill Command"), S("Cobra Shot") },
    { S("Bestial Wrath", "c"), S("Wild Thrash"), S("Cobra Shot") },
})

Retail.RoninDPS_MM_DarkRanger = DPS("RoninDPS_MM_DarkRanger", 254, C_HUNM, {
    { S("Black Arrow"), S("Explosive Shot"), S("Aimed Shot"), S("Steady Shot") },
    { S("Rapid Fire"), S("Aimed Shot"), S("Steady Shot") },
    { S("Hunter's Mark", "s"), S("Arcane Shot"), S("Aimed Shot") },
    { S("Wailing Arrow"), S("Black Arrow"), S("Arcane Shot") },
    { S("Aimed Shot"), S("Arcane Shot"), S("Steady Shot") },
    { S("Trueshot", "c"), R("/cast [nochanneling,@cursor]Volley"), S("Explosive Shot"), S("Steady Shot") },
}, { S("Survival of the Fittest", "c"), S("Steady Shot") }, "Marksmanship Hunter, Dark Ranger. Dark Ranger hero tree (Black Arrow, Wailing Arrow during Trueshot). Aimed Shot and Rapid Fire on cooldown, Arcane Shot (AoE: Multi-Shot for Trick Shots) spends Precise Shots, Steady Shot fills. Volley at your cursor. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Alt = Binding Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Aimed Shot"), S("Rapid Fire"), S("Arcane Shot") },
    { S("Kill Shot"), S("Arcane Shot"), S("Steady Shot") },
    { S("Trueshot", "c"), S("Aimed Shot"), S("Steady Shot") },
})

Retail.RoninDPS_MM_DarkRanger_AoE = DPS("RoninDPS_MM_DarkRanger_AoE", 254, C_HUNM, {
    { S("Explosive Shot"), S("Black Arrow"), S("Multi-Shot") },
    { S("Aimed Shot"), S("Rapid Fire"), S("Multi-Shot") },
    { R("/cast [nochanneling,@cursor]Volley"), S("Black Arrow"), S("Multi-Shot") },
    { S("Wailing Arrow"), S("Aimed Shot"), S("Steady Shot") },
    { S("Multi-Shot"), S("Aimed Shot"), S("Steady Shot") },
    { S("Trueshot", "c"), S("Explosive Shot"), S("Rapid Fire"), S("Steady Shot") },
}, { S("Survival of the Fittest", "c"), S("Steady Shot") }, "Marksmanship Hunter, Dark Ranger. Dark Ranger hero tree (Black Arrow, Wailing Arrow during Trueshot). Aimed Shot and Rapid Fire on cooldown, Arcane Shot (AoE: Multi-Shot for Trick Shots) spends Precise Shots, Steady Shot fills. Volley at your cursor. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_MM_DarkRanger (Talents button in /ronin). Keys: Shift = Exhilaration, Alt = Binding Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Aimed Shot"), S("Rapid Fire"), S("Multi-Shot") },
    { S("Multi-Shot"), S("Steady Shot") },
    { S("Trueshot", "c"), S("Aimed Shot"), S("Steady Shot") },
})

Retail.RoninDPS_MM_Sentinel = DPS("RoninDPS_MM_Sentinel", 254, C_HUNM, {
    { S("Explosive Shot"), S("Kill Shot"), S("Aimed Shot"), S("Steady Shot") },
    { S("Rapid Fire"), S("Arcane Shot"), S("Steady Shot") },
    { S("Hunter's Mark", "s"), S("Moonlight Chakram"), S("Aimed Shot"), S("Steady Shot") },
    { S("Kill Shot"), S("Arcane Shot"), S("Aimed Shot") },
    { S("Aimed Shot"), S("Arcane Shot"), S("Steady Shot") },
    { S("Trueshot", "c"), R("/cast [nochanneling,@cursor]Volley"), S("Explosive Shot"), S("Steady Shot") },
}, { S("Survival of the Fittest", "c"), S("Steady Shot") }, "Marksmanship Hunter, Sentinel. Sentinel hero tree (Sentinel's Mark, Lunar Storm, Moonlight Chakram). Aimed Shot and Rapid Fire on cooldown, Arcane Shot (AoE: Multi-Shot for Trick Shots) spends Precise Shots, Steady Shot fills. Volley at your cursor. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Alt = Binding Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Aimed Shot"), S("Rapid Fire"), S("Arcane Shot") },
    { S("Kill Shot"), S("Arcane Shot"), S("Steady Shot") },
    { S("Trueshot", "c"), S("Aimed Shot"), S("Steady Shot") },
})

Retail.RoninDPS_MM_Sentinel_AoE = DPS("RoninDPS_MM_Sentinel_AoE", 254, C_HUNM, {
    { S("Explosive Shot"), S("Multi-Shot"), S("Aimed Shot") },
    { S("Rapid Fire"), S("Multi-Shot"), S("Steady Shot") },
    { R("/cast [nochanneling,@cursor]Volley"), S("Moonlight Chakram"), S("Multi-Shot") },
    { S("Aimed Shot"), S("Multi-Shot"), S("Steady Shot") },
    { S("Multi-Shot"), S("Aimed Shot"), S("Steady Shot") },
    { S("Trueshot", "c"), S("Explosive Shot"), S("Moonlight Chakram"), S("Steady Shot") },
}, { S("Survival of the Fittest", "c"), S("Steady Shot") }, "Marksmanship Hunter, Sentinel. Sentinel hero tree (Sentinel's Mark, Lunar Storm, Moonlight Chakram). Aimed Shot and Rapid Fire on cooldown, Arcane Shot (AoE: Multi-Shot for Trick Shots) spends Precise Shots, Steady Shot fills. Volley at your cursor. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_MM_Sentinel (Talents button in /ronin). Keys: Shift = Exhilaration, Alt = Binding Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Aimed Shot"), S("Rapid Fire"), S("Multi-Shot") },
    { S("Multi-Shot"), S("Steady Shot") },
    { S("Trueshot", "c"), S("Aimed Shot"), S("Steady Shot") },
})

Retail.RoninDPS_SV_PackLeader = DPS("RoninDPS_SV_PackLeader", 255, C_HUNP, {
    { S("Kill Command"), S("Wildfire Bomb"), S("Raptor Strike") },
    { S("Boomstick"), S("Kill Command"), S("Raptor Strike") },
    { S("Hunter's Mark", "s"), S("Kill Command"), S("Raptor Strike") },
    { S("Wildfire Bomb"), S("Raptor Strike"), S("Kill Command") },
    { S("Raptor Strike"), S("Kill Command") },
    { S("Takedown", "c"), S("Boomstick"), S("Wildfire Bomb"), S("Raptor Strike") },
}, { S("Survival of the Fittest", "c"), S("Raptor Strike") }, "Survival Hunter, Pack Leader. Pack Leader hero tree. Melee: Kill Command builds Tip of the Spear, Raptor Strike (AoE: Raptor Swipe) spends it, Wildfire Bomb and Boomstick on cooldown, Takedown as the burst. Calls / revives your pet by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Kill Command"), S("Wildfire Bomb"), S("Raptor Strike") },
    { S("Raptor Strike"), S("Kill Command") },
    { S("Takedown", "c"), S("Wildfire Bomb"), S("Raptor Strike") },
})

Retail.RoninDPS_SV_PackLeader_AoE = DPS("RoninDPS_SV_PackLeader_AoE", 255, C_HUNP, {
    { S("Kill Command"), S("Boomstick"), S("Raptor Swipe") },
    { S("Wildfire Bomb"), S("Kill Command"), S("Raptor Swipe") },
    { S("Raptor Swipe"), S("Wildfire Bomb"), S("Raptor Strike") },
    { S("Kill Command"), S("Wildfire Bomb"), S("Raptor Swipe") },
    { S("Raptor Swipe"), S("Raptor Strike"), S("Kill Command") },
    { S("Takedown", "c"), S("Boomstick"), S("Raptor Swipe") },
}, { S("Survival of the Fittest", "c"), S("Raptor Swipe") }, "Survival Hunter, Pack Leader. Pack Leader hero tree. Melee: Kill Command builds Tip of the Spear, Raptor Strike (AoE: Raptor Swipe) spends it, Wildfire Bomb and Boomstick on cooldown, Takedown as the burst. Calls / revives your pet by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_SV_PackLeader (Talents button in /ronin). Keys: Shift = Exhilaration, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Kill Command"), S("Wildfire Bomb"), S("Raptor Swipe") },
    { S("Raptor Swipe"), S("Raptor Strike"), S("Kill Command") },
    { S("Takedown", "c"), S("Wildfire Bomb"), S("Raptor Swipe") },
})

Retail.RoninDPS_SV_Sentinel = DPS("RoninDPS_SV_Sentinel", 255, C_HUNP, {
    { S("Kill Command"), S("Wildfire Bomb"), S("Raptor Strike") },
    { S("Boomstick"), S("Moonlight Chakram"), S("Raptor Strike") },
    { S("Hunter's Mark", "s"), S("Kill Command"), S("Raptor Strike") },
    { S("Wildfire Bomb"), S("Kill Command"), S("Raptor Strike") },
    { S("Raptor Strike"), S("Kill Command") },
    { S("Takedown", "c"), S("Boomstick"), S("Moonlight Chakram"), S("Raptor Strike") },
}, { S("Survival of the Fittest", "c"), S("Raptor Strike") }, "Survival Hunter, Sentinel. Sentinel hero tree (Sentinel's Mark, Moonlight Chakram). Melee: Kill Command builds Tip of the Spear, Raptor Strike (AoE: Raptor Swipe) spends it, Wildfire Bomb and Boomstick on cooldown, Takedown as the burst. Calls / revives your pet by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Kill Command"), S("Wildfire Bomb"), S("Raptor Strike") },
    { S("Raptor Strike"), S("Kill Command") },
    { S("Takedown", "c"), S("Wildfire Bomb"), S("Raptor Strike") },
})

Retail.RoninDPS_SV_Sentinel_AoE = DPS("RoninDPS_SV_Sentinel_AoE", 255, C_HUNP, {
    { S("Kill Command"), S("Boomstick"), S("Raptor Swipe") },
    { S("Wildfire Bomb"), S("Moonlight Chakram"), S("Raptor Swipe") },
    { S("Kill Command"), S("Raptor Swipe"), S("Raptor Strike") },
    { S("Wildfire Bomb"), S("Raptor Swipe"), S("Raptor Strike") },
    { S("Raptor Swipe"), S("Kill Command"), S("Raptor Strike") },
    { S("Takedown", "c"), S("Boomstick"), S("Raptor Swipe") },
}, { S("Survival of the Fittest", "c"), S("Raptor Swipe") }, "Survival Hunter, Sentinel. Sentinel hero tree (Sentinel's Mark, Moonlight Chakram). Melee: Kill Command builds Tip of the Spear, Raptor Strike (AoE: Raptor Swipe) spends it, Wildfire Bomb and Boomstick on cooldown, Takedown as the burst. Calls / revives your pet by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_SV_Sentinel (Talents button in /ronin). Keys: Shift = Exhilaration, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Kill Command"), S("Wildfire Bomb"), S("Raptor Swipe") },
    { S("Raptor Swipe"), S("Raptor Strike"), S("Kill Command") },
    { S("Takedown", "c"), S("Wildfire Bomb"), S("Raptor Swipe") },
})

Retail.RoninDPS_Paladin_Ret_Herald = DPS("RoninDPS_Paladin_Ret_Herald", 70, C_PAL, {
    { S("Execution Sentence"), S("Wake of Ashes"), S("Divine Toll", "c"), S("Blade of Justice") },
    { S("Hammer of Wrath"), S("Blade of Justice"), S("Final Verdict") },
    { S("Final Verdict"), S("Judgment"), S("Blade of Justice") },
    { S("Judgment"), S("Blade of Justice"), S("Final Verdict") },
    { S("Final Verdict"), S("Templar Strike"), S("Crusader Strike") },
    { S("Avenging Wrath", "c"), S("Wake of Ashes"), S("Execution Sentence"), S("Blade of Justice") },
}, { S("Shield of Vengeance", "c"), S("Blade of Justice") }, "Retribution Paladin, Herald of the Sun. Raid and Mythic+: Herald of the Sun (Dawnlight, Execution Sentence, Divine Storm for AoE). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Word of Glory, Alt = Hammer of Justice. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Crusader Strike"), S("Judgment"), S("Hammer of Wrath") },
    { S("Blade of Justice"), S("Templar Strike"), S("Judgment") },
    { S("Final Verdict"), S("Wake of Ashes"), S("Avenging Wrath", "c"), S("Blade of Justice") },
})

Retail.RoninDPS_Pal_Ret_Herald_AoE = DPS("RoninDPS_Pal_Ret_Herald_AoE", 70, C_PAL, {
    { S("Execution Sentence"), S("Wake of Ashes"), S("Divine Toll", "c"), S("Blade of Justice") },
    { S("Hammer of Wrath"), S("Divine Storm"), S("Blade of Justice") },
    { S("Divine Storm"), S("Judgment"), S("Blade of Justice") },
    { S("Judgment"), S("Blade of Justice"), S("Divine Storm") },
    { S("Divine Storm"), S("Templar Strike"), S("Crusader Strike") },
    { S("Avenging Wrath", "c"), S("Wake of Ashes"), S("Execution Sentence"), S("Blade of Justice") },
}, { S("Shield of Vengeance", "c"), S("Blade of Justice") }, "Retribution Paladin, Herald of the Sun. Raid and Mythic+: Herald of the Sun (Dawnlight, Execution Sentence, Divine Storm for AoE). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Paladin_Ret_Herald (Talents button in /ronin). Keys: Shift = Word of Glory, Alt = Hammer of Justice. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Divine Storm"), S("Judgment"), S("Hammer of Wrath"), S("Blade of Justice") },
    { S("Blade of Justice"), S("Crusader Strike"), S("Judgment") },
    { S("Wake of Ashes"), S("Avenging Wrath", "c"), S("Divine Storm"), S("Blade of Justice") },
})

Retail.RoninDPS_Paladin_Ret_Templar = DPS("RoninDPS_Paladin_Ret_Templar", 70, C_PAL, {
    { S("Hammer of Light"), S("Wake of Ashes"), S("Divine Toll", "c"), S("Blade of Justice") },
    { S("Execution Sentence"), S("Hammer of Wrath"), S("Final Verdict"), S("Blade of Justice") },
    { S("Final Verdict"), S("Judgment"), S("Blade of Justice") },
    { S("Judgment"), S("Blade of Justice"), S("Final Verdict") },
    { S("Final Verdict"), S("Templar Slash"), S("Templar Strike"), S("Blade of Justice") },
    { S("Avenging Wrath", "c"), S("Hammer of Light"), S("Wake of Ashes"), S("Blade of Justice") },
}, { S("Shield of Vengeance", "c"), S("Blade of Justice") }, "Retribution Paladin, Templar. Delve: Templar (Hammer of Light, Templar Strikes, Final Verdict / Divine Storm). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Word of Glory, Alt = Hammer of Justice. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Crusader Strike"), S("Judgment"), S("Hammer of Wrath") },
    { S("Blade of Justice"), S("Templar Strike"), S("Judgment") },
    { S("Final Verdict"), S("Wake of Ashes"), S("Avenging Wrath", "c"), S("Blade of Justice") },
})

Retail.RoninDPS_Pal_Ret_Templar_AoE = DPS("RoninDPS_Pal_Ret_Templar_AoE", 70, C_PAL, {
    { S("Hammer of Light"), S("Wake of Ashes"), S("Divine Toll", "c"), S("Blade of Justice") },
    { S("Execution Sentence"), S("Hammer of Wrath"), S("Divine Storm"), S("Blade of Justice") },
    { S("Divine Storm"), S("Judgment"), S("Blade of Justice") },
    { S("Judgment"), S("Blade of Justice"), S("Divine Storm") },
    { S("Divine Storm"), S("Templar Slash"), S("Templar Strike"), S("Blade of Justice") },
    { S("Avenging Wrath", "c"), S("Hammer of Light"), S("Wake of Ashes"), S("Blade of Justice") },
}, { S("Shield of Vengeance", "c"), S("Blade of Justice") }, "Retribution Paladin, Templar. Delve: Templar (Hammer of Light, Templar Strikes, Final Verdict / Divine Storm). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Paladin_Ret_Templar (Talents button in /ronin). Keys: Shift = Word of Glory, Alt = Hammer of Justice. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Divine Storm"), S("Judgment"), S("Hammer of Wrath"), S("Blade of Justice") },
    { S("Blade of Justice"), S("Crusader Strike"), S("Judgment") },
    { S("Wake of Ashes"), S("Avenging Wrath", "c"), S("Divine Storm"), S("Blade of Justice") },
})

Retail.RoninDPS_Fury_Slayer = DPS("RoninDPS_Fury_Slayer", 72, C_WARF, {
    { S("Rampage"), S("Execute"), S("Bloodthirst"), S("Raging Blow") },
    { S("Execute"), S("Rampage"), S("Raging Blow") },
    { S("Raging Blow"), S("Bloodthirst"), S("Rampage") },
    { S("Bloodthirst"), S("Raging Blow"), S("Whirlwind") },
    { S("Rampage"), S("Raging Blow"), S("Whirlwind") },
    { S("Recklessness", "c"), S("Avatar", "c"), S("Odyn's Fury", "c"), S("Bladestorm", "c"), S("Raging Blow") },
}, { S("Enraged Regeneration", "c"), S("Raging Blow") }, "Fury Warrior, Slayer. Raid: Slayer (Bladestorm, Whirlwind, Recklessness with Avatar). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Impending Victory, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Bloodthirst"), S("Raging Blow"), S("Rampage") },
    { S("Execute"), S("Rampage"), S("Bloodthirst"), S("Raging Blow") },
    { S("Recklessness", "c"), S("Raging Blow"), S("Slam") },
})

Retail.RoninDPS_Fury_Slayer_AoE = DPS("RoninDPS_Fury_Slayer_AoE", 72, C_WARF, {
    { S("Rampage"), S("Bloodthirst"), S("Whirlwind") },
    { S("Execute"), S("Rampage"), S("Whirlwind") },
    { S("Odyn's Fury", "c"), S("Bladestorm", "c"), S("Raging Blow"), S("Whirlwind") },
    { S("Whirlwind"), S("Bloodthirst"), S("Raging Blow") },
    { S("Raging Blow"), S("Whirlwind") },
    { S("Recklessness", "c"), S("Avatar", "c"), S("Whirlwind") },
}, { S("Enraged Regeneration", "c"), S("Whirlwind") }, "Fury Warrior, Slayer. Raid: Slayer (Bladestorm, Whirlwind, Recklessness with Avatar). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Fury_Slayer (Talents button in /ronin). Keys: Shift = Impending Victory, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Bloodthirst"), S("Raging Blow"), S("Whirlwind") },
    { S("Rampage"), S("Execute"), S("Whirlwind") },
    { S("Recklessness", "c"), S("Thunder Clap"), S("Slam") },
})

Retail.RoninDPS_Fury_Thane = DPS("RoninDPS_Fury_Thane", 72, C_WART, {
    { S("Rampage"), S("Execute"), S("Thunder Blast"), S("Raging Blow") },
    { S("Execute"), S("Rampage"), S("Bloodthirst"), S("Raging Blow") },
    { S("Thunder Blast"), S("Bloodthirst"), S("Raging Blow") },
    { S("Bloodthirst"), S("Raging Blow"), S("Thunder Clap") },
    { S("Raging Blow"), S("Thunder Clap"), S("Bloodthirst") },
    { S("Recklessness", "c"), S("Avatar", "c"), S("Bladestorm", "c"), S("Thunder Blast"), S("Raging Blow") },
}, { S("Rallying Cry", "c"), S("Raging Blow") }, "Fury Warrior, Mountain Thane. Mythic+ and Delve: Mountain Thane (Thunder Blast, Thunder Clap, Recklessness with Avatar). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Impending Victory, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Bloodthirst"), S("Raging Blow"), S("Rampage") },
    { S("Execute"), S("Rampage"), S("Bloodthirst"), S("Raging Blow") },
    { S("Recklessness", "c"), S("Raging Blow"), S("Slam") },
})

Retail.RoninDPS_Fury_Thane_AoE = DPS("RoninDPS_Fury_Thane_AoE", 72, C_WART, {
    { S("Thunder Blast"), S("Rampage"), S("Whirlwind") },
    { S("Execute"), S("Bloodthirst"), S("Whirlwind") },
    { S("Raging Blow"), S("Thunder Clap"), S("Whirlwind") },
    { S("Whirlwind"), S("Bloodthirst"), S("Thunder Clap") },
    { S("Rampage"), S("Raging Blow"), S("Thunder Clap") },
    { S("Recklessness", "c"), S("Avatar", "c"), S("Bladestorm", "c"), S("Thunder Blast"), S("Whirlwind") },
}, { S("Rallying Cry", "c"), S("Whirlwind") }, "Fury Warrior, Mountain Thane. Mythic+ and Delve: Mountain Thane (Thunder Blast, Thunder Clap, Recklessness with Avatar). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Fury_Thane (Talents button in /ronin). Keys: Shift = Impending Victory, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Bloodthirst"), S("Raging Blow"), S("Whirlwind") },
    { S("Rampage"), S("Execute"), S("Whirlwind") },
    { S("Recklessness", "c"), S("Thunder Clap"), S("Slam") },
})

Retail.RoninDPS_Arms_Slayer = DPS("RoninDPS_Arms_Slayer", 71, C_WAR, {
    { S("Colossus Smash"), S("Mortal Strike"), S("Overpower"), S("Slam") },
    { S("Rend", "s"), S("Execute"), S("Mortal Strike"), S("Slam") },
    { S("Execute"), S("Heroic Strike"), S("Overpower") },
    { S("Mortal Strike"), S("Overpower"), S("Slam") },
    { S("Overpower"), S("Slam") },
    { S("Avatar", "c"), S("Bladestorm", "c"), S("Warbreaker", "c"), S("Slam") },
}, { S("Die by the Sword", "c"), S("Slam") }, "Arms Warrior, Slayer. Raid single target and Mythic+/Delve: Slayer (Overpower, Reap the Storm, Sweeping Strikes, Bladestorm). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Impending Victory, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Mortal Strike"), S("Overpower"), S("Slam") },
    { S("Execute"), S("Colossus Smash"), S("Rend"), S("Slam") },
    { S("Avatar", "c"), S("Bladestorm", "c"), S("Heroic Strike"), S("Slam") },
})

Retail.RoninDPS_Arms_Slayer_AoE = DPS("RoninDPS_Arms_Slayer_AoE", 71, C_WAR, {
    { S("Sweeping Strikes", "c"), S("Cleave"), S("Whirlwind") },
    { S("Colossus Smash"), S("Cleave"), S("Mortal Strike"), S("Slam") },
    { S("Rend", "s"), S("Cleave"), S("Whirlwind") },
    { S("Execute"), S("Cleave"), S("Overpower"), S("Slam") },
    { S("Cleave"), S("Whirlwind"), S("Mortal Strike") },
    { S("Avatar", "c"), S("Bladestorm", "c"), S("Warbreaker", "c"), S("Slam") },
}, { S("Die by the Sword", "c"), S("Slam") }, "Arms Warrior, Slayer. Raid single target and Mythic+/Delve: Slayer (Overpower, Reap the Storm, Sweeping Strikes, Bladestorm). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Arms_Slayer (Talents button in /ronin). Keys: Shift = Impending Victory, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Whirlwind"), S("Mortal Strike"), S("Overpower") },
    { S("Sweeping Strikes", "c"), S("Cleave"), S("Slam") },
    { S("Avatar", "c"), S("Bladestorm", "c"), S("Thunder Clap"), S("Whirlwind"), S("Slam") },
})

Retail.RoninDPS_Arms_Colossus = DPS("RoninDPS_Arms_Colossus", 71, C_WAR, {
    { S("Colossus Smash"), S("Demolish"), S("Mortal Strike"), S("Slam") },
    { S("Rend", "s"), S("Execute"), S("Mortal Strike"), S("Slam") },
    { S("Execute"), S("Heroic Strike"), S("Overpower") },
    { S("Mortal Strike"), S("Overpower"), S("Slam") },
    { S("Overpower"), S("Slam") },
    { S("Avatar", "c"), S("Ravager", "c"), S("Colossus Smash", "c"), S("Warbreaker", "c"), S("Slam") },
}, { S("Die by the Sword", "c"), S("Slam") }, "Arms Warrior, Colossus. Raid multi target: Colossus (Cleave, Demolish, Colossus Smash). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Impending Victory, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Mortal Strike"), S("Overpower"), S("Slam") },
    { S("Execute"), S("Colossus Smash"), S("Rend"), S("Slam") },
    { S("Avatar", "c"), S("Bladestorm", "c"), S("Heroic Strike"), S("Slam") },
})

Retail.RoninDPS_Arms_Colossus_AoE = DPS("RoninDPS_Arms_Colossus_AoE", 71, C_WAR, {
    { S("Cleave"), S("Whirlwind"), S("Mortal Strike") },
    { S("Colossus Smash"), S("Demolish"), S("Cleave"), S("Slam") },
    { S("Rend", "s"), S("Cleave"), S("Whirlwind") },
    { S("Execute"), S("Cleave"), S("Overpower"), S("Slam") },
    { S("Cleave"), S("Whirlwind"), S("Mortal Strike") },
    { S("Avatar", "c"), S("Ravager", "c"), S("Sweeping Strikes", "c"), S("Warbreaker", "c"), S("Slam") },
}, { S("Die by the Sword", "c"), S("Slam") }, "Arms Warrior, Colossus. Raid multi target: Colossus (Cleave, Demolish, Colossus Smash). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Arms_Colossus (Talents button in /ronin). Keys: Shift = Impending Victory, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Whirlwind"), S("Mortal Strike"), S("Overpower") },
    { S("Sweeping Strikes", "c"), S("Cleave"), S("Slam") },
    { S("Avatar", "c"), S("Bladestorm", "c"), S("Thunder Clap"), S("Whirlwind"), S("Slam") },
})

Retail.RoninDPS_Monk_WW_Conduit = DPS("RoninDPS_Monk_WW_Conduit", 269, C_MONK, {
    { S("Whirling Dragon Punch"), S("Celestial Conduit", "c"), S("Tiger Palm") },
    { S("Fists of Fury"), S("Rising Sun Kick"), S("Rushing Wind Kick"), S("Strike of the Windlord") },
    { S("Rising Sun Kick"), S("Blackout Kick"), S("Tiger Palm") },
    { R("/castsequence [nochanneling] reset=3 Tiger Palm, Blackout Kick, Spinning Crane Kick"), S("Blackout Kick") },
    { S("Touch of Death", "c"), S("Zenith Stomp"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Invoke Xuen, the White Tiger", "c"), S("Zenith", "c"), S("Tiger Palm") },
}, { S("Touch of Karma", "c"), S("Tiger Palm") }, "Windwalker Monk, Conduit of the Celestials. Mythic+, Raid and Delve: Conduit of the Celestials (Celestial Conduit after Strike of the Windlord, Zenith with Invoke Xuen). Single target macro; packs: use the AoE macro (Spinning Crane Kick as the main spender). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Vivify, Alt = Leg Sweep. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Rising Sun Kick"), S("Tiger Palm"), S("Blackout Kick") },
    { S("Fists of Fury"), S("Strike of the Windlord"), S("Rising Sun Kick"), S("Tiger Palm") },
    { S("Touch of Death"), S("Whirling Dragon Punch"), S("Tiger Palm") },
})

Retail.RoninDPS_Monk_WW_Cond_AoE = DPS("RoninDPS_Monk_WW_Cond_AoE", 269, C_MONK, {
    { S("Fists of Fury"), S("Whirling Dragon Punch"), S("Strike of the Windlord"), S("Tiger Palm") },
    { S("Zenith Stomp"), S("Rushing Wind Kick"), S("Spinning Crane Kick") },
    { R("/castsequence [nochanneling] reset=3 Tiger Palm, Spinning Crane Kick"), S("Rising Sun Kick"), S("Tiger Palm") },
    { S("Rising Sun Kick"), S("Spinning Crane Kick"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Celestial Conduit"), S("Touch of Death"), S("Tiger Palm") },
    { S("Invoke Xuen, the White Tiger", "c"), S("Zenith", "c"), S("Tiger Palm") },
}, { S("Touch of Karma", "c"), S("Tiger Palm") }, "Windwalker Monk, Conduit of the Celestials. Mythic+, Raid and Delve: Conduit of the Celestials (Celestial Conduit after Strike of the Windlord, Zenith with Invoke Xuen). Single target macro; packs: use the AoE macro (Spinning Crane Kick as the main spender). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Monk_WW_Conduit (Talents button in /ronin). Keys: Shift = Vivify, Alt = Leg Sweep. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Fists of Fury"), S("Spinning Crane Kick"), S("Tiger Palm") },
    { S("Strike of the Windlord"), S("Rising Sun Kick"), S("Spinning Crane Kick"), S("Tiger Palm") },
    { S("Whirling Dragon Punch"), S("Touch of Death"), S("Spinning Crane Kick"), S("Tiger Palm") },
})

Retail.RoninDPS_Monk_WW_ShadoPan = DPS("RoninDPS_Monk_WW_ShadoPan", 269, C_MONK, {
    { S("Whirling Dragon Punch"), S("Strike of the Windlord"), S("Tiger Palm") },
    { S("Fists of Fury"), S("Rising Sun Kick"), S("Rushing Wind Kick") },
    { S("Rising Sun Kick"), S("Blackout Kick"), S("Tiger Palm") },
    { R("/castsequence [nochanneling] reset=3 Tiger Palm, Blackout Kick, Spinning Crane Kick"), S("Blackout Kick") },
    { S("Touch of Death", "c"), S("Zenith Stomp"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Zenith", "c"), S("Touch of Death", "c"), S("Tiger Palm") },
}, { S("Touch of Karma", "c"), S("Tiger Palm") }, "Windwalker Monk, Shado-Pan. Raid: Shado-Pan (Flurry Strikes, Zenith). Single target macro; packs: use the AoE macro (Whirling Dragon Punch and Strike of the Windlord first, Spinning Crane Kick as the main spender). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Vivify, Alt = Leg Sweep. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Rising Sun Kick"), S("Tiger Palm"), S("Blackout Kick") },
    { S("Fists of Fury"), S("Strike of the Windlord"), S("Rising Sun Kick"), S("Tiger Palm") },
    { S("Touch of Death"), S("Whirling Dragon Punch"), S("Tiger Palm") },
})

Retail.RoninDPS_Monk_WW_SPan_AoE = DPS("RoninDPS_Monk_WW_SPan_AoE", 269, C_MONK, {
    { S("Whirling Dragon Punch"), S("Strike of the Windlord"), S("Fists of Fury"), S("Tiger Palm") },
    { S("Zenith Stomp"), S("Rushing Wind Kick"), S("Spinning Crane Kick") },
    { R("/castsequence [nochanneling] reset=3 Tiger Palm, Spinning Crane Kick"), S("Rising Sun Kick"), S("Tiger Palm") },
    { S("Rising Sun Kick"), S("Spinning Crane Kick"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Touch of Death", "c"), S("Spinning Crane Kick"), S("Tiger Palm") },
    { S("Zenith", "c"), S("Spinning Crane Kick"), S("Tiger Palm") },
}, { S("Touch of Karma", "c"), S("Tiger Palm") }, "Windwalker Monk, Shado-Pan. Raid: Shado-Pan (Flurry Strikes, Zenith). Single target macro; packs: use the AoE macro (Whirling Dragon Punch and Strike of the Windlord first, Spinning Crane Kick as the main spender). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Monk_WW_ShadoPan (Talents button in /ronin). Keys: Shift = Vivify, Alt = Leg Sweep. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Fists of Fury"), S("Spinning Crane Kick"), S("Tiger Palm") },
    { S("Strike of the Windlord"), S("Rising Sun Kick"), S("Spinning Crane Kick"), S("Tiger Palm") },
    { S("Whirling Dragon Punch"), S("Touch of Death"), S("Spinning Crane Kick"), S("Tiger Palm") },
})

Retail.RoninDPS_Feral_Wildstalker = DPS("RoninDPS_Feral_Wildstalker", 103, C_FERAL, {
    { S("Tiger's Fury", "c"), S("Rake", "s"), S("Shred") },
    { S("Feral Frenzy", "c"), S("Frantic Frenzy", "c"), S("Shred") },
    { R("/castsequence reset=6 Shred, Shred, Shred, Rip"), S("Ferocious Bite"), S("Shred") },
    { S("Ferocious Bite"), S("Shred") },
    { S("Rake", "s"), S("Chomp"), S("Shred") },
    { S("Incarnation: Avatar of Ashamane", "c"), S("Berserk", "c"), S("Convoke the Spirits", "c"), S("Tiger's Fury", "c"), S("Shred") },
}, { S("Barkskin", "c"), S("Shred") }, "Feral Druid, Wildstalker. Raid: Wildstalker (Unseen Predator, Patient Custodian). Mythic+: Wildstalker AoE (Rampant Ferocity, Hunger for Battle). The macro shifts into Cat Form by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Regrowth, Alt = Mighty Bash. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Rake", "s"), S("Shred") },
    { R("/castsequence reset=8 Shred, Shred, Shred, Rip, Shred, Shred, Shred, Ferocious Bite"), S("Shred") },
    { S("Tiger's Fury", "c"), S("Berserk", "c"), S("Shred") },
})

Retail.RoninDPS_Feral_Wild_AoE = DPS("RoninDPS_Feral_Wild_AoE", 103, C_FERAL, {
    { S("Tiger's Fury", "c"), S("Primal Wrath"), S("Swipe") },
    { S("Rake", "s"), S("Frantic Frenzy", "c"), S("Swipe") },
    { R("/castsequence reset=6 Swipe, Swipe, Primal Wrath"), S("Ferocious Bite"), S("Swipe") },
    { S("Ferocious Bite"), S("Swipe") },
    { S("Chomp"), S("Swipe") },
    { S("Incarnation: Avatar of Ashamane", "c"), S("Berserk", "c"), S("Convoke the Spirits", "c"), S("Tiger's Fury", "c"), S("Swipe") },
}, { S("Barkskin", "c"), S("Swipe") }, "Feral Druid, Wildstalker. Raid: Wildstalker (Unseen Predator, Patient Custodian). Mythic+: Wildstalker AoE (Rampant Ferocity, Hunger for Battle). The macro shifts into Cat Form by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Feral_Wildstalker (Talents button in /ronin). Keys: Shift = Regrowth, Alt = Mighty Bash. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Rake", "s"), S("Swipe") },
    { R("/castsequence reset=8 Swipe, Swipe, Swipe, Primal Wrath"), S("Swipe") },
    { S("Tiger's Fury", "c"), S("Berserk", "c"), S("Swipe") },
})

Retail.RoninDPS_Feral_Claw = DPS("RoninDPS_Feral_Claw", 103, C_FERAL, {
    { S("Tiger's Fury", "c"), S("Rake", "s"), S("Shred") },
    { S("Feral Frenzy", "c"), S("Frantic Frenzy", "c"), S("Shred") },
    { R("/castsequence reset=6 Shred, Shred, Shred, Rip"), S("Ferocious Bite"), S("Shred") },
    { S("Ferocious Bite"), S("Shred") },
    { S("Rake", "s"), S("Shred") },
    { S("Incarnation: Avatar of Ashamane", "c"), S("Berserk", "c"), S("Convoke the Spirits", "c"), S("Tiger's Fury", "c"), S("Shred") },
}, { S("Barkskin", "c"), S("Shred") }, "Feral Druid, Druid of the Claw. Mythic+ and Raid: Druid of the Claw (Ravage replaces Ferocious Bite when it procs, Frantic Frenzy, Primal Wrath on packs). The macro shifts into Cat Form by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Regrowth, Alt = Mighty Bash. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Rake", "s"), S("Shred") },
    { R("/castsequence reset=8 Shred, Shred, Shred, Rip, Shred, Shred, Shred, Ferocious Bite"), S("Shred") },
    { S("Tiger's Fury", "c"), S("Berserk", "c"), S("Shred") },
})

Retail.RoninDPS_Feral_Claw_AoE = DPS("RoninDPS_Feral_Claw_AoE", 103, C_FERAL, {
    { S("Tiger's Fury", "c"), S("Primal Wrath"), S("Swipe") },
    { S("Rake", "s"), S("Frantic Frenzy", "c"), S("Swipe") },
    { R("/castsequence reset=6 Swipe, Swipe, Primal Wrath"), S("Ferocious Bite"), S("Swipe") },
    { S("Ferocious Bite"), S("Swipe") },
    { S("Primal Wrath"), S("Swipe") },
    { S("Incarnation: Avatar of Ashamane", "c"), S("Berserk", "c"), S("Convoke the Spirits", "c"), S("Tiger's Fury", "c"), S("Swipe") },
}, { S("Barkskin", "c"), S("Swipe") }, "Feral Druid, Druid of the Claw. Mythic+ and Raid: Druid of the Claw (Ravage replaces Ferocious Bite when it procs, Frantic Frenzy, Primal Wrath on packs). The macro shifts into Cat Form by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Feral_Claw (Talents button in /ronin). Keys: Shift = Regrowth, Alt = Mighty Bash. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Rake", "s"), S("Swipe") },
    { R("/castsequence reset=8 Swipe, Swipe, Swipe, Primal Wrath"), S("Swipe") },
    { S("Tiger's Fury", "c"), S("Berserk", "c"), S("Swipe") },
})

Retail.RoninDPS_Balance_Keeper = DPS("RoninDPS_Balance_Keeper", 102, C_BAL, {
    { S("Moonfire", "s"), S("Sunfire", "s"), S("Wrath") },
    { S("Force of Nature", "c"), S("Fury of Elune", "c"), S("Starsurge"), S("Wrath") },
    { S("Solar Eclipse"), S("Starsurge"), S("Wrath") },
    { S("Starsurge"), S("Wrath") },
    { S("Solar Eclipse"), S("Wrath") },
    { S("Celestial Alignment", "c"), S("Convoke the Spirits", "c"), S("Wrath") },
}, { S("Barkskin", "c"), S("Wrath") }, "Balance Druid, Keeper of the Grove. Raid single target: Keeper of the Grove (Force of Nature, Fury of Elune, Starsurge). The macro shifts into Moonkin Form by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Regrowth, Alt = Mighty Bash. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Moonfire", "s"), S("Sunfire", "s"), S("Wrath") },
    { S("Solar Eclipse"), S("Lunar Eclipse"), S("Starsurge"), S("Wrath") },
    { S("Celestial Alignment", "c"), S("Starsurge"), S("Wrath") },
})

Retail.RoninDPS_Bal_Keeper_AoE = DPS("RoninDPS_Bal_Keeper_AoE", 102, C_BAL, {
    { S("Sunfire", "s"), S("Starfall"), S("Wrath") },
    { S("Force of Nature", "c"), S("Starfall"), S("Wrath") },
    { S("Solar Eclipse"), S("Starfall"), S("Wrath") },
    { S("Moonfire", "s"), S("Starfall"), S("Wrath") },
    { S("Starfall"), S("Wrath") },
    { S("Celestial Alignment", "c"), S("Convoke the Spirits", "c"), S("Starfall"), S("Starfire") },
}, { S("Barkskin", "c"), S("Starfire") }, "Balance Druid, Keeper of the Grove. Raid single target: Keeper of the Grove (Force of Nature, Fury of Elune, Starsurge). The macro shifts into Moonkin Form by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Balance_Keeper (Talents button in /ronin). Keys: Shift = Regrowth, Alt = Mighty Bash. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Sunfire", "s"), S("Moonfire", "s"), S("Starfire") },
    { S("Solar Eclipse"), S("Lunar Eclipse"), S("Starfall"), S("Starfire") },
    { S("Celestial Alignment", "c"), S("Starfall"), S("Starfire") },
})

Retail.RoninDPS_Balance_Elune = DPS("RoninDPS_Balance_Elune", 102, C_BAL, {
    { S("Moonfire", "s"), S("Sunfire", "s"), S("Starfire") },
    { S("Fury of Elune", "c"), S("Starsurge"), S("Starfire") },
    { S("Lunar Eclipse"), S("Starsurge"), S("Starfire") },
    { S("Starsurge"), S("Starfire") },
    { S("Lunar Eclipse"), S("Starfire") },
    { S("Incarnation: Chosen of Elune", "c"), S("Convoke the Spirits", "c"), S("Starfire") },
}, { S("Barkskin", "c"), S("Wrath") }, "Balance Druid, Elune's Chosen. Mythic+ and Delve: Elune's Chosen (Lunar Calling, Ascendant Eclipses, Fury of Elune). The macro shifts into Moonkin Form by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Regrowth, Alt = Mighty Bash. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Moonfire", "s"), S("Sunfire", "s"), S("Wrath") },
    { S("Solar Eclipse"), S("Lunar Eclipse"), S("Starsurge"), S("Wrath") },
    { S("Celestial Alignment", "c"), S("Starsurge"), S("Wrath") },
})

Retail.RoninDPS_Bal_Elune_AoE = DPS("RoninDPS_Bal_Elune_AoE", 102, C_BAL, {
    { S("Sunfire", "s"), S("Starfall"), S("Starfire") },
    { S("Fury of Elune", "c"), S("Starfall"), S("Starfire") },
    { S("Lunar Eclipse"), S("Starfall"), S("Starfire") },
    { S("Moonfire", "s"), S("Starfall"), S("Starfire") },
    { S("Starfall"), S("Starfire") },
    { S("Incarnation: Chosen of Elune", "c"), S("Convoke the Spirits", "c"), S("Starfall"), S("Starfire") },
}, { S("Barkskin", "c"), S("Starfire") }, "Balance Druid, Elune's Chosen. Mythic+ and Delve: Elune's Chosen (Lunar Calling, Ascendant Eclipses, Fury of Elune). The macro shifts into Moonkin Form by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Balance_Elune (Talents button in /ronin). Keys: Shift = Regrowth, Alt = Mighty Bash. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Sunfire", "s"), S("Moonfire", "s"), S("Starfire") },
    { S("Solar Eclipse"), S("Lunar Eclipse"), S("Starfall"), S("Starfire") },
    { S("Celestial Alignment", "c"), S("Starfall"), S("Starfire") },
})

Retail.RoninDPS_Rogue_Assa_Fateb = DPS("RoninDPS_Rogue_Assa_Fateb", 259, C_ROG, {
    { R("/castsequence [nomod] reset=16/target Garrote, Null, Null"), S("Mutilate") },
    { S("Envenom"), S("Mutilate") },
    { R("/castsequence [nomod] reset=20/target Rupture, Null, Null"), S("Kingsbane"), S("Envenom"), S("Mutilate") },
    { S("Shiv"), S("Mutilate") },
    { S("Envenom"), S("Mutilate") },
    { S("Deathmark", "c"), S("Thistle Tea", "c"), S("Kingsbane"), S("Envenom"), S("Mutilate") },
}, { S("Evasion", "c"), S("Mutilate") }, "Assassination Rogue, Fatebound. Garrote and Rupture kept up, Mutilate builds, Envenom as the finisher, Kingsbane and Shiv on cooldown, Deathmark and Thistle Tea as cooldowns. AoE: Fan of Knives builds, Crimson Tempest spreads the bleed. Stealth openers (Ambush, Vanish for Improved Garrote) and your poisons by hand. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Crimson Vial, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=16/target Garrote, Null, Null"), S("Mutilate") },
    { S("Envenom"), S("Mutilate") },
    { R("/castsequence [nomod] reset=20/target Rupture, Null, Null"), S("Envenom"), S("Mutilate") },
    { S("Deathmark", "c"), S("Envenom"), S("Mutilate") },
})

Retail.RoninDPS_Rogue_Assa_FB_AoE = DPS("RoninDPS_Rogue_Assa_FB_AoE", 259, C_ROG, {
    { R("/castsequence [nomod] reset=16/target Garrote, Null, Null"), S("Fan of Knives") },
    { S("Crimson Tempest"), S("Fan of Knives") },
    { R("/castsequence [nomod] reset=20/target Rupture, Null, Null"), S("Kingsbane"), S("Envenom"), S("Fan of Knives") },
    { S("Shiv"), S("Fan of Knives") },
    { S("Envenom"), S("Fan of Knives") },
    { S("Deathmark", "c"), S("Thistle Tea", "c"), S("Kingsbane"), S("Crimson Tempest"), S("Fan of Knives") },
}, { S("Evasion", "c"), S("Fan of Knives") }, "Assassination Rogue, Fatebound. Garrote and Rupture kept up, Mutilate builds, Envenom as the finisher, Kingsbane and Shiv on cooldown, Deathmark and Thistle Tea as cooldowns. AoE: Fan of Knives builds, Crimson Tempest spreads the bleed. Stealth openers (Ambush, Vanish for Improved Garrote) and your poisons by hand. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Rogue_Assa_Fateb (Talents button in /ronin). Keys: Shift = Crimson Vial, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=16/target Garrote, Null, Null"), S("Fan of Knives") },
    { S("Crimson Tempest"), S("Fan of Knives") },
    { R("/castsequence [nomod] reset=20/target Rupture, Null, Null"), S("Envenom"), S("Fan of Knives") },
    { S("Deathmark", "c"), S("Fan of Knives") },
})

Retail.RoninDPS_Rogue_Out_Trickst = DPS("RoninDPS_Rogue_Out_Trickst", 260, C_ROG, {
    { S("Roll the Bones"), S("Between the Eyes"), S("Dispatch"), S("Sinister Strike") },
    { S("Sinister Strike") },
    { S("Blade Rush"), S("Between the Eyes"), S("Dispatch"), S("Sinister Strike") },
    { S("Keep It Rolling"), S("Pistol Shot"), S("Sinister Strike") },
    { S("Dispatch"), S("Sinister Strike") },
    { S("Adrenaline Rush", "c"), S("Killing Spree", "c"), S("Preparation", "c"), S("Between the Eyes"), S("Sinister Strike") },
}, { S("Evasion", "c"), S("Sinister Strike") }, "Outlaw Rogue, Trickster. Roll the Bones and Keep It Rolling, Sinister Strike builds, Between the Eyes and Dispatch (Coup de Grace when it is charged) as finishers, Blade Rush, Pistol Shot on Opportunity, Adrenaline Rush with Killing Spree. AoE: Blade Flurry first. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Crimson Vial, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Roll the Bones"), S("Between the Eyes"), S("Dispatch"), S("Sinister Strike") },
    { S("Pistol Shot"), S("Sinister Strike") },
    { S("Dispatch"), S("Sinister Strike") },
    { S("Adrenaline Rush", "c"), S("Sinister Strike") },
})

Retail.RoninDPS_Rogue_Out_Trick_AoE = DPS("RoninDPS_Rogue_Out_Trick_AoE", 260, C_ROG, {
    { S("Blade Flurry"), S("Roll the Bones"), S("Between the Eyes"), S("Sinister Strike") },
    { S("Sinister Strike") },
    { S("Blade Rush"), S("Blade Flurry"), S("Dispatch"), S("Sinister Strike") },
    { S("Keep It Rolling"), S("Pistol Shot"), S("Sinister Strike") },
    { S("Dispatch"), S("Sinister Strike") },
    { S("Adrenaline Rush", "c"), S("Killing Spree", "c"), S("Preparation", "c"), S("Between the Eyes"), S("Sinister Strike") },
}, { S("Evasion", "c"), S("Sinister Strike") }, "Outlaw Rogue, Trickster. Roll the Bones and Keep It Rolling, Sinister Strike builds, Between the Eyes and Dispatch (Coup de Grace when it is charged) as finishers, Blade Rush, Pistol Shot on Opportunity, Adrenaline Rush with Killing Spree. AoE: Blade Flurry first. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Rogue_Out_Trickst (Talents button in /ronin). Keys: Shift = Crimson Vial, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Blade Flurry"), S("Roll the Bones"), S("Sinister Strike") },
    { S("Between the Eyes"), S("Dispatch"), S("Sinister Strike") },
    { S("Dispatch"), S("Sinister Strike") },
    { S("Adrenaline Rush", "c"), S("Sinister Strike") },
})

Retail.RoninDPS_Rogue_Sub_Trickst = DPS("RoninDPS_Rogue_Sub_Trickst", 261, C_ROG, {
    { S("Shadowstrike"), S("Eviscerate"), S("Backstab") },
    { S("Backstab") },
    { S("Secret Technique"), S("Eviscerate"), S("Shadowstrike"), S("Backstab") },
    { S("Backstab") },
    { S("Goremaw's Bite"), S("Eviscerate"), S("Backstab") },
    { S("Shadow Blades", "c"), S("Shadow Dance", "c"), S("Shadowstrike"), S("Backstab") },
}, { S("Evasion", "c"), S("Backstab") }, "Subtlety Rogue, Trickster. Shadow Dance and Shadow Blades as cooldowns, Shadowstrike in Shadow Dance, Backstab outside, Secret Technique, Eviscerate (Coup de Grace when it is charged) as the finisher. AoE: Shuriken Storm and Black Powder. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Crimson Vial, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Shadowstrike"), S("Eviscerate"), S("Backstab") },
    { S("Backstab") },
    { S("Secret Technique"), S("Eviscerate"), S("Backstab") },
    { S("Shadow Dance", "c"), S("Shadowstrike"), S("Backstab") },
})

Retail.RoninDPS_Rogue_Sub_Trick_AoE = DPS("RoninDPS_Rogue_Sub_Trick_AoE", 261, C_ROG, {
    { S("Shadowstrike"), S("Black Powder"), S("Shuriken Storm") },
    { S("Shuriken Storm") },
    { S("Secret Technique"), S("Black Powder"), S("Shadowstrike"), S("Shuriken Storm") },
    { S("Shuriken Storm") },
    { S("Goremaw's Bite"), S("Black Powder"), S("Shuriken Storm") },
    { S("Shadow Blades", "c"), S("Shadow Dance", "c"), S("Shadowstrike"), S("Shuriken Storm") },
}, { S("Evasion", "c"), S("Shuriken Storm") }, "Subtlety Rogue, Trickster. Shadow Dance and Shadow Blades as cooldowns, Shadowstrike in Shadow Dance, Backstab outside, Secret Technique, Eviscerate (Coup de Grace when it is charged) as the finisher. AoE: Shuriken Storm and Black Powder. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Rogue_Sub_Trickst (Talents button in /ronin). Keys: Shift = Crimson Vial, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Shadowstrike"), S("Black Powder"), S("Shuriken Storm") },
    { S("Shuriken Storm") },
    { S("Secret Technique"), S("Black Powder"), S("Shuriken Storm") },
    { S("Shadow Dance", "c"), S("Shuriken Storm") },
})

Retail.RoninDPS_Rogue_Sub_Deathst = DPS("RoninDPS_Rogue_Sub_Deathst", 261, C_ROG, {
    { S("Shadowstrike"), S("Eviscerate"), S("Backstab") },
    { S("Backstab") },
    { S("Secret Technique"), S("Eviscerate"), S("Shadowstrike"), S("Backstab") },
    { S("Backstab") },
    { S("Goremaw's Bite"), S("Eviscerate"), S("Backstab") },
    { S("Shadow Blades", "c"), S("Shadow Dance", "c"), S("Shadowstrike"), S("Backstab") },
}, { S("Evasion", "c"), S("Backstab") }, "Subtlety Rogue, Deathstalker. Deathstalker's Mark from your Stealth opener, Shadow Dance and Shadow Blades, Shadowstrike in Shadow Dance, Secret Technique, Eviscerate as the finisher. AoE: Shuriken Storm and Black Powder. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Crimson Vial, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Shadowstrike"), S("Eviscerate"), S("Backstab") },
    { S("Backstab") },
    { S("Secret Technique"), S("Eviscerate"), S("Backstab") },
    { S("Shadow Dance", "c"), S("Shadowstrike"), S("Backstab") },
})

Retail.RoninDPS_Rogue_Sub_DS_AoE = DPS("RoninDPS_Rogue_Sub_DS_AoE", 261, C_ROG, {
    { S("Shadowstrike"), S("Black Powder"), S("Shuriken Storm") },
    { S("Shuriken Storm") },
    { S("Secret Technique"), S("Black Powder"), S("Shadowstrike"), S("Shuriken Storm") },
    { S("Shuriken Storm") },
    { S("Goremaw's Bite"), S("Black Powder"), S("Shuriken Storm") },
    { S("Shadow Blades", "c"), S("Shadow Dance", "c"), S("Shadowstrike"), S("Shuriken Storm") },
}, { S("Evasion", "c"), S("Shuriken Storm") }, "Subtlety Rogue, Deathstalker. Deathstalker's Mark from your Stealth opener, Shadow Dance and Shadow Blades, Shadowstrike in Shadow Dance, Secret Technique, Eviscerate as the finisher. AoE: Shuriken Storm and Black Powder. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Rogue_Sub_Deathst (Talents button in /ronin). Keys: Shift = Crimson Vial, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Shadowstrike"), S("Black Powder"), S("Shuriken Storm") },
    { S("Shuriken Storm") },
    { S("Secret Technique"), S("Black Powder"), S("Shuriken Storm") },
    { S("Shadow Dance", "c"), S("Shuriken Storm") },
})

Retail.RoninDPS_Aff_Hellcaller = DPS("RoninDPS_Aff_Hellcaller", 265, C_LOCKA, {
    { S("Haunt"), S("Summon Darkglare", "c"), S("Malevolence", "c"), S("Shadow Bolt") },
    { S("Agony", "s"), S("Wither", "s"), S("Shadow Bolt") },
    { S("Unstable Affliction"), S("Malevolence", "c"), S("Malefic Grasp") },
    { S("Unstable Affliction"), S("Drain Soul"), S("Shadow Bolt") },
    { S("Drain Soul"), S("Shadow Bolt") },
    { R("/cast [nopet,nocombat]Summon Felhunter"), S("Summon Darkglare", "c"), S("Malevolence", "c"), S("Haunt"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Affliction Warlock, Hellcaller. Wither replaces Corruption, Malevolence with Summon Darkglare. Hellcaller hero tree; Raid single target Haunt, Unstable Affliction, Malefic Grasp; Mythic+ Seed of Corruption. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Agony", "s"), S("Shadow Bolt") },
    { S("Corruption", "s"), S("Wither", "s"), S("Shadow Bolt") },
    { S("Unstable Affliction"), S("Haunt"), S("Shadow Bolt") },
    { S("Summon Darkglare", "c"), S("Malefic Grasp"), S("Shadow Bolt") },
    { S("Drain Soul"), S("Shadow Bolt") },
})

Retail.RoninDPS_Aff_Hellcaller_AoE = DPS("RoninDPS_Aff_Hellcaller_AoE", 265, C_LOCKA, {
    { S("Haunt"), S("Summon Darkglare", "c"), S("Malevolence", "c"), S("Shadow Bolt") },
    { S("Seed of Corruption"), S("Malevolence", "c"), S("Unstable Affliction"), S("Shadow Bolt") },
    { S("Agony", "s"), S("Wither", "s"), S("Shadow Bolt") },
    { S("Seed of Corruption"), S("Unstable Affliction"), S("Shadow Bolt") },
    { S("Shadow Bolt"), S("Drain Soul") },
    { R("/cast [nopet,nocombat]Summon Felhunter"), S("Summon Darkglare", "c"), S("Malevolence", "c"), S("Haunt"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Affliction Warlock, Hellcaller. Wither replaces Corruption, Malevolence with Summon Darkglare. Hellcaller hero tree; Raid single target Haunt, Unstable Affliction, Malefic Grasp; Mythic+ Seed of Corruption. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Aff_Hellcaller (Talents button in /ronin). Keys: Shift = Drain Life, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Agony", "s"), S("Seed of Corruption"), S("Shadow Bolt") },
    { S("Corruption", "s"), S("Seed of Corruption"), S("Shadow Bolt") },
    { S("Haunt"), S("Summon Darkglare", "c"), S("Seed of Corruption"), S("Shadow Bolt") },
    { S("Shadow Bolt"), S("Drain Soul") },
})

Retail.RoninDPS_Aff_SoulHarvester = DPS("RoninDPS_Aff_SoulHarvester", 265, C_LOCKA, {
    { S("Haunt"), S("Summon Darkglare", "c"), S("Dark Harvest", "c"), S("Shadow Bolt") },
    { S("Agony", "s"), S("Corruption", "s"), S("Shadow Bolt") },
    { S("Unstable Affliction"), S("Dark Harvest"), S("Shadow Bolt") },
    { S("Dark Harvest"), S("Unstable Affliction"), S("Drain Soul") },
    { S("Drain Soul"), S("Shadow Bolt") },
    { R("/cast [nopet,nocombat]Summon Felhunter"), S("Summon Darkglare", "c"), S("Dark Harvest", "c"), S("Haunt"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Affliction Warlock, Soul Harvester. Dark Harvest when you are out of shards. Soul Harvester hero tree; Raid single target Haunt, Unstable Affliction; Mythic+ Seed of Corruption. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Agony", "s"), S("Shadow Bolt") },
    { S("Corruption", "s"), S("Wither", "s"), S("Shadow Bolt") },
    { S("Unstable Affliction"), S("Haunt"), S("Shadow Bolt") },
    { S("Summon Darkglare", "c"), S("Malefic Grasp"), S("Shadow Bolt") },
    { S("Drain Soul"), S("Shadow Bolt") },
})

Retail.RoninDPS_Aff_SoulHarv_AoE = DPS("RoninDPS_Aff_SoulHarv_AoE", 265, C_LOCKA, {
    { S("Haunt"), S("Summon Darkglare", "c"), S("Dark Harvest", "c"), S("Shadow Bolt") },
    { S("Seed of Corruption"), S("Dark Harvest"), S("Unstable Affliction"), S("Shadow Bolt") },
    { S("Agony", "s"), S("Corruption", "s"), S("Shadow Bolt") },
    { S("Seed of Corruption"), S("Unstable Affliction"), S("Shadow Bolt") },
    { S("Shadow Bolt"), S("Drain Soul") },
    { R("/cast [nopet,nocombat]Summon Felhunter"), S("Summon Darkglare", "c"), S("Dark Harvest", "c"), S("Haunt"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Affliction Warlock, Soul Harvester. Dark Harvest when you are out of shards. Soul Harvester hero tree; Raid single target Haunt, Unstable Affliction; Mythic+ Seed of Corruption. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Aff_SoulHarvester (Talents button in /ronin). Keys: Shift = Drain Life, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Agony", "s"), S("Seed of Corruption"), S("Shadow Bolt") },
    { S("Corruption", "s"), S("Seed of Corruption"), S("Shadow Bolt") },
    { S("Haunt"), S("Summon Darkglare", "c"), S("Seed of Corruption"), S("Shadow Bolt") },
    { S("Shadow Bolt"), S("Drain Soul") },
})

Retail.RoninDPS_Demo_Diabolist = DPS("RoninDPS_Demo_Diabolist", 266, C_DEMO, {
    { S("Call Dreadstalkers"), S("Power Siphon"), S("Shadow Bolt") },
    { S("Hand of Gul'dan"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Demonbolt"), S("Hand of Gul'dan"), S("Shadow Bolt") },
    { S("Grimoire: Fel Ravager", "c"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Grimoire: Imp Lord", "c"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Summon Demonic Tyrant", "c"), S("Summon Vilefiend", "c"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Demonology Warlock, Diabolist. Shadow Bolt builds shards, Hand of Gul'dan at 3+, Demonbolt on Demonic Core. Diabolist hero tree, Summon Demonic Tyrant. The macro summons your Felguard. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Alt = Shadowfury. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Call Dreadstalkers"), S("Power Siphon"), S("Shadow Bolt") },
    { S("Hand of Gul'dan"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Summon Demonic Tyrant", "c"), S("Shadow Bolt") },
})

Retail.RoninDPS_Demo_Diab_AoE = DPS("RoninDPS_Demo_Diab_AoE", 266, C_DEMO, {
    { S("Call Dreadstalkers"), S("Summon Demonic Tyrant", "c"), S("Shadow Bolt") },
    { S("Implosion"), S("Hand of Gul'dan"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Demonbolt"), S("Hand of Gul'dan"), S("Shadow Bolt") },
    { S("Grimoire: Fel Ravager", "c"), S("Grimoire: Imp Lord", "c"), S("Shadow Bolt") },
    { S("Shadow Bolt"), S("Demonbolt") },
    { S("Dominion of Argus", "c"), S("Summon Vilefiend", "c"), S("Implosion"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Demonology Warlock, Diabolist. Shadow Bolt builds shards, Hand of Gul'dan at 3+, Demonbolt on Demonic Core. Diabolist hero tree, Summon Demonic Tyrant. The macro summons your Felguard. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Demo_Diabolist (Talents button in /ronin). Keys: Shift = Drain Life, Alt = Shadowfury. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Call Dreadstalkers"), S("Implosion"), S("Shadow Bolt") },
    { S("Hand of Gul'dan"), S("Implosion"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Summon Demonic Tyrant", "c"), S("Shadow Bolt") },
})

Retail.RoninDPS_Demo_SoulHarvester = DPS("RoninDPS_Demo_SoulHarvester", 266, C_DEMO, {
    { S("Call Dreadstalkers"), S("Power Siphon"), S("Shadow Bolt") },
    { S("Hand of Gul'dan"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Demonbolt"), S("Hand of Gul'dan"), S("Shadow Bolt") },
    { S("Grimoire: Fel Ravager", "c"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Grimoire: Imp Lord", "c"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Summon Demonic Tyrant", "c"), S("Summon Vilefiend", "c"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Demonology Warlock, Soul Harvester. Dreadstalkers, Hand of Gul'dan and Demonbolt, Tyrant on cooldown. Soul Harvester hero tree. The macro summons your Felguard. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Alt = Shadowfury. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Call Dreadstalkers"), S("Power Siphon"), S("Shadow Bolt") },
    { S("Hand of Gul'dan"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Summon Demonic Tyrant", "c"), S("Shadow Bolt") },
})

Retail.RoninDPS_Demo_SoulH_AoE = DPS("RoninDPS_Demo_SoulH_AoE", 266, C_DEMO, {
    { S("Call Dreadstalkers"), S("Summon Demonic Tyrant", "c"), S("Shadow Bolt") },
    { S("Implosion"), S("Hand of Gul'dan"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Demonbolt"), S("Hand of Gul'dan"), S("Shadow Bolt") },
    { S("Grimoire: Fel Ravager", "c"), S("Grimoire: Imp Lord", "c"), S("Shadow Bolt") },
    { S("Shadow Bolt"), S("Demonbolt") },
    { S("Dominion of Argus", "c"), S("Summon Vilefiend", "c"), S("Implosion"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Demonology Warlock, Soul Harvester. Dreadstalkers, Hand of Gul'dan and Demonbolt, Tyrant on cooldown. Soul Harvester hero tree. The macro summons your Felguard. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Demo_SoulHarvester (Talents button in /ronin). Keys: Shift = Drain Life, Alt = Shadowfury. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Call Dreadstalkers"), S("Implosion"), S("Shadow Bolt") },
    { S("Hand of Gul'dan"), S("Implosion"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Summon Demonic Tyrant", "c"), S("Shadow Bolt") },
})

Retail.RoninDPS_Destro_Hellcaller = DPS("RoninDPS_Destro_Hellcaller", 267, C_LOCKD, {
    { S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { S("Wither", "s"), S("Immolate", "s"), S("Incinerate") },
    { S("Shadowburn"), S("Chaos Bolt"), S("Soul Fire"), S("Incinerate") },
    { S("Conflagrate"), S("Soul Fire"), S("Incinerate") },
    { S("Chaos Bolt"), S("Incinerate") },
    { R("/cast [nopet,nocombat]Summon Imp"), S("Summon Infernal", "c"), S("Malevolence", "c"), S("Soul Fire"), S("Incinerate") },
}, { S("Unending Resolve", "c"), S("Incinerate") }, "Destruction Warlock, Hellcaller. Wither, Malevolence on cooldown, Chaos Bolt and Soul Fire. Hellcaller hero tree, Summon Infernal; AoE: Rain of Fire (cast at your cursor), Cataclysm. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Immolate", "s"), S("Incinerate") },
    { S("Wither", "s"), S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { S("Soul Fire"), S("Chaos Bolt"), S("Incinerate") },
    { S("Summon Infernal", "c"), S("Conflagrate"), S("Incinerate") },
})

Retail.RoninDPS_Destro_Hell_AoE = DPS("RoninDPS_Destro_Hell_AoE", 267, C_LOCKD, {
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { S("Wither", "s"), S("Immolate", "s"), S("Incinerate") },
    { S("Shadowburn"), S("Cataclysm"), S("Conflagrate"), S("Incinerate") },
    { S("Chaos Bolt"), S("Incinerate") },
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Incinerate") },
    { R("/cast [nopet,nocombat]Summon Imp"), S("Summon Infernal", "c"), S("Malevolence", "c"), S("Soul Fire"), S("Incinerate") },
}, { S("Unending Resolve", "c"), S("Incinerate") }, "Destruction Warlock, Hellcaller. Wither, Malevolence on cooldown, Chaos Bolt and Soul Fire. Hellcaller hero tree, Summon Infernal; AoE: Rain of Fire (cast at your cursor), Cataclysm. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Destro_Hellcaller (Talents button in /ronin). Keys: Shift = Drain Life, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Immolate", "s"), S("Incinerate") },
    { S("Wither", "s"), R("/cast [nochanneling,@cursor]Rain of Fire"), S("Incinerate") },
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { S("Incinerate") },
})

Retail.RoninDPS_Destro_Diabolist = DPS("RoninDPS_Destro_Diabolist", 267, C_LOCKD, {
    { S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { S("Immolate", "s"), S("Conflagrate"), S("Incinerate") },
    { S("Shadowburn"), S("Chaos Bolt"), S("Soul Fire"), S("Incinerate") },
    { S("Conflagrate"), S("Soul Fire"), S("Incinerate") },
    { S("Chaos Bolt"), S("Incinerate") },
    { R("/cast [nopet,nocombat]Summon Imp"), S("Summon Infernal", "c"), S("Ruination"), S("Soul Fire"), S("Incinerate") },
}, { S("Unending Resolve", "c"), S("Incinerate") }, "Destruction Warlock, Diabolist. Immolate, Chaos Bolt for Demonic Art, Ruination with Infernal. Diabolist hero tree; AoE: Rain of Fire (cast at your cursor), Cataclysm. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Immolate", "s"), S("Incinerate") },
    { S("Wither", "s"), S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { S("Soul Fire"), S("Chaos Bolt"), S("Incinerate") },
    { S("Summon Infernal", "c"), S("Conflagrate"), S("Incinerate") },
})

Retail.RoninDPS_Destro_Diab_AoE = DPS("RoninDPS_Destro_Diab_AoE", 267, C_LOCKD, {
    { S("Chaos Bolt"), R("/cast [nochanneling,@cursor]Rain of Fire"), S("Conflagrate"), S("Incinerate") },
    { S("Immolate", "s"), S("Conflagrate"), S("Cataclysm"), S("Incinerate") },
    { S("Shadowburn"), S("Conflagrate"), S("Cataclysm"), S("Incinerate") },
    { S("Chaos Bolt"), S("Incinerate") },
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Incinerate") },
    { R("/cast [nopet,nocombat]Summon Imp"), S("Summon Infernal", "c"), S("Ruination"), S("Soul Fire"), S("Incinerate") },
}, { S("Unending Resolve", "c"), S("Incinerate") }, "Destruction Warlock, Diabolist. Immolate, Chaos Bolt for Demonic Art, Ruination with Infernal. Diabolist hero tree; AoE: Rain of Fire (cast at your cursor), Cataclysm. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Destro_Diabolist (Talents button in /ronin). Keys: Shift = Drain Life, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Immolate", "s"), S("Incinerate") },
    { S("Wither", "s"), R("/cast [nochanneling,@cursor]Rain of Fire"), S("Incinerate") },
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { S("Incinerate") },
})

Retail.RoninDPS_Frost_Spellslinger = DPS("RoninDPS_Frost_Spellslinger", 64, C_MAGI, {
    { S("Glacial Spike"), S("Frozen Orb", "c"), S("Flurry"), S("Frostbolt") },
    { S("Flurry"), S("Frozen Orb", "c"), S("Frostbolt"), S("Ice Lance") },
    { S("Ray of Frost"), S("Glacial Spike"), S("Flurry"), S("Frostbolt"), S("Ice Lance") },
    { S("Ice Lance"), S("Frostbolt") },
    { S("Frostbolt"), S("Ice Lance") },
    { S("Ray of Frost", "c"), S("Frozen Orb", "c"), S("Frostbolt") },
}, { S("Mirror Image", "c"), S("Frostbolt") }, "Frost Mage, Spellslinger. Flurry on Brain Freeze, Ice Lance on Fingers of Frost, Glacial Spike, Ray of Frost. Spellslinger hero tree; AoE: Blizzard (cast at your cursor). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Ice Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Flurry"), S("Frozen Orb", "c"), S("Glacial Spike"), S("Frostbolt") },
    { S("Ray of Frost"), S("Ice Lance") },
    { S("Frostbolt"), S("Frostfire Bolt"), S("Ice Lance") },
})

Retail.RoninDPS_Frost_Spell_AoE = DPS("RoninDPS_Frost_Spell_AoE", 64, C_MAGI, {
    { S("Glacial Spike"), S("Frozen Orb", "c"), S("Flurry"), S("Frostbolt") },
    { R("/cast [nochanneling,@cursor]Blizzard"), S("Flurry"), S("Frostbolt") },
    { S("Ray of Frost"), S("Glacial Spike"), S("Frostbolt"), S("Ice Lance") },
    { S("Ice Lance"), S("Frostbolt") },
    { S("Frostbolt"), S("Ice Lance") },
    { S("Ray of Frost", "c"), S("Frozen Orb", "c"), S("Frostbolt") },
}, { S("Mirror Image", "c"), S("Frostbolt") }, "Frost Mage, Spellslinger. Flurry on Brain Freeze, Ice Lance on Fingers of Frost, Glacial Spike, Ray of Frost. Spellslinger hero tree; AoE: Blizzard (cast at your cursor). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Frost_Spellslinger (Talents button in /ronin). Keys: Shift = Ice Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/cast [nochanneling,@cursor]Blizzard"), S("Flurry"), S("Frozen Orb", "c"), S("Frostbolt") },
    { S("Glacial Spike"), S("Ray of Frost"), S("Ice Lance") },
    { S("Frostbolt"), S("Frostfire Bolt"), S("Ice Lance") },
})

Retail.RoninDPS_Frost_Frostfire = DPS("RoninDPS_Frost_Frostfire", 64, C_MAGI, {
    { S("Glacial Spike"), S("Comet Storm"), S("Frozen Orb", "c"), S("Frostfire Bolt") },
    { S("Flurry"), S("Frozen Orb", "c"), S("Frostfire Bolt"), S("Ice Lance") },
    { S("Ray of Frost"), S("Glacial Spike"), S("Flurry"), S("Frostfire Bolt"), S("Ice Lance") },
    { S("Ice Lance"), S("Frostfire Bolt") },
    { S("Frostfire Bolt"), S("Ice Lance") },
    { S("Comet Storm", "c"), S("Frozen Orb", "c"), S("Frostfire Bolt") },
}, { S("Mirror Image", "c"), S("Frostbolt") }, "Frost Mage, Frostfire. Glacial Spike then Comet Storm, Frostfire Bolt as filler. Frostfire hero tree. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Ice Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Flurry"), S("Frozen Orb", "c"), S("Glacial Spike"), S("Frostbolt") },
    { S("Ray of Frost"), S("Ice Lance") },
    { S("Frostbolt"), S("Frostfire Bolt"), S("Ice Lance") },
})

Retail.RoninDPS_Frost_FF_AoE = DPS("RoninDPS_Frost_FF_AoE", 64, C_MAGI, {
    { S("Glacial Spike"), S("Comet Storm"), S("Frozen Orb", "c"), S("Frostfire Bolt") },
    { S("Flurry"), S("Frozen Orb", "c"), S("Frostfire Bolt"), S("Ice Lance") },
    { S("Comet Storm"), S("Glacial Spike"), S("Flurry"), S("Frostfire Bolt"), S("Ice Lance") },
    { S("Ice Lance"), S("Frostfire Bolt") },
    { S("Frostfire Bolt"), S("Ice Lance") },
    { S("Comet Storm", "c"), S("Frozen Orb", "c"), S("Frostfire Bolt") },
}, { S("Mirror Image", "c"), S("Frostbolt") }, "Frost Mage, Frostfire. Glacial Spike then Comet Storm, Frostfire Bolt as filler. Frostfire hero tree. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Frost_Frostfire (Talents button in /ronin). Keys: Shift = Ice Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/cast [nochanneling,@cursor]Blizzard"), S("Flurry"), S("Frozen Orb", "c"), S("Frostbolt") },
    { S("Glacial Spike"), S("Ray of Frost"), S("Ice Lance") },
    { S("Frostbolt"), S("Frostfire Bolt"), S("Ice Lance") },
})

Retail.RoninDPS_Fire_Frostfire = DPS("RoninDPS_Fire_Frostfire", 63, C_MAGF, {
    { S("Combustion", "c"), R("/cast [nochanneling,@cursor]Meteor"), S("Fire Blast"), S("Frostfire Bolt") },
    { S("Fire Blast"), S("Frostfire Bolt"), S("Scorch") },
    { S("Pyroblast"), S("Fireball") },
    { S("Frostfire Bolt"), S("Fireball"), S("Scorch") },
    { S("Fire Blast"), S("Fireball"), S("Scorch") },
    { S("Combustion", "c"), R("/cast [nochanneling,@cursor]Meteor"), S("Fireball") },
}, { S("Mirror Image", "c"), S("Fireball") }, "Fire Mage, Frostfire. Combustion with Meteor, Pyroblast on Hot Streak, Frostfire Bolt filler. Frostfire hero tree; AoE: Flamestrike on Hot Streak (cast at your cursor). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Blazing Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Combustion", "c"), S("Fire Blast"), S("Fireball"), S("Frostfire Bolt") },
    { S("Pyroblast"), S("Fireball") },
    { S("Fireball"), S("Frostfire Bolt"), S("Scorch") },
})

Retail.RoninDPS_Fire_FF_AoE = DPS("RoninDPS_Fire_FF_AoE", 63, C_MAGF, {
    { S("Combustion", "c"), R("/cast [nochanneling,@cursor]Meteor"), S("Fire Blast"), S("Frostfire Bolt") },
    { S("Fire Blast"), S("Frostfire Bolt"), S("Scorch") },
    { R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball") },
    { S("Frostfire Bolt"), R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball"), S("Scorch") },
    { S("Fire Blast"), R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball"), S("Scorch") },
    { S("Combustion", "c"), R("/cast [nochanneling,@cursor]Meteor"), R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball") },
}, { S("Mirror Image", "c"), S("Fireball") }, "Fire Mage, Frostfire. Combustion with Meteor, Pyroblast on Hot Streak, Frostfire Bolt filler. Frostfire hero tree; AoE: Flamestrike on Hot Streak (cast at your cursor). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Fire_Frostfire (Talents button in /ronin). Keys: Shift = Blazing Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Combustion", "c"), S("Fire Blast"), R("/cast [nochanneling,@cursor]Meteor"), S("Fireball") },
    { R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball") },
    { S("Fireball"), S("Frostfire Bolt"), S("Scorch") },
})

Retail.RoninDPS_Fire_Sunfury = DPS("RoninDPS_Fire_Sunfury", 63, C_MAGF, {
    { S("Combustion", "c"), R("/cast [nochanneling,@cursor]Meteor"), S("Fire Blast"), S("Fireball") },
    { S("Fire Blast"), S("Fireball"), S("Scorch") },
    { S("Pyroblast"), S("Fireball") },
    { S("Fireball"), S("Scorch") },
    { S("Fire Blast"), S("Fireball"), S("Scorch") },
    { S("Combustion", "c"), R("/cast [nochanneling,@cursor]Meteor"), S("Fireball") },
}, { S("Mirror Image", "c"), S("Fireball") }, "Fire Mage, Sunfury. Combustion summons an Arcane Phoenix, Meteor, Pyroblast on Hot Streak, Scorch kept in your build. Sunfury hero tree; AoE: Flamestrike on Hot Streak (cast at your cursor). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Blazing Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Combustion", "c"), S("Fire Blast"), S("Fireball"), S("Frostfire Bolt") },
    { S("Pyroblast"), S("Fireball") },
    { S("Fireball"), S("Frostfire Bolt"), S("Scorch") },
})

Retail.RoninDPS_Fire_Sun_AoE = DPS("RoninDPS_Fire_Sun_AoE", 63, C_MAGF, {
    { S("Combustion", "c"), R("/cast [nochanneling,@cursor]Meteor"), S("Fire Blast"), S("Fireball") },
    { S("Fire Blast"), R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball"), S("Scorch") },
    { R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball") },
    { R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball"), S("Scorch") },
    { S("Fire Blast"), R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball"), S("Scorch") },
    { S("Combustion", "c"), R("/cast [nochanneling,@cursor]Meteor"), R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball") },
}, { S("Mirror Image", "c"), S("Fireball") }, "Fire Mage, Sunfury. Combustion summons an Arcane Phoenix, Meteor, Pyroblast on Hot Streak, Scorch kept in your build. Sunfury hero tree; AoE: Flamestrike on Hot Streak (cast at your cursor). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Fire_Sunfury (Talents button in /ronin). Keys: Shift = Blazing Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Combustion", "c"), S("Fire Blast"), R("/cast [nochanneling,@cursor]Meteor"), S("Fireball") },
    { R("/cast [nochanneling,@cursor]Flamestrike"), S("Fireball") },
    { S("Fireball"), S("Frostfire Bolt"), S("Scorch") },
})

Retail.RoninDPS_Arc_Spellslinger = DPS("RoninDPS_Arc_Spellslinger", 62, C_MAGE, {
    { S("Arcane Orb"), S("Prismatic Bolt"), S("Arcane Blast") },
    { R("/castsequence [nochanneling] reset=10 Arcane Blast, Arcane Blast, Arcane Blast, Arcane Blast, Arcane Barrage"), S("Arcane Blast") },
    { S("Arcane Orb"), S("Prismatic Bolt"), S("Arcane Blast") },
    { S("Arcane Missiles"), S("Arcane Blast") },
    { S("Arcane Barrage"), S("Arcane Blast") },
    { S("Touch of the Magi", "c"), S("Arcane Surge", "c"), S("Arcane Blast") },
}, { S("Mirror Image", "c"), S("Arcane Blast") }, "Arcane Mage, Spellslinger. Touch of the Magi into Arcane Surge, Missiles on Clearcasting, Prismatic Bolt. Spellslinger hero tree. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Prismatic Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Arcane Orb"), S("Touch of the Magi", "c"), S("Arcane Blast") },
    { R("/castsequence [nochanneling] reset=10 Arcane Blast, Arcane Blast, Arcane Blast, Arcane Blast, Arcane Barrage"), S("Arcane Blast") },
    { S("Arcane Missiles"), S("Arcane Blast") },
})

Retail.RoninDPS_Arc_Spell_AoE = DPS("RoninDPS_Arc_Spell_AoE", 62, C_MAGE, {
    { S("Arcane Orb"), S("Prismatic Bolt"), S("Arcane Blast") },
    { R("/castsequence [nochanneling] reset=10 Arcane Blast, Arcane Blast, Arcane Blast, Arcane Blast, Arcane Barrage"), S("Arcane Blast") },
    { S("Arcane Orb"), S("Arcane Blast") },
    { S("Arcane Missiles"), S("Arcane Blast") },
    { S("Arcane Explosion"), S("Arcane Barrage") },
    { S("Touch of the Magi", "c"), S("Arcane Surge", "c"), S("Arcane Blast") },
}, { S("Mirror Image", "c"), S("Arcane Blast") }, "Arcane Mage, Spellslinger. Touch of the Magi into Arcane Surge, Missiles on Clearcasting, Prismatic Bolt. Spellslinger hero tree. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Arc_Spellslinger (Talents button in /ronin). Keys: Shift = Prismatic Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Arcane Orb"), S("Touch of the Magi", "c"), S("Arcane Blast") },
    { S("Arcane Missiles"), S("Arcane Blast") },
    { S("Arcane Blast") },
})

Retail.RoninDPS_Arc_Sunfury = DPS("RoninDPS_Arc_Sunfury", 62, C_MAGE, {
    { S("Arcane Orb"), S("Prismatic Bolt"), S("Arcane Blast") },
    { R("/castsequence [nochanneling] reset=10 Arcane Blast, Arcane Blast, Arcane Blast, Arcane Blast, Arcane Barrage"), S("Arcane Blast") },
    { S("Arcane Orb"), S("Prismatic Bolt"), S("Arcane Blast") },
    { S("Arcane Missiles"), S("Arcane Blast") },
    { S("Arcane Barrage"), S("Arcane Blast") },
    { S("Touch of the Magi", "c"), S("Arcane Surge", "c"), S("Arcane Blast") },
}, { S("Mirror Image", "c"), S("Arcane Blast") }, "Arcane Mage, Sunfury. Touch of the Magi into Arcane Surge, Missiles on Clearcasting, Arcane Barrage at high Salvo. Sunfury hero tree. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Prismatic Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Arcane Orb"), S("Touch of the Magi", "c"), S("Arcane Blast") },
    { R("/castsequence [nochanneling] reset=10 Arcane Blast, Arcane Blast, Arcane Blast, Arcane Blast, Arcane Barrage"), S("Arcane Blast") },
    { S("Arcane Missiles"), S("Arcane Blast") },
})

Retail.RoninDPS_Arc_Sun_AoE = DPS("RoninDPS_Arc_Sun_AoE", 62, C_MAGE, {
    { S("Arcane Missiles"), S("Arcane Orb"), S("Prismatic Bolt"), S("Arcane Blast") },
    { R("/castsequence [nochanneling] reset=10 Arcane Blast, Arcane Barrage"), S("Arcane Blast") },
    { S("Arcane Missiles"), S("Arcane Orb"), S("Arcane Blast") },
    { S("Arcane Missiles"), S("Arcane Blast") },
    { S("Arcane Explosion"), S("Arcane Barrage") },
    { S("Touch of the Magi", "c"), S("Arcane Surge", "c"), S("Arcane Blast") },
}, { S("Mirror Image", "c"), S("Arcane Blast") }, "Arcane Mage, Sunfury. Touch of the Magi into Arcane Surge, Missiles on Clearcasting, Arcane Barrage at high Salvo. Sunfury hero tree. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Arc_Sunfury (Talents button in /ronin). Keys: Shift = Prismatic Barrier, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Arcane Orb"), S("Touch of the Magi", "c"), S("Arcane Blast") },
    { S("Arcane Missiles"), S("Arcane Blast") },
    { S("Arcane Blast") },
})

Ronin.RetailDPSSequences = Retail

-- ---------------------------------------------------------------------------
-- WoW: FOREVER (spell IDs, rank 1, no [buff]/[debuff] conditions)
-- Level ranges: 1-10, 10-40, 40-60. Modifiers: Shift = heal, Ctrl = interrupt, Alt = class extra.
-- Steps are ladders (2-3 spells, the first one that is ready is cast), no /startattack.
-- ---------------------------------------------------------------------------
local TGT = "/targetenemy [noexists][dead]"

local function Flat(name, specID, notes, versions)
    local v = {}
    for i, x in ipairs(versions) do
        local loop = { Type = "Loop", StepFunction = "Priority", Repeat = "1" }
        local seen = {}
        for _, m in ipairs(x[2]) do
            local text = table.concat(m, "\n")
            if not seen[text] then seen[text] = true; loop[#loop + 1] = { Type = "Action", type = "macro", macro = text } end
        end
        v[i] = { Label = x[1], Actions = { loop }, InbuiltVariables = { Combat = true } }
    end
    return {
        MetaData = { Name = name, Author = "Ronin", SpecID = specID, Default = 1,
            Notes = notes, Help = notes },
        Versions = v,
    }
end

-- PALADIN RETRIBUTION (made from RoninForever_Paladin)
local PMA  = "/cast [mod:shift,@player]635;[mod:ctrl]853;[mod:alt]26573"
local PM   = "/cast [mod:shift,@player]19750;[mod:ctrl]853;[mod:alt]26573"
-- Judgement no longer uses up the seal in Forever: seal once (again after 28 s or a new fight), Judgement in every step.
local PSQA = "/castsequence [nomod] reset=combat/28 20154, null"
local PSQ  = "/castsequence [nomod] reset=combat/28 20375, null"
-- 4.6.2: one line, Seal of Righteousness then Seal of Command (no talent: the sequence waits on it, SoR stays up)
local PSQB = "/castsequence [nomod] reset=combat/28 20154, 20375, null"
local FPAL = Flat("RoninFDPS_Paladin_Ret", 70,
    "Retribution Paladin for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Seal of Righteousness for everyone; with the Seal of Command talent the macro puts Seal of Command on right after it. Keys: Shift = Holy Light / Flash of Light, Ctrl = Hammer of Justice, Alt = Consecration.",
    {
    { "Level 1-10", {
        { TGT, PMA, PSQA, "/cast 20271", "/cast 679" },
        { TGT, PMA, "/cast 20271", "/cast 679" },
    } },
    { "Level 10-40", {
        { TGT, PMA, PSQB, "/cast 20271", "/cast 679" },
        { TGT, PMA, "/cast 20271", "/cast 679", "/cast [nomod]879" },
        { TGT, PMA, "/cast 20271", "/cast [nomod]24275", "/cast [nomod]1311606", "/cast 679" },
        { TGT, PMA, PSQB, "/cast 20271", "/cast 679" },
    } },
    { "Level 40-60", {
        { TGT, PM, PSQB, "/cast 20271", "/cast 679" },
        { TGT, PM, "/cast 20271", "/cast 679", "/cast [nomod]879" },
        { TGT, PM, "/cast 20271", "/cast [nomod]24275", "/cast [nomod]1311606", "/cast 679" },
        { TGT, PM, PSQB, "/cast 20271", "/cast 679" },
    } },
})

-- WARRIOR (Battle Stance DPS): Rend per target, Mortal Strike, Overpower, Execute, Heroic Strike.
local WM  = "/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246"
local BATTLE = "/cast [nostance:1] 2457"
local BSH = "/castsequence [nomod] reset=combat/110 6673, null"
local FWAR = Flat("RoninFDPS_Warrior", 71,
    "Arms Warrior DPS for WoW: Forever, Battle Stance. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Mortal Strike needs its talent (40+); until then Heroic Strike fills. Keys: Shift = Victory Rush, Ctrl = Pummel (needs Berserker Stance, change the stance yourself), Alt = Intimidating Shout.",
    {
    { "Level 1-10", {
        { TGT, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, WM, "/cast [nomod] 78" },
    } },
    { "Level 10-40", {
        { TGT, BATTLE, WM, "/cast [nomod] 12294", "/cast [nomod] 7384", "/cast [nomod] 78" },
        { TGT, BATTLE, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, BATTLE, WM, "/cast [nomod] 5308", "/cast [nomod] 7384", "/cast [nomod] 78" },
        { TGT, BATTLE, WM, "/cast [nomod] 78" },
    } },
    { "Level 40-60", {
        { TGT, BATTLE, WM, "/cast [nomod] 7384", "/cast [nomod] 12294", "/cast [nomod] 5308", "/cast [nomod] 1240193" },
        { TGT, BATTLE, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 12294", "/cast [nomod] 1240193" },
        { TGT, BATTLE, WM, "/cast [nomod] 5308", "/cast [nomod] 7384", "/cast [nomod] 1240193" },
        { BATTLE, WM, BSH, "/cast [nomod] 7384", "/cast [nomod] 78" },
    } },
})


-- WARRIOR FURY (Berserker Stance from level 30 up; below that it fights like the Arms macro).
local BERS = "/cast [nostance:3] 2458"
local FFUR = Flat("RoninFDPS_Warrior_Fury", 72,
    "Fury Warrior DPS for WoW: Forever. Levels 1-10, 10-40 (Battle Stance until you learn Berserker Stance), 40-60 (Berserker Stance: Whirlwind, Bloodthirst, Execute). Keys: Shift = Victory Rush, Ctrl = Pummel, Alt = Intimidating Shout.",
    {
    { "Level 1-10", {
        { TGT, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, WM, "/cast [nomod] 78" },
    } },
    { "Level 10-40", {
        { TGT, BATTLE, WM, "/cast [nomod] 7384", "/cast [nomod] 5308", "/cast [nomod] 78" },
        { TGT, BATTLE, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, BATTLE, WM, BSH, "/cast [nomod] 5308", "/cast [nomod] 78" },
    } },
    { "Level 40-60", {
        { TGT, BERS, WM, "/cast [nomod] 1680", "/cast [nomod] 23881", "/cast [nomod] 78" },
        { TGT, BERS, WM, "/cast [nomod] 23881", "/cast [nomod] 5308", "/cast [nomod] 78" },
        { TGT, BERS, WM, "/cast [nomod] 5308", "/cast [nomod] 78" },
        { TGT, BERS, WM, BSH, "/cast [nomod] 78" },
    } },
})

-- DRUID CAT (made from RoninForever_Druid): caster below the Cat Form, then Claw, Rake, Rip, Ferocious Bite (short chains: finishers in short fights too).
local CM  = "/cast [mod:shift,@player]5185;[mod:ctrl]1238122"
-- 4.4.3: [noform] only (form numbers count only the forms you HAVE: without Aquatic Form, Cat is 2 and [noform:3] toggled you out)
local CAT = "/cast [noform] 768"
local CMA = "/cast [mod:shift,@player]5185;[mod:alt]339"
-- Claw in Cat Form, Wrath before you have it (one line, so a press never does nothing)
local CLAWW = "/cast [form,nomod] 1082; [nomod] 5176"
local FDRU = Flat("RoninFDPS_Druid_Cat", 103,
    "Feral Cat for WoW: Forever. Levels 1-10 (caster: Moonfire, Wrath), 10-40, 40-60. Cat Form comes at 20: until then the macro keeps casting Moonfire and Wrath. In Cat Form: Ferocious Bite after two Claws, Rake and Rip on every target. Keys: Shift = Healing Touch, Ctrl = Feral Charge (Alt = Entangling Roots as a caster).",
    {
    { "Level 1-10", {
        { TGT, CMA, "/castsequence [nomod] reset=target 8921, 5176, 5176, 5176", "/cast [nomod] 5176" },
        { TGT, CMA, "/cast [nomod] 5176" },
    } },
    { "Level 10-40", {
        { TGT, CAT, CM, "/castsequence [noform,nomod] reset=target 8921, 5176, 5176, 5176", CLAWW },
        -- 4.6.1 (player report: Rip / Ferocious Bite never came): the long chain started again on every new target and
        -- reached its finishers only in long fights. Short chains: Ferocious Bite after 2 Claws, Rake then Rip.
        { CM, "/castsequence [form,nomod] reset=target 1082, 1082, 1328618", CLAWW },
        { CAT, CM, "/castsequence [form,nomod] reset=target/30 1822, 1082, 1079", CLAWW },
        { TGT, CAT, CM, "/cast [form,nomod] 1322605", CLAWW },
        { CAT, CM, "/castsequence [form,nomod] reset=target/30 770, null", CLAWW },
    } },
    { "Level 40-60", {
        { TGT, CAT, CM, "/cast [nomod] 1082" },   -- 4.5.2: no Shred (player report: after Feral Charge you stand in front, Shred failed and the macro "stopped")
        { CAT, CM, "/castsequence [nomod] reset=target 1082, 1082, 1328618", "/cast [nomod] 1082" },
        { CAT, CM, "/castsequence [nomod] reset=target/30 1822, 1082, 1079", "/cast [nomod] 1082" },
        { TGT, CAT, CM, "/cast [nomod] 1322605", "/cast [nomod] 1082" },
        { CAT, CM, "/castsequence [nomod] reset=target/30 770, null", "/cast [nomod] 1082" },
    } },
})

-- SHAMAN (DPS only, no tank): Enhancement and Elemental.
-- Shift = Healing Wave, Ctrl = Earth Shock (interrupt), Alt = totems (castsequence, press Alt again for the next totem).
local SMA  = "/cast [mod:shift,@player]331;[mod:ctrl]8042;[mod:alt]8071"
local SM   = "/cast [mod:shift,@player]331;[mod:ctrl]8042"
local TOTA = "/castsequence [mod:alt] reset=5 8075, 3599, null"
local TOTB = "/castsequence [mod:alt] reset=5 8075, 8512, null"
local FENH = Flat("RoninFDPS_Shaman_Enh", 263,
    "Enhancement Shaman for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Healing Wave, Ctrl = Earth Shock, Alt = totems (Strength of Earth, then Searing / Windfury Totem; press again for the next one). Put the weapon imbue (Windfury Weapon) and Lightning Shield on by hand. From 10 the macro does not cast Lightning Bolt in melee (it resets your swing below 5 Maelstrom Weapon stacks): press it yourself at 5 stacks.",
    {
    { "Level 1-10", {
        { TGT, SMA, "/cast [nomod] 403" },
        { TGT, SMA, "/cast [nomod] 8042", "/cast [nomod] 403" },
    } },
    { "Level 10-40", {
        { TGT, SM, TOTA, "/cast [nomod] 17364", "/cast [nomod] 8042" },
        { SM, TOTA, "/castsequence [nomod] reset=target/12 8050, null", "/cast [nomod] 17364" },
        { TGT, SM, TOTA, "/cast [nomod] 17364", "/cast [nomod] 8042" },
    } },
    { "Level 40-60", {
        { TGT, SM, TOTB, "/cast [nomod] 17364", "/cast [nomod] 8042" },
        { SM, TOTB, "/castsequence [nomod] reset=target/12 8050, null", "/cast [nomod] 17364" },
        { SM, TOTB, "/cast [combat,nomod] 425336", "/cast [nomod] 17364", "/cast [nomod] 408341" },
        { TGT, SM, TOTB, "/cast [nomod] 8042", "/cast [nomod] 408341" },
    } },
})
local FELE = Flat("RoninFDPS_Shaman_Ele", 262,
    "Elemental Shaman for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Healing Wave, Ctrl = Earth Shock, Alt = totems (press again for the next totem). Put Lightning Shield on yourself before the pull (it lasts 10 minutes).",
    {
    { "Level 1-10", {
        { TGT, SMA, "/cast [nomod] 403" },
        { TGT, SMA, "/castsequence [nomod] reset=target 8050, 403, 403", "/cast [nomod] 403" },
    } },
    { "Level 10-40", {
        { TGT, SM, TOTA, "/cast [nomod] 421", "/cast [nomod] 403" },
        { SM, TOTA, "/castsequence [nomod] reset=target/12 8050, null", "/cast [nomod] 403" },
        { TGT, SM, TOTA, "/cast [nomod] 403" },
    } },
    { "Level 40-60", {
        { SM, TOTB, "/castsequence [nomod] reset=target/12 8050, null", "/cast [nomod] 403" },
        { SM, TOTB, "/cast [combat,nomod] 16166", "/cast [nomod] 403" },
        { TGT, SM, TOTB, "/cast [nomod] 421", "/cast [nomod] 403" },
        { TGT, SM, TOTB, "/cast [nomod] 403" },
    } },
})

-- WARLOCK (Affliction, Demonology, Destruction) and MAGE (Arcane, Fire, Frost). Written from scratch for Ronin.
-- Warlock keys: Shift = Drain Life, Ctrl = Death Coil (level 42), Alt = Rain of Fire at your cursor.
-- Mage keys: Shift = Evocation, Ctrl = Counterspell, Alt = Frost Nova. No wand lines (Shoot is a toggle): use your wand by hand.
-- DoTs are single-spell castsequences with a fallback cast, so they never stall on a spell you have not learned yet.
local WLM  = "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740"
local WRK  = "/cast [nomod] 1316697"
local LCH  = "/stopmacro [channeling]"
local PETA = "/cast [nopet,nodead]688"
local PETB = "/cast [nopet,nodead]697"
local PATK = "/petattack"
local MGM  = "/cast [mod:shift]12051;[mod:ctrl]2139;[mod:alt]122"
local FAFF = Flat("RoninFDPS_Warlock_Aff", 265,
    "Affliction Warlock for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Drain Life, Ctrl = Death Coil, Alt = Rain of Fire (at your cursor). The macro summons your Imp (1-10) or Voidwalker and sends it in. Wrack (the Forever filler, a channel) is used when you know it, otherwise Shadow Bolt. Use your wand and Life Tap by hand.",
    {
    { "Level 1-10", {
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target/24 980, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/cast [nomod] 686" },
    } },
    { "Level 10-40", {
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target/18 172, null", WRK, "/cast [nomod] 686" },
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target/24 980, null", WRK, "/cast [nomod] 686" },
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target/30 18265, null", WRK, "/cast [nomod] 686" },
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target/15 348, null", WRK, "/cast [nomod] 686" },
        { LCH, TGT, WLM, PETB, PATK, WRK, "/cast [nomod] 686" },
    } },
    { "Level 40-60", {
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target/18 172, null", WRK, "/cast [nomod] 686" },
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target/24 980, null", WRK, "/cast [nomod] 686" },
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target/30 18265, null", WRK, "/cast [nomod] 686" },
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target/15 348, null", WRK, "/cast [nomod] 686" },
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target/60 440892, null", WRK, "/cast [nomod] 686" },
        { LCH, TGT, WLM, PETB, PATK, WRK, "/cast [nomod] 686" },
    } },
})
local FDEM = Flat("RoninFDPS_Warlock_Demo", 266,
    "Demonology Warlock for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Drain Life, Ctrl = Death Coil, Alt = Rain of Fire (at your cursor). The macro summons your Imp (1-10) or Voidwalker and sends it in; swap the summon line for your Succubus after 20 if you prefer. Soul Link is refreshed out of combat.",
    {
    { "Level 1-10", {
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target/24 980, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/cast [nomod] 686" },
    } },
    { "Level 10-40", {
        { TGT, WLM, PETB, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 686" },
        { WLM, PETB, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target/24 980, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target/15 5676, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=combat 19028, null", "/cast [nomod] 686" },
    } },
    { "Level 40-60", {
        { TGT, WLM, PETB, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 686" },
        { WLM, PETB, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target/24 980, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target/15 5676, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=combat 19028, null", "/cast [nomod] 686" },
    } },
})
local FDES = Flat("RoninFDPS_Warlock_Destro", 267,
    "Destruction Warlock for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Drain Life, Ctrl = Death Coil, Alt = Rain of Fire (at your cursor). Shadowburn from 20, Conflagrate from 25, Incinerate from 40. The macro summons your Imp (1-10) or Voidwalker and sends it in.",
    {
    { "Level 1-10", {
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/cast [nomod] 686" },
    } },
    { "Level 10-40", {
        { WLM, PETB, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/cast [nomod] 1293817", "/cast [nomod] 17877", "/cast [nomod] 686" },
        { WLM, PETB, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 686" },
        { TGT, WLM, PETB, PATK, "/cast [nomod] 5676", "/cast [nomod] 686" },
        { TGT, WLM, PETB, PATK, "/cast [nomod] 686" },
    } },
    { "Level 40-60", {
        { WLM, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 412758", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/cast [nomod] 1293817", "/cast [nomod] 17877", "/cast [nomod] 412758", "/cast [nomod] 686" },
        { WLM, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 412758", "/cast [nomod] 686" },
        { WLM, PATK, "/castsequence [nomod] reset=target/24 980, null", "/cast [nomod] 412758", "/cast [nomod] 686" },
        { TGT, WLM, PETB, PATK, "/cast [nomod] 412758", "/cast [nomod] 686" },
    } },
})
-- 4.6.1 (Ron1n, 9 Dec 2026): Warlock WAND macros for leveling (Affliction, Demonology). DoTs once per target, the demon
-- on the target, then the wand (Shadow Bolt when you have no wand): the classic mana-saving way to level a Warlock.
-- Same keys as the main macro. The wand line keeps "!Shoot" so a press never stops the wand that is already firing.
local WANDW = {}   -- one local only (Lua: max 200 locals in the file)
do
local WWND = "/cast [nomod,equipped:Wands]!5019;[nomod]686"
local TGTW = "/targetenemy [noharm][dead]"
local WLW  = "/cast [mod:shift]689;[mod:ctrl]6789"   -- shorter keys: German names must fit 255 (no Rain of Fire in a wand macro)
local WDC  = "/castsequence [nomod] reset=target/18 172, null"
local WDA  = "/castsequence [nomod] reset=target/24 980, null"
local WDI  = "/castsequence [nomod] reset=target/15 348, null"
local WD1 = { "Level 1-10", {
        { TGTW, WLW, PATK, WDC, WWND },
        { TGTW, WLW, PETA, PATK, WWND },
        { TGTW, WLW, PATK, WDI, WWND },
        { TGTW, WLW, PATK, WDA, WWND },
    } }
WANDW.aff = Flat("RoninFDPS_Warlock_Aff_Wand", 265,
    "Affliction Warlock WAND for WoW: Forever (leveling, saves mana). All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Drain Life, Ctrl = Death Coil. Corruption, Bane of Agony and Siphon Life once per target, your demon on it, then your wand (Shadow Bolt if you have no wand). Life Tap by hand. For faster kills use the normal Affliction macro.",
    {
    WD1,
    { "Level 10-40", {
        { LCH, TGTW, WLW, WDC, WWND },
        { LCH, TGTW, WLW, WDA, WWND },
        { LCH, TGTW, WLW, "/castsequence [nomod] reset=target/30 18265, null", WWND },
        { LCH, TGTW, WLW, PETB, PATK, WWND },
    } },
    { "Level 40-60", {
        { LCH, TGTW, WLW, WDC, WWND },
        { LCH, TGTW, WLW, WDA, WWND },
        { LCH, TGTW, WLW, "/castsequence [nomod] reset=target/30 18265, null", WWND },
        { LCH, TGTW, WLW, "/castsequence [nomod] reset=target/60 440892, null", WWND },
        { LCH, TGTW, WLW, PETB, PATK, WWND },
    } },
})
WANDW.demo = Flat("RoninFDPS_Warlock_Demo_Wand", 266,
    "Demonology Warlock WAND for WoW: Forever (leveling, saves mana). All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Drain Life, Ctrl = Death Coil. Corruption, Immolate and Bane of Agony once per target, your Voidwalker on it, then your wand (Shadow Bolt if you have no wand). Soul Link is refreshed out of combat. Life Tap by hand. For faster kills use the normal Demonology macro.",
    {
    WD1,
    { "Level 10-40", {
        { LCH, TGTW, WLW, PATK, WDC, WWND },
        { LCH, TGTW, WLW, PETB, PATK, WWND },
        { LCH, TGTW, WLW, PATK, WDI, WWND },
        { LCH, TGTW, WLW, PATK, WDA, WWND },
        { LCH, TGTW, WLW, "/castsequence [nomod] reset=combat 19028, null", WWND },
    } },
    { "Level 40-60", {
        { LCH, TGTW, WLW, PATK, WDC, WWND },
        { LCH, TGTW, WLW, PETB, PATK, WWND },
        { LCH, TGTW, WLW, PATK, WDI, WWND },
        { LCH, TGTW, WLW, PATK, WDA, WWND },
        { LCH, TGTW, WLW, "/castsequence [nomod] reset=combat 19028, null", WWND },
    } },
})
end
local FARC = Flat("RoninFDPS_Mage_Arcane", 62,
    "Arcane Mage for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Evocation, Ctrl = Counterspell, Alt = Frost Nova. Fireball until you learn Frostbolt (level 4), Arcane Missiles from 8, Arcane Blast from 20. Use your wand and Arcane Intellect by hand.",
    {
    { "Level 1-10", {
        { TGT, MGM, "/cast [nomod] 5143", "/cast [nomod] 116", "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 116", "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 116", "/cast [nomod] 133" },
    } },
    { "Level 10-40", {
        { TGT, MGM, "/cast [nomod] 400574", "/cast [nomod] 5143", "/cast [nomod] 116" },
        { TGT, MGM, "/cast [nomod] 5143", "/cast [nomod] 400574", "/cast [nomod] 116" },
        { TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 400574", "/cast [nomod] 116" },
    } },
    { "Level 40-60", {
        { TGT, MGM, "/cast [nomod] 400574", "/cast [nomod] 5143" },
        { TGT, MGM, "/castsequence [nomod] reset=30 2136, 2136, 2136, 11366", "/cast [nomod] 400574" },
        { TGT, MGM, "/cast [nomod] 1326079", "/cast [nomod] 400574" },
        { TGT, MGM, "/cast [combat,nomod] 12042", "/cast [nomod] 400574" },
    } },
})
local FFIR = Flat("RoninFDPS_Mage_Fire", 63,
    "Fire Mage for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Evocation, Ctrl = Counterspell, Alt = Frost Nova. Frostfire Bolt replaces Fireball at 40 (the macro uses both, the first one you know). Use your wand by hand.",
    {
    { "Level 1-10", {
        { TGT, MGM, "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 133" },
    } },
    { "Level 10-40", {
        { TGT, MGM, "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 11129", "/cast [nomod] 2948", "/cast [nomod] 133" },
    } },
    { "Level 40-60", {
        { TGT, MGM, "/cast [nomod] 401502", "/cast [nomod] 133" },
        { TGT, MGM, "/castsequence [nomod] reset=30 2136, 2136, 2136, 11366", "/cast [nomod] 401502", "/cast [nomod] 133" },
        { TGT, MGM, "/castsequence [nomod] reset=target/25 2948, null", "/cast [nomod] 401502", "/cast [nomod] 133" },
        { TGT, MGM, "/cast [combat,nomod] 11129", "/cast [nomod] 401502", "/cast [nomod] 133" },
    } },
})
local FFRO = Flat("RoninFDPS_Mage_Frost", 64,
    "Frost Mage for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Evocation, Ctrl = Counterspell, Alt = Frost Nova. Fireball until you learn Frostbolt (level 4), then Frostbolt, Fire Blast, Ice Barrier from 40. Ice Lance is not in the loop: press it yourself on a frozen target (after Frost Nova). Use your wand, Frost Armor and Arcane Intellect by hand.",
    {
    { "Level 1-10", {
        { TGT, MGM, "/cast [nomod] 116", "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 116", "/cast [nomod] 133" },
    } },
    { "Level 10-40", {
        { TGT, MGM, "/cast [nomod] 116" },
        { TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 116" },
    } },
    { "Level 40-60", {
        { TGT, MGM, "/cast [nomod] 116" },
        { TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 116" },
        { TGT, MGM, "/cast [combat,nomod] 11426", "/cast [nomod] 116" },
    } },
})

-- ===== Hunter (WoW: Forever). One sequence for every Hunter: talents and runes you do not have are simply skipped.
-- Shift = Mend Pet, Ctrl = Concussive Shot, Alt = Freezing Trap. The macro calls / revives your pet (from level 10),
-- keeps Auto Shot running (the "!" never turns it off), Serpent Sting and Hunter's Mark once per target.
local HUM = "/cast [mod:shift]136;[mod:ctrl]5116;[mod:alt]1499"
local PETH = "/cast [@pet,dead]982;[nopet]883"
local HAUTO = "/cast [nomod]!75"
-- 4.5.1: no Aspect in the macros (player report: it was cast again and again, lots of wasted mana). Aspects stay on
-- until you change them: turn yours on by hand (notes say so).
local ASP = "/cast [nomod]!13165"
-- 4.4.2: one row per Hunter spec (Ron1n, 1 Dec 2026). Guides: Warcraft Tavern forever BM/MM, Icy Veins + Mobalytics
-- forever Survival. BM = pet, two Hawks (Summon Hawk on cooldown), Aimed Shot, Bestial Wrath. MM = Sniper Shot (talent,
-- 4 s cast) on cooldown, Aimed Shot, Arcane Shot, Rapid Fire, no automatic pet call at 40-60 (Lone Wolf).
-- Survival = melee: Raptor Strike, Mongoose Bite, Counterattack after a parry, Strider Kick, Immolation Trap at your feet.
-- Kill Command, Steady Shot, Chimera Shot and Explosive Shot do not exist in WoW: Forever (Method all-class-spells).
local HAWK = "/cast [combat,nomod] 1293241"
local HSS  = "/castsequence [nomod] reset=target/15 1978, null"
local HMK  = "/castsequence [nomod] reset=target/120 1130, null"
local ARC  = "/cast [nomod] 3044"
local AIM  = "/cast [nomod] 19434"
local SNI  = "/cast [nomod] 1310687"
local RAP  = "/cast [nomod] 2973"
local HTRAP = "/cast [nomod] 13813"
local FTRAP = "/cast [nomod] 13795"
local ASPB = "/cast [nomod]!13161"
local HLV1 = { "Level 1-10", {
        { TGT, HUM, HAUTO, HSS, ARC },
        { TGT, HUM, HAUTO, RAP, ARC },
        { TGT, HUM, HMK, RAP },
    } }
local HKEYS = " Keys: Shift = Mend Pet, Ctrl = Concussive Shot, Alt = Freezing Trap. Aspect: turn on Aspect of the Hawk (Survival: Aspect of the Beast) yourself, it stays on."
local FHUN = Flat("RoninFDPS_Hunter", 253,
    "Beast Mastery Hunter for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself." .. HKEYS .. " The macro calls or revives your pet (from level 10) and sends it in, keeps Auto Shot running, Serpent Sting and Hunter's Mark once on each target. Summon Hawk on cooldown (talent, keeps two Hawks up), Aimed Shot on cooldown, Arcane Shot, Rapid Fire and Bestial Wrath when ready. Raptor Strike when a mob reaches you.",
    {
    HLV1,
    { "Level 10-40", {
        { HUM, PETH, PATK, HAWK, ARC },
        { TGT, HUM, HSS, AIM, ARC },
        { HUM, HMK, HAWK, ARC },
        { TGT, HUM, HAUTO, AIM, ARC, RAP },
        { TGT, HUM, "/cast [combat,nomod] 3045", HAWK, ARC },
    } },
    { "Level 40-60", {
        { HUM, PETH, PATK, HAWK, ARC },
        { HUM, HAUTO, HSS, HAWK, AIM },
        { TGT, HUM, HAUTO, AIM, ARC },
        { HUM, HMK, HAWK, ARC },
        { HUM, "/cast [nomod,combat] 19574", "/cast [nomod,combat] 3045", AIM, ARC },
    } },
})
local FHUN_MM = Flat("RoninFDPS_Hunter_MM", 254,
    "Marksmanship Hunter for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself." .. HKEYS .. " Keeps Auto Shot running, Serpent Sting and Hunter's Mark once on each target. Aimed Shot on cooldown, Arcane Shot, Rapid Fire; from 40 Sniper Shot on cooldown (talent, 4 s cast: stand still). 10-40 calls and sends your pet; 40-60 does NOT call a pet (Lone Wolf): call it by hand if you play with one.",
    {
    HLV1,
    { "Level 10-40", {
        { TGT, HUM, PETH, PATK, AIM, ARC },
        { TGT, HUM, HSS, AIM, ARC },
        { HUM, HMK, ARC, RAP },
        { TGT, HUM, HAUTO, AIM, ARC, RAP },
        { TGT, HUM, "/cast [combat,nomod] 3045", AIM, ARC },
    } },
    { "Level 40-60", {
        { TGT, HUM, HAUTO, SNI, AIM, ARC },
        { HUM, HAUTO, HSS, AIM, ARC },
        { TGT, HUM, PATK, SNI, ARC },
        { HUM, HMK, AIM, ARC },
        { HUM, "/cast [nomod,combat] 3045", SNI, AIM, ARC },
    } },
})
local FHUN_SV = Flat("RoninFDPS_Hunter_Surv", 255,
    "Survival Hunter for WoW: Forever (melee). All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself." .. HKEYS .. " The macro calls or revives your pet and sends it in, Hunter's Mark and Serpent Sting once on each target, then fights in melee: Raptor Strike, Mongoose Bite (after a dodge), Counterattack (talent, after a parry), Strider Kick (talent, from 30), Immolation Trap at your feet. 40-60: Rapid Fire. Auto Shot stays in your hands.",
    {
    HLV1,
    { "Level 10-40", {
        { HUM, PETH, PATK, HMK, RAP },
        { TGT, HUM, HSS, RAP },
        { TGT, HUM, "/cast [nomod] 19306", "/cast [nomod] 1495", RAP },
        { TGT, HUM, "/cast [nomod] 1317257", RAP },
        { TGT, HUM, FTRAP, RAP },
        { TGT, HUM, "/cast [combat,nomod] 3045", "/cast [nomod] 1495", RAP },
    } },
    { "Level 40-60", {
        { HUM, PETH, PATK, HMK, RAP },
        { TGT, HUM, HSS, "/cast [nomod] 1317257", RAP },
        { TGT, HUM, "/cast [nomod] 19306", "/cast [nomod] 1495", RAP },
        { TGT, HUM, "/cast [nomod] 1317257", RAP },
        { TGT, HUM, FTRAP, RAP },
        { TGT, HUM, "/cast [combat,nomod] 3045", "/cast [nomod] 1495", RAP },
    } },
})

-- ===== Priest DAMAGE (WoW: Forever), for leveling and solo. Method Forever leveling guide: Smite and Shadow Word: Pain early,
-- Mind Blast + Shadow Word: Pain + wand from 10, Holy Fire / Penance, Mind Flay and Shadow Word: Death from 40.
-- Shift = heal on yourself, Ctrl = Psychic Scream, Alt = Power Word: Shield on yourself. The wand is used only if you have one.
local PRA = "/cast [mod:shift,@player]2050;[mod:ctrl]8122;[mod:alt,@player]17"
local PRB = "/cast [mod:shift,@player]2061;[mod:ctrl]8122;[mod:alt,@player]17"
local WAND = "/cast [nomod,equipped:Wands]!5019;[nomod]585"
local WANDO = "/cast [nomod,equipped:Wands]!5019"
local TGTS = "/targetenemy [noharm][dead]"   -- 4.6: same as TGT, 2 letters shorter (no target = no harm)   -- 4.6: out of mana, the wand keeps the macro going
local CHAN = "/stopmacro [channeling]"
local FPRI = Flat("RoninFDPS_Priest", 258,
    "Priest DAMAGE for WoW: Forever (leveling, solo). All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = heal on yourself (Lesser Heal, Flash Heal from 40), Ctrl = Psychic Scream, Alt = Power Word: Shield on yourself. Shadow Word: Pain once per target, Mind Blast on cooldown, wand to fill (Smite if you have no wand), Holy Fire and Penance when you have them, Mind Flay and Shadow Word: Death from 40 (the wand when you run out of mana). The macro waits while Mind Flay channels.",
    {
    { "Level 1-10", {
        { TGT, PRA, "/castsequence [nomod] reset=target/18 589, null", "/cast [nomod] 585" },
        { TGT, PRA, "/cast [nomod] 585" },
    } },
    { "Level 10-40", {
        { PRA, "/castsequence [nomod] reset=target/18 589, null", WAND },
        { PRA, "/cast [nomod] 8092", "/cast [nomod] 14914", WAND },
        { TGT, PRA, "/cast [nomod] 402174", WAND },
        { TGT, PRA, WAND },
    } },
    { "Level 40-60", {
        { CHAN, TGTS, PRB, "/castsequence [nomod] reset=target/18 589, null", "/cast [nomod] 15407" },
        { CHAN, PRB, "/cast [nomod] 8092", "/cast [nomod] 15407", WANDO },
        { CHAN, PRB, "/castsequence [nomod] reset=target/24 2944, null", "/cast [nomod] 15407" },
        { CHAN, PRB, "/castsequence [nomod] reset=target/60 15286, null", "/cast [nomod] 15407" },
        { CHAN, PRB, "/cast [nomod] 15407", WANDO },
    } },
})

-- ===== Balance Druid (WoW: Forever). Icy Veins Forever guide: keep Moonfire and Insect Swarm up, then Wrath + 2x Starfire (Eclipse),
-- Hurricane for big packs. Moonkin Form from 40 (talent), the macro keeps it up and never toggles it off.
-- Shift = heal on yourself (leaves Moonkin Form, the next press goes back in), Ctrl = Entangling Roots, Alt = Faerie Fire / Hurricane at the cursor.
local BMA = "/cast [mod:shift,@player]5185;[mod:ctrl]339;[mod:alt]770"
local BMB = "/cast [mod:shift,@player]8936;[mod:ctrl]339;[mod:alt]770"
local BMC = "/cast [mod:shift,@player]8936;[mod:ctrl]339;[mod:alt,@cursor]16914"
local UNMK = "/cancelform [mod:shift]"
local MKF = "/cast [noform,nomod]24858"
local WSS = "/castsequence [nomod] reset=8 5176, 2912, 2912"
-- 4.3.3: a castsequence always gets a plain fallback in the same step (Starfire fails while moving, then the chain waits)
local WRF = "/cast [nomod] 5176"
local FBAL = Flat("RoninFDPS_Druid_Balance", 102,
    "Balance Druid for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Healing Touch (Regrowth from 10) on yourself, Ctrl = Entangling Roots, Alt = Faerie Fire (from 40: Hurricane at your cursor). Moonfire, Faerie Fire and Insect Swarm go once on each target, then Wrath and two Starfire. From 40 the macro keeps Moonkin Form up (if you have the talent).",
    {
    { "Level 1-10", {
        { TGT, BMA, "/castsequence [nomod] reset=target/12 8921, null", "/cast [nomod] 5176" },
        { TGT, BMA, "/cast [nomod] 5176" },
    } },
    { "Level 10-40", {
        { TGT, BMB, "/castsequence [nomod] reset=target/12 8921, null", "/cast [nomod] 5176" },
        { TGT, BMB, "/castsequence [nomod] reset=target/40 770, null", "/cast [nomod] 5176" },
        { TGT, BMB, "/castsequence [nomod] reset=target/12 5570, null", "/cast [nomod] 5176" },
        { TGT, BMB, "/castsequence [nomod] reset=8 5176, 2912, 2912", "/cast [nomod] 5176" },
    } },
    { "Level 40-60", {
        { UNMK, BMC, "/castsequence [nomod] reset=target/12 5570, null", WRF },
        { UNMK, BMC, "/castsequence [nomod] reset=target/12 8921, null", WRF },
        { TGT, UNMK, BMC, WSS, WRF },
        { TGT, UNMK, MKF, BMC, WRF },
        { UNMK, BMC, "/castsequence [nomod] reset=target/40 770, null", WRF },
    } },
})

-- ===========================================================================
-- AoE DPS MACROS (4.4.1): one more macro per spec for packs, same keys as the single-target macro.
-- Written from the Forever guides (Icy Veins / Warcraft Tavern). Level 1-10 plays like the single-target macro.
-- Channels (Blizzard, Hellfire, Hurricane, Volley) are protected: a press without a modifier does nothing while you
-- channel; Shift / Ctrl / Alt still work. Ground spells go to your mouse cursor.
-- ===========================================================================
local CHN   = "/stopmacro [channeling,nomod]"
local CONSA = "/cast [nomod]26573"
local CLV   = "/cast [nomod] 845"
local TCL   = "/cast [nomod] 6343"
local AOE_NOTE = " AoE macro: use it on packs, the single-target macro on one enemy."

local FPAL_AOE = Flat("RoninFDPS_Paladin_Ret_AoE", 70,
    "Retribution Paladin AoE for WoW: Forever. Consecration on cooldown, Judgement, Holy Strike, Hammer of Wrath on low targets. Keys: Shift = Holy Light / Flash of Light, Ctrl = Hammer of Justice, Alt = Consecration. Consecration is expensive: on long fights watch your mana." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, PMA, "/cast 20271", CONSA, "/cast 679" },
        { TGT, PMA, PSQA, "/cast 20271", "/cast 679" },
    } },
    { "Level 10-40", {
        { TGT, PMA, "/cast 20271", CONSA, "/cast 679" },
        { TGT, PMA, "/cast 20271", CONSA, "/cast [nomod]24275", "/cast 679" },
        { TGT, PMA, "/cast 20271", "/cast 679", "/cast [nomod]879" },
        { TGT, PMA, PSQB, "/cast 20271", "/cast 679" },
    } },
    { "Level 40-60", {
        { TGT, PM, "/cast 20271", CONSA, "/cast 679" },
        { TGT, PM, "/cast 20271", CONSA, "/cast [nomod]24275", "/cast 679" },
        { TGT, PM, "/cast 20271", "/cast 679", "/cast [nomod]879" },
        { TGT, PM, PSQB, "/cast 20271", "/cast 679" },
    } },
})

local FWAR_AOE = Flat("RoninFDPS_Warrior_AoE", 71,
    "Arms Warrior AoE for WoW: Forever, Battle Stance. Sweeping Strikes, Thunder Clap, Cleave as the rage dump, Mortal Strike, Overpower, Execute, Rend on your target. Cleave comes at 20 (before that the macro uses Thunder Clap and Heroic Strike only at 1-10). Keys: Shift = Victory Rush, Ctrl = Pummel, Alt = Intimidating Shout." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, WM, TCL, "/cast [nomod] 78" },
        { TGT, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, WM, "/cast [nomod] 78" },
    } },
    { "Level 10-40", {
        { TGT, BATTLE, WM, "/cast [nomod] 12292", TCL, CLV },
        { TGT, BATTLE, WM, "/cast [nomod] 12294", "/cast [nomod] 7384", CLV },
        { TGT, BATTLE, WM, TCL, "/cast [nomod] 5308", CLV },
        { TGT, BATTLE, WM, "/castsequence [nomod] reset=target 772, null", CLV },
        { BATTLE, WM, BSH, CLV },
    } },
    { "Level 40-60", {
        { TGT, BATTLE, WM, "/cast [nomod] 12292", TCL, CLV },
        { TGT, BATTLE, WM, "/cast [nomod] 12294", "/cast [nomod] 7384", CLV },
        { TGT, BATTLE, WM, TCL, "/cast [nomod] 5308", CLV },
        { TGT, BATTLE, WM, "/castsequence [nomod] reset=target 772, null", CLV },
        { BATTLE, WM, BSH, CLV },
    } },
})

local FFUR_AOE = Flat("RoninFDPS_Warrior_Fury_AoE", 72,
    "Fury Warrior AoE for WoW: Forever. 10-40 in Battle Stance: Thunder Clap, Overpower, Execute, Cleave. 40-60 in Berserker Stance: Whirlwind on cooldown, Bloodthirst between Whirlwinds, Execute, Cleave as the rage dump. Keys: Shift = Victory Rush, Ctrl = Pummel, Alt = Intimidating Shout." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, WM, TCL, "/cast [nomod] 78" },
        { TGT, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, WM, "/cast [nomod] 78" },
    } },
    { "Level 10-40", {
        { TGT, BATTLE, WM, TCL, "/cast [nomod] 7384", CLV },
        { TGT, BATTLE, WM, "/cast [nomod] 5308", TCL, CLV },
        { TGT, BATTLE, WM, BSH, CLV },
    } },
    { "Level 40-60", {
        { TGT, BERS, WM, "/cast [nomod] 1680", "/cast [nomod] 23881", CLV },
        { TGT, BERS, WM, "/cast [nomod] 1680", "/cast [nomod] 5308", CLV },
        { TGT, BERS, WM, "/cast [nomod] 23881", "/cast [nomod] 1680", CLV },
        { TGT, BERS, WM, BSH, CLV },
    } },
})

local MAGMA = "/castsequence [nomod] reset=20 8190, null"
local FSHK  = "/castsequence [nomod] reset=target/12 8050, null"
-- AoE macros: Alt = one totem (Magma Totem is in the steps), so the steps stay short.
local SMX  = "/cast [mod:shift,@player]331;[mod:ctrl]8042;[mod:alt]8075"
local SMW  = "/cast [mod:shift,@player]331;[mod:ctrl]8042;[mod:alt]8512"
local FNV  = "/cast [nomod] 408341"
local SST  = "/cast [nomod] 17364"
local ESH  = "/cast [nomod] 8042"
local CHL  = "/cast [nomod] 421"
local LBT  = "/cast [nomod] 403"
local FENH_AOE = Flat("RoninFDPS_Shaman_Enh_AoE", 263,
    "Enhancement Shaman AoE for WoW: Forever. Magma Totem (again every 20 seconds), Fire Nova, Flame Shock on your target, Stormstrike, Earth Shock; Rage of the Farseer from 40. Keys: Shift = Healing Wave, Ctrl = Earth Shock, Alt = Strength of Earth Totem (from 40: Windfury Totem). Lightning Bolt at 5 Maelstrom Weapon stacks stays yours to press." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, SMA, "/cast [nomod] 403" },
        { TGT, SMA, "/cast [nomod] 8042", "/cast [nomod] 403" },
    } },
    { "Level 10-40", {
        { TGT, SMX, SST, FNV, ESH },
        { TGT, SMX, MAGMA, SST, FNV },
        { TGT, SMX, FSHK, SST, FNV },
    } },
    { "Level 40-60", {
        { TGT, SMW, SST, FNV, ESH },
        { TGT, SMW, MAGMA, SST, FNV },
        { TGT, SMW, FSHK, SST, FNV },
        { TGT, SMW, "/cast [combat,nomod] 425336", SST, FNV },
    } },
})

local FELE_AOE = Flat("RoninFDPS_Shaman_Ele_AoE", 262,
    "Elemental Shaman AoE for WoW: Forever. Magma Totem (again every 20 seconds), Fire Nova, Flame Shock on your target, Chain Lightning on cooldown, Lightning Bolt to fill; Lightning Mastery from 40. Keys: Shift = Healing Wave, Ctrl = Earth Shock, Alt = Strength of Earth Totem." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, SMA, "/cast [nomod] 403" },
        { TGT, SMA, "/castsequence [nomod] reset=target 8050, 403, 403", "/cast [nomod] 403" },
    } },
    { "Level 10-40", {
        { TGT, SMX, MAGMA, CHL, LBT },
        { TGT, SMX, FSHK, FNV, LBT },
        { TGT, SMX, CHL, FNV, LBT },
    } },
    { "Level 40-60", {
        { TGT, SMX, MAGMA, CHL, LBT },
        { TGT, SMX, FSHK, FNV, LBT },
        { TGT, SMX, "/cast [combat,nomod] 16166", CHL, LBT },
        { TGT, SMX, CHL, FNV, LBT },
    } },
})

local VOLLEY = "/cast [nomod,@cursor] 1510"
local MSH = "/cast [nomod] 2643"
local FHUN_AOE = Flat("RoninFDPS_Hunter_AoE", 253,
    "Beast Mastery Hunter AoE for WoW: Forever. Multi-Shot on cooldown, Serpent Sting, Summon Hawk, Explosive Trap, pet and Hunter's Mark on your target, Rapid Fire and Bestial Wrath; from 40 Volley at your mouse cursor (point the mouse at the pack). The macro never breaks Volley while it channels." .. HKEYS .. AOE_NOTE,
    {
    HLV1,
    { "Level 10-40", {
        { TGT, HUM, HAUTO, MSH, ARC },
        { HUM, PETH, PATK, HAWK, MSH, ARC },
        { TGT, HUM, HAUTO, HTRAP, MSH, ARC },
        { HUM, HMK, MSH, ARC },
        { TGT, HUM, "/cast [nomod] 1495", RAP, MSH },
    } },
    { "Level 40-60", {
        { CHN, TGT, HUM, HAUTO, MSH, VOLLEY },
        { CHN, HUM, HTRAP, HAWK, VOLLEY },
        { CHN, HUM, PETH, PATK, VOLLEY },
        { CHN, HUM, HMK, VOLLEY },
        { CHN, HUM, "/cast [nomod] 1495", RAP, VOLLEY },
        { CHN, HUM, "/cast [nomod,combat] 19574", "/cast [nomod,combat] 3045", VOLLEY },
    } },
})
local FHUN_MM_AOE = Flat("RoninFDPS_Hunter_MM_AoE", 254,
    "Marksmanship Hunter AoE for WoW: Forever. Multi-Shot on cooldown, Serpent Sting, Explosive Trap, Hunter's Mark, Rapid Fire; from 40 Sniper Shot and Volley at your mouse cursor (point the mouse at the pack). The macro never breaks Volley while it channels. 40-60 does not call a pet (Lone Wolf)." .. HKEYS .. AOE_NOTE,
    {
    HLV1,
    { "Level 10-40", {
        { TGT, HUM, HAUTO, MSH, ARC },
        { TGT, HUM, PETH, PATK, MSH, ARC },
        { TGT, HUM, HAUTO, HTRAP, MSH, ARC },
        { HUM, HMK, MSH, ARC },
        { TGT, HUM, "/cast [combat,nomod] 3045", MSH, ARC },
    } },
    { "Level 40-60", {
        { CHN, TGT, HUM, HAUTO, MSH, VOLLEY },
        { CHN, HUM, HTRAP, SNI, VOLLEY },
        { CHN, HUM, PATK, HSS, VOLLEY },
        { CHN, HUM, HMK, VOLLEY },
        { CHN, HUM, "/cast [nomod,combat] 3045", MSH, VOLLEY },
    } },
})
local FHUN_SV_AOE = Flat("RoninFDPS_Hunter_Surv_AoE", 255,
    "Survival Hunter AoE for WoW: Forever (melee). Explosive Trap (from 34, Immolation Trap before) at your feet in the pack, Raptor Strike, Mongoose Bite, Counterattack, Strider Kick, pet and Hunter's Mark on your target; 40-60 Rapid Fire. Hunters have little melee AoE in WoW: Forever: the traps do the work." .. HKEYS .. AOE_NOTE,
    {
    HLV1,
    { "Level 10-40", {
        { TGT, HUM, HTRAP, FTRAP, RAP },
        { HUM, PETH, PATK, HMK, RAP },
        { TGT, HUM, "/cast [nomod] 19306", "/cast [nomod] 1495", RAP },
        { TGT, HUM, "/cast [nomod] 1317257", RAP },
        { TGT, HUM, "/cast [combat,nomod] 3045", "/cast [nomod] 1495", RAP },
    } },
    { "Level 40-60", {
        { TGT, HUM, HTRAP, FTRAP, RAP },
        { HUM, PETH, PATK, HMK, RAP },
        { TGT, HUM, "/cast [nomod] 19306", "/cast [nomod] 1495", RAP },
        { TGT, HUM, "/cast [nomod] 1317257", RAP },
        { TGT, HUM, "/cast [combat,nomod] 3045", "/cast [nomod] 1495", RAP },
    } },
})

local HELL = "/cast [nomod] 1949"
local WLK_AOE_NOTE = " Hellfire (from 30) is channelled while you stand in the pack and it also burns you: watch your health (Shift = Drain Life). If standing in the pack is too dangerous, hold Alt for Rain of Fire at your mouse cursor." .. AOE_NOTE
local function WLK_AOE(name, spec, head, dot1, dot2)
    return Flat(name, spec, head .. " Keys: Shift = Drain Life, Ctrl = Death Coil, Alt = Rain of Fire (at your cursor)." .. WLK_AOE_NOTE, {
    { "Level 1-10", {
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/cast [nomod] 686" },
    } },
    { "Level 10-40", {
        { CHN, TGT, WLM, HELL, "/cast [nomod] 686" },
        { CHN, WLM, dot1, HELL, "/cast [nomod] 686" },
        { CHN, WLM, dot2, HELL, "/cast [nomod] 686" },
        { CHN, WLM, PETB, PATK, HELL, "/cast [nomod] 686" },
    } },
    { "Level 40-60", {
        { CHN, TGT, WLM, HELL, "/cast [nomod] 686" },
        { CHN, WLM, dot1, HELL, "/cast [nomod] 686" },
        { CHN, WLM, dot2, HELL, "/cast [nomod] 686" },
        { CHN, WLM, PETB, PATK, HELL, "/cast [nomod] 686" },
    } },
    })
end
local DOT_COR = "/castsequence [nomod] reset=target/18 172, null"
local DOT_BOA = "/castsequence [nomod] reset=target/24 980, null"
local DOT_IMM = "/castsequence [nomod] reset=target/15 348, null"
local FAFF_AOE = WLK_AOE("RoninFDPS_Warlock_Aff_AoE", 265, "Affliction Warlock AoE for WoW: Forever. Corruption and Bane of Agony on your target, then Hellfire; Shadow Bolt before you learn Hellfire.", DOT_COR, DOT_BOA)
local FDEM_AOE = WLK_AOE("RoninFDPS_Warlock_Demo_AoE", 266, "Demonology Warlock AoE for WoW: Forever. Corruption and Immolate on your target, your demon on it, then Hellfire; Shadow Bolt before you learn Hellfire.", DOT_COR, DOT_IMM)
local FDES_AOE = WLK_AOE("RoninFDPS_Warlock_Destro_AoE", 267, "Destruction Warlock AoE for WoW: Forever. Immolate and Corruption on your target, then Hellfire; Shadow Bolt before you learn Hellfire.", DOT_IMM, DOT_COR)

local BLIZ = "/cast [nomod,@cursor] 10"
local AEX  = "/cast [nomod] 1449"
local FST  = "/cast [nomod,@cursor] 2120"
local FFRO_AOE = Flat("RoninFDPS_Mage_Frost_AoE", 64,
    "Frost Mage AoE for WoW: Forever. Cone of Cold on cooldown, Blizzard at your mouse cursor as the filler (point the mouse at the pack); Arcane Explosion before you learn Blizzard. The macro never breaks Blizzard while it channels. Keys: Shift = Evocation, Ctrl = Counterspell, Alt = Frost Nova." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, MGM, "/cast [nomod] 116", "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 116", "/cast [nomod] 133" },
    } },
    { "Level 10-40", {
        { CHN, TGT, MGM, "/cast [nomod] 120", BLIZ, "/cast [nomod] 116" },
        { CHN, TGT, MGM, BLIZ, AEX, "/cast [nomod] 116" },
    } },
    { "Level 40-60", {
        { CHN, TGT, MGM, "/cast [nomod] 120", BLIZ, "/cast [nomod] 116" },
        { CHN, TGT, MGM, BLIZ, "/cast [nomod] 116" },
        { CHN, TGT, MGM, "/cast [combat,nomod] 11426", BLIZ, "/cast [nomod] 116" },
    } },
})
local FFIR_AOE = Flat("RoninFDPS_Mage_Fire_AoE", 63,
    "Fire Mage AoE for WoW: Forever. Flamestrike at your mouse cursor (point the mouse at the pack), Blast Wave on cooldown, Cone of Cold, Arcane Explosion; Fireball before you learn them. Keys: Shift = Evocation, Ctrl = Counterspell, Alt = Frost Nova." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, MGM, "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 133" },
    } },
    { "Level 10-40", {
        { TGT, MGM, "/cast [nomod] 11113", FST, "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 120", AEX, "/cast [nomod] 133" },
        { TGT, MGM, FST, AEX, "/cast [nomod] 133" },
    } },
    { "Level 40-60", {
        { TGT, MGM, "/cast [nomod] 11113", FST, "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 120", AEX, FST },
        { TGT, MGM, FST, AEX, "/cast [nomod] 133" },
        { TGT, MGM, "/cast [combat,nomod] 11129", FST, "/cast [nomod] 133" },
    } },
})
local FARC_AOE = Flat("RoninFDPS_Mage_Arcane_AoE", 62,
    "Arcane Mage AoE for WoW: Forever. Arcane Explosion on the pack around you (stand in it, Frost Nova on Alt to hold them), Cone of Cold on cooldown, Arcane Power from 40; Frostbolt before you learn Arcane Explosion. Keys: Shift = Evocation, Ctrl = Counterspell, Alt = Frost Nova." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, MGM, "/cast [nomod] 5143", "/cast [nomod] 116", "/cast [nomod] 133" },
        { TGT, MGM, "/cast [nomod] 116", "/cast [nomod] 133" },
    } },
    { "Level 10-40", {
        { TGT, MGM, AEX, "/cast [nomod] 116" },
        { TGT, MGM, "/cast [nomod] 120", AEX, "/cast [nomod] 116" },
    } },
    { "Level 40-60", {
        { TGT, MGM, AEX, "/cast [nomod] 400574" },
        { TGT, MGM, "/cast [nomod] 120", AEX, "/cast [nomod] 400574" },
        { TGT, MGM, "/cast [combat,nomod] 12042", AEX, "/cast [nomod] 400574" },
    } },
})

local HURR = "/cast [nomod,@cursor] 16914"
local FBAL_AOE = Flat("RoninFDPS_Druid_Balance_AoE", 102,
    "Balance Druid AoE for WoW: Forever. Hurricane at your mouse cursor from 40 (point the mouse at the pack), Moonfire and Insect Swarm on your target, Wrath to fill; below 40 it plays like the single-target macro. The macro never breaks Hurricane while it channels. Keys: Shift = heal on yourself, Ctrl = Entangling Roots, Alt = Faerie Fire." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, BMA, "/castsequence [nomod] reset=target/12 8921, null", "/cast [nomod] 5176" },
        { TGT, BMA, "/cast [nomod] 5176" },
    } },
    { "Level 10-40", {
        { TGT, BMB, "/castsequence [nomod] reset=target/12 8921, null", "/cast [nomod] 5176" },
        { TGT, BMB, "/castsequence [nomod] reset=target/12 5570, null", "/cast [nomod] 5176" },
        { TGT, BMB, "/cast [nomod] 5176" },
    } },
    { "Level 40-60", {
        { CHN, TGT, UNMK, BMB, HURR, WRF },
        { CHN, UNMK, BMB, "/castsequence [nomod] reset=target/12 8921, null", WRF },
        { CHN, UNMK, BMB, "/castsequence [nomod] reset=target/12 5570, null", WRF },
        { CHN, TGT, UNMK, MKF, BMB, WRF },
    } },
})


-- ===== ROGUE (WoW: Forever, 4.4.2). Guides: Icy Veins wow-forever (Combat / Assassination / Subtlety), Warcraft Tavern leveling.
-- Rogues have no real AoE (only Blade Flurry, Combat): one macro per talent tree, Blade Flurry is in the Combat macro.
-- Combo points: no macro condition can read them, so builder -> finisher is ONE fixed castsequence (same text in every step =
-- one shared state, every press moves it on). It resets on a new target. A plain builder line after it never lets a step stall.
-- Keys: Shift = opener from Stealth, Ctrl = Kick (Gouge at 1-10), Alt = Evasion. The 255-letter limit keeps the keys in step 1
-- only for 10-40 / 40-60: hold the key, step 1 comes every second or third press.
local RTM1 = "/cast [mod:shift]53;[mod:ctrl]1776;[mod:alt]5277"
local RTMG = "/cast [mod:shift]703;[mod:ctrl]1766;[mod:alt]5277"
local RTMA = "/cast [mod:shift]8676;[mod:ctrl]1766;[mod:alt]5277"
local RCH1 = "/castsequence [nomod] reset=target 1752, 1752, 1752, 2098"
local RCH2 = "/castsequence [nomod] reset=target 1752, 1752, 5171, 1752, 1752, 1752, 2098"
local RCHM = "/castsequence [nomod] reset=target 399956, 5171, 399956, 399956, 1943, 399956, 399956, 2098"
local RCHH = "/castsequence [nomod] reset=target 16511, 5171, 16511, 16511, 16511, 1943, 16511, 16511, 16511, 1316709"
local RSS  = "/cast [nomod] 1752"
local RMU  = "/cast [nomod] 399956"
local RHE  = "/cast [nomod] 16511"
local RSH  = "/cast [nomod] 1329283"
local RRIP = "/cast [nomod] 14251"
local RBF  = "/cast [nomod] 13877"
local RAR  = "/cast [combat,nomod] 13750"
local RGS  = "/cast [nomod] 14278"
local RLV1 = { "Level 1-10", {
        { TGT, RTM1, RCH1, RSS },
        { RTM1, RCH1, RSS },
    } }
local function RLV2(extra)
    return { "Level 10-40", {
        { RTMG, RCH2, RSS },
        { TGT, RSH, RCH2, RSS },
        { TGT, extra, RCH2, RSS },
    } }
end
local RNOTE = " No AoE: rogues hit one target (Combat: Blade Flurry hits a second one). Keys: Shift = opener from Stealth, Ctrl = Kick (Gouge at 1-10), Alt = Evasion; hold the key, it fires within a few presses. Stealth, Vanish, Sprint, Sap, Blind, Kidney Shot and the poisons stay in your hands. Below 10: Sinister Strike x3, Eviscerate; from 10: Slice and Dice at 2 combo points, Eviscerate at 3. The combo chain starts again on every new target."
local FROG_C = Flat("RoninFDPS_Rogue_Combat", 260,
    "Combat Rogue for WoW: Forever (swords, maces or fist weapons). All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Sinister Strike builds, Slice and Dice at 2 combo points, Eviscerate at 3 (a fixed chain keeps Slice and Dice up more often than waiting for 5), Shank on cooldown, Riposte after a parry, Blade Flurry and Adrenaline Rush when ready (from their talents). Shift = Garrote from Stealth (behind the target)." .. RNOTE,
    {
    RLV1,
    { "Level 10-40", {
        { RTMG, RCH2, RSS },
        { TGT, RSH, RCH2, RSS },
        { TGT, RRIP, RCH2, RSS },
        { RBF, RCH2, RSS },
    } },
    { "Level 40-60", {
        { RTMG, RCH2, RSS },
        { TGT, RSH, RCH2, RSS },
        { TGT, RRIP, RCH2, RSS },
        { RBF, RCH2, RSS },
        { RAR, RCH2, RSS },
    } },
})
local FROG_A = Flat("RoninFDPS_Rogue_Assassin", 259,
    "Assassination Rogue for WoW: Forever. Levels 1-10, 10-40 (Sinister Strike), 40-60 (Mutilate: needs the talent and a dagger in both hands; without them use the Combat macro). 40-60: Mutilate, Slice and Dice, Mutilate x2, Rupture, Mutilate x2, Eviscerate, Shank on cooldown. Cold Blood and Expose Armor by hand. Shift = Garrote from Stealth (behind the target)." .. RNOTE,
    {
    RLV1,
    RLV2(RSH),
    { "Level 40-60", {
        { RTMG, RCHM, RMU },
        { TGT, RSH, RCHM, RMU },
        { TGT, RCHM, RMU },
    } },
})
local FROG_S = Flat("RoninFDPS_Rogue_Subtlety", 261,
    "Subtlety Rogue for WoW: Forever (daggers are best). Levels 1-10, 10-40 (Sinister Strike, Ghostly Strike), 40-60 (Hemorrhage, Slice and Dice, Hemorrhage x3, Rupture, Hemorrhage x3, Death Mark; needs the talents; Shank with Boot Knife and Ghostly Strike add combo points). Shank and Ghostly Strike on cooldown. Premeditation, Preparation and Vanish by hand. Shift = Garrote from Stealth (40-60: Ambush, needs a dagger, behind the target)." .. RNOTE,
    {
    RLV1,
    RLV2(RGS),
    { "Level 40-60", {
        { RTMA, RCHH, RHE },
        { TGT, RSH, RCHH, RHE },
        { TGT, RGS, RCHH, RHE },
    } },
})

Ronin.ForeverDPSSequences = {
    RoninFDPS_Paladin_Ret_AoE = FPAL_AOE,
    RoninFDPS_Warrior_AoE = FWAR_AOE,
    RoninFDPS_Warrior_Fury_AoE = FFUR_AOE,
    RoninFDPS_Shaman_Enh_AoE = FENH_AOE,
    RoninFDPS_Shaman_Ele_AoE = FELE_AOE,
    RoninFDPS_Hunter_AoE = FHUN_AOE,
    RoninFDPS_Hunter_MM_AoE = FHUN_MM_AOE,
    RoninFDPS_Hunter_Surv_AoE = FHUN_SV_AOE,
    RoninFDPS_Warlock_Aff_AoE = FAFF_AOE,
    RoninFDPS_Warlock_Demo_AoE = FDEM_AOE,
    RoninFDPS_Warlock_Destro_AoE = FDES_AOE,
    RoninFDPS_Mage_Frost_AoE = FFRO_AOE,
    RoninFDPS_Mage_Fire_AoE = FFIR_AOE,
    RoninFDPS_Mage_Arcane_AoE = FARC_AOE,
    RoninFDPS_Druid_Balance_AoE = FBAL_AOE,
    RoninFDPS_Paladin_Ret = FPAL,
    RoninFDPS_Warrior     = FWAR,
    RoninFDPS_Warrior_Fury = FFUR,
    RoninFDPS_Druid_Cat   = FDRU,
    RoninFDPS_Shaman_Enh  = FENH,
    RoninFDPS_Shaman_Ele  = FELE,
    RoninFDPS_Hunter = FHUN,
    RoninFDPS_Hunter_MM = FHUN_MM,
    RoninFDPS_Hunter_Surv = FHUN_SV,
    RoninFDPS_Druid_Balance = FBAL,
    RoninFDPS_Priest = FPRI,
    RoninFDPS_Warlock_Aff = FAFF,
    RoninFDPS_Warlock_Demo = FDEM,
    RoninFDPS_Warlock_Destro = FDES,
    RoninFDPS_Warlock_Aff_Wand = WANDW.aff,
    RoninFDPS_Warlock_Demo_Wand = WANDW.demo,
    RoninFDPS_Mage_Arcane = FARC,
    RoninFDPS_Mage_Fire   = FFIR,
    RoninFDPS_Mage_Frost  = FFRO,
    RoninFDPS_Rogue_Combat = FROG_C,
    RoninFDPS_Rogue_Assassin = FROG_A,
    RoninFDPS_Rogue_Subtlety = FROG_S,
}
