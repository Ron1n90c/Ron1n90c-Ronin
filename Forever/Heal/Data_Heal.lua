-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- Ronin Heal for WoW: Forever. Written from scratch for Ronin.
-- Heal target: the friend under your mouse, otherwise YOU. Levels 1-10, 10-40, 40-60.
-- Shift = emergency heal, Ctrl = interrupt / stun, Alt = dispel or totem. No [buff] conditions in Forever.
local _, Ronin = ...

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

local FHPA = "/cast [mod:shift,@mouseover,help][mod:shift,@player]635;[mod:alt,@mouseover,help][mod:alt,@player]1152"
local FHPB = "/cast [mod:shift,@mouseover,help][mod:shift,@player]635;[mod:alt,@mouseover,help][mod:alt,@player]4987"
local FHPC = "/cast [mod:shift,@mouseover,help][mod:shift,@player]19750;[mod:alt,@mouseover,help][mod:alt,@player]4987"
local FHDA = "/cast [mod:shift,@mouseover,help][mod:shift,@player]5185;[mod:alt,@mouseover,help][mod:alt,@player]2782"
local FHDB = "/cast [mod:shift,@mouseover,help][mod:shift,@player]8936;[mod:alt,@mouseover,help][mod:alt,@player]2782"
local FHSA = "/cast [mod:shift,@mouseover,help][mod:shift,@player]331;[mod:ctrl]8042;[mod:alt]5394"
local FHSB = "/cast [mod:shift,@mouseover,help][mod:shift,@player]8004;[mod:ctrl]8042;[mod:alt]5394"
local FHRA = "/cast [mod:shift,@mouseover,help][mod:shift,@player]2050"
local FHRB = "/cast [mod:shift,@mouseover,help][mod:shift,@player]2061;[mod:alt,@mouseover,help][mod:alt,@player]527"
local FHPX = "/cast [mod:shift,@player]635;[mod:ctrl]853"
local FHPY = "/cast [mod:shift,@player]19750;[mod:ctrl]853"
local FHDX = "/cast [mod:shift,@player]5185;[mod:ctrl]339"
local FHDY = "/cast [mod:shift,@player]8936;[mod:ctrl]339"
local FHSX = "/cast [mod:shift,@player]331;[mod:ctrl]8042;[mod:alt]5394"
local FHSY = "/cast [mod:shift,@player]8004;[mod:ctrl]8042;[mod:alt]5394"
local FHRX = "/cast [mod:shift,@player]2050;[mod:ctrl]8122;[mod:alt,@player]17"
local FHRY = "/cast [mod:shift,@player]2061;[mod:ctrl]8122;[mod:alt,@player]17"

local FH_PALADIN = Flat("RoninFHeal_Paladin", 65,
    "Holy Paladin for WoW: Forever. Levels 1-10, 10-40, 40-60. Keys: Shift = Holy Light (Flash of Light from 40), Alt = Cleanse / Purify on the friend under the mouse (Hammer of Justice: in the DPS macro or on its own key). Flash of Light is the main heal (best healing per mana), Holy Light comes now and then. Holy Shock and Light's Vigil are yours to press (Light's Vigil before big damage, Holy Shock right after). For damage (solo, leveling) use RoninFHeal_Paladin_Damage (same row). Hover a frame and hold the key: it heals the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself.",
    {
    { "Level 1-10", {
        { FHPA, "/cast [@mouseover,help][]635" },
    } },
    { "Level 10-40", {
        { FHPB, "/cast [@mouseover,help][]19750", "/cast [@mouseover,help][]635" },
        { FHPB, "/cast [@mouseover,help][]635", "/cast [@mouseover,help][]19750" },
    } },
    { "Level 40-60", {
        { FHPC, "/cast [@mouseover,help][]19750" },
        { FHPC, "/cast [@mouseover,help][]19750", "/cast [@mouseover,help][]635" },
        { FHPC, "/cast [@mouseover,help][]635", "/cast [@mouseover,help][]19750" },
    } },
})

local FH_DRUID = Flat("RoninFHeal_Druid", 105,
    "Restoration Druid for WoW: Forever. Levels 1-10, 10-40, 40-60. One heal macro for one friend and the whole group: Regrowth is the main heal, Rejuvenation now and then, Wild Growth on cooldown (it heals the group of the friend under your mouse) and Swiftmend when you have them; Healing Touch only before you learn Regrowth. Keys: Shift = Healing Touch (Regrowth from 10), Alt = Remove Curse on the friend under the mouse. Tranquility is yours to press. For damage (solo, leveling) use RoninFHeal_Druid_Damage (same row). Hover a frame and hold the key: it heals the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself.",
    {
    { "Level 1-10", {
        { FHDA, "/cast [@mouseover,help][]5185" },
        { FHDA, "/cast [@mouseover,help][]774", "/cast [@mouseover,help][]5185" },
    } },
    { "Level 10-40", {
        { FHDB, "/cast [@mouseover,help][]8936", "/cast [@mouseover,help][]5185" },
        { FHDB, "/cast [@mouseover,help][]774", "/cast [@mouseover,help][]8936" },
        { FHDB, "/cast [@mouseover,help][]8936", "/cast [@mouseover,help][]774" },
    } },
    { "Level 40-60", {
        { FHDB, "/cast [@mouseover,help][]8936" },
        { FHDB, "/cast [@mouseover,help][]408120", "/cast [@mouseover,help][]8936" },
        { FHDB, "/cast [@mouseover,help][]18562", "/cast [@mouseover,help][]8936" },
        { FHDB, "/cast [@mouseover,help][]8936", "/cast [@mouseover,help][]774" },
    } },
})

local FH_SHAMAN = Flat("RoninFHeal_Shaman", 264,
    "Restoration Shaman for WoW: Forever. Levels 1-10, 10-40, 40-60. One heal macro for one friend and the whole group: Riptide first when it is ready, Healing Wave is the main heal, Chain Heal from 40 (it jumps to hurt friends near the one under your mouse), Healing Stream Totem once a minute (from 20). Keys: Shift = Healing Wave (Lesser Healing Wave from 40), Ctrl = Earth Shock, Alt = Healing Stream Totem. Nature's Swiftness and Mana Tide Totem are yours to press. For damage (solo, leveling) use RoninFHeal_Shaman_Damage (same row). Hover a frame and hold the key: it heals the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself.",
    {
    { "Level 1-10", {
        { FHSA, "/cast [@mouseover,help][]331" },
    } },
    { "Level 10-40", {
        { FHSA, "/cast [@mouseover,help][]408521", "/cast [@mouseover,help][]331" },
        { FHSA, "/cast [@mouseover,help][]331", "/cast [@mouseover,help][]8004" },
        { FHSA, "/castsequence [nomod] reset=60 5394, null", "/cast [@mouseover,help][]331" },
    } },
    { "Level 40-60", {
        { FHSB, "/cast [@mouseover,help][]408521", "/cast [@mouseover,help][]331" },
        { FHSB, "/cast [@mouseover,help][]1064", "/cast [@mouseover,help][]331" },
        { FHSB, "/cast [@mouseover,help][]331", "/cast [@mouseover,help][]1064" },
        { FHSB, "/castsequence [nomod] reset=60 5394, null", "/cast [@mouseover,help][]1064" },
    } },
})

local FH_PRIEST = Flat("RoninFHeal_Priest", 257,
    "Holy / Discipline Priest for WoW: Forever. Levels 1-10, 10-40, 40-60. One heal macro for one friend and the whole group: Heal and Greater Heal are the main heals, Renew and Power Word: Shield, Prayer of Mending (it jumps through the group) when you have it, Prayer of Healing for your party at most once every 15 seconds (from 30). Flash Heal only on Shift (it costs a lot of mana). Keys: Shift = Lesser Heal (Flash Heal from 20), Alt = Dispel Magic (from 18) on the friend under the mouse (Psychic Scream: in the DPS macro). For damage (solo, leveling) use RoninFHeal_Priest_Damage (same row). Hover a frame and hold the key: it heals the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself.",
    {
    { "Level 1-10", {
        { FHRA, "/cast [@mouseover,help][]2050" },
        { FHRA, "/cast [@mouseover,help][]17", "/cast [@mouseover,help][]139", "/cast [@mouseover,help][]2050" },
    } },
    { "Level 10-40", {
        { FHRB, "/cast [@mouseover,help][]2054", "/cast [@mouseover,help][]2050" },
        { FHRB, "/cast [@mouseover,help][]139", "/cast [@mouseover,help][]2054" },
        { FHRB, "/cast [@mouseover,help][]17", "/cast [@mouseover,help][]2054" },
        { FHRB, "/castsequence [nomod] reset=15 596, null", "/cast [@mouseover,help][]2054" },
    } },
    { "Level 40-60", {
        { FHRB, "/cast [@mouseover,help][]2060", "/cast [@mouseover,help][]2054" },
        { FHRB, "/cast [@mouseover,help][]401859", "/cast [@mouseover,help][]2054" },
        { FHRB, "/cast [@mouseover,help][]139", "/cast [@mouseover,help][]2060" },
        { FHRB, "/cast [@mouseover,help][]17", "/cast [@mouseover,help][]2054" },
        { FHRB, "/castsequence [nomod] reset=15 596, null", "/cast [@mouseover,help][]2060" },
    } },
})

local FH_PALADIN_DMG = Flat("RoninFHeal_Paladin_Damage", 65,
    "Holy Paladin DAMAGE for WoW: Forever (solo, leveling). Levels 1-10, 10-40, 40-60. Seal of Righteousness on the first press of every fight and again after every third Holy Strike (about every 25-30 seconds), Judgement in every press, Holy Strike, Holy Shock when you have it, Exorcism on Undead and Demons, Hammer of Wrath below 20 %. Your melee swing starts by itself. Keys: Shift = Holy Light (Flash of Light from 40) on yourself, Ctrl = Hammer of Justice. Damage macro for solo and leveling: it attacks your target. One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself.",
    {
    { "Level 1-10", {
        { FHPX, "/targetenemy [noexists][dead]", "/startattack", "/cast 20271", "/castsequence reset=combat 20154, 679, 679, 679" },
    } },
    { "Level 10-40", {
        { FHPX, "/targetenemy [noexists][dead]", "/startattack", "/cast 20271", "/castsequence reset=combat 20154, 679, 679, 679" },
        { FHPX, "/targetenemy [noexists][dead]", "/startattack", "/cast 20271", "/cast [nomod] 1311606" },
        { FHPX, "/targetenemy [noexists][dead]", "/startattack", "/cast 20271", "/cast [nomod] 879" },
    } },
    { "Level 40-60", {
        { FHPY, "/targetenemy [noexists][dead]", "/startattack", "/cast 20271", "/castsequence reset=combat 20154, 679, 679, 679" },
        { FHPY, "/targetenemy [noexists][dead]", "/startattack", "/cast 20271", "/cast [nomod] 1311606" },
        { FHPY, "/targetenemy [noexists][dead]", "/startattack", "/cast 20271", "/cast [nomod] 879" },
        { FHPY, "/targetenemy [noexists][dead]", "/startattack", "/cast 20271", "/cast [nomod] 24275" },
    } },
})

local FH_DRUID_DMG = Flat("RoninFHeal_Druid_Damage", 105,
    "Restoration Druid DAMAGE for WoW: Forever (solo, leveling). Levels 1-10, 10-40, 40-60. Moonfire once on each target, Faerie Fire (from 18), Wrath to fill (it is cheap). Keys: Shift = Healing Touch (Regrowth from 10) on yourself, Ctrl = Entangling Roots. Damage macro for solo and leveling: it attacks your target. One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself.",
    {
    { "Level 1-10", {
        { FHDX, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/12 8921, null", "/cast [nomod] 5176" },
        { FHDX, "/targetenemy [noexists][dead]", "/cast [nomod] 5176" },
    } },
    { "Level 10-40", {
        { FHDY, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/12 8921, null", "/cast [nomod] 5176" },
        { FHDY, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/40 770, null", "/cast [nomod] 5176" },
        { FHDY, "/targetenemy [noexists][dead]", "/cast [nomod] 5176" },
    } },
    { "Level 40-60", {
        { FHDY, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/12 8921, null", "/cast [nomod] 5176" },
        { FHDY, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/40 770, null", "/cast [nomod] 5176" },
        { FHDY, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/12 5570, null", "/cast [nomod] 5176" },
        { FHDY, "/targetenemy [noexists][dead]", "/cast [nomod] 5176" },
    } },
})

local FH_SHAMAN_DMG = Flat("RoninFHeal_Shaman_Damage", 264,
    "Restoration Shaman DAMAGE for WoW: Forever (solo, leveling). Levels 1-10, 10-40, 40-60. Flame Shock once on each target, Earth Shock, Lightning Bolt to fill, Chain Lightning from 40. Keys: Shift = Healing Wave (Lesser Healing Wave from 40) on yourself, Ctrl = Earth Shock, Alt = Healing Stream Totem. Damage macro for solo and leveling: it attacks your target. One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself.",
    {
    { "Level 1-10", {
        { FHSX, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/12 8050, null", "/cast [nomod] 403" },
        { FHSX, "/targetenemy [noexists][dead]", "/cast [nomod] 403" },
    } },
    { "Level 10-40", {
        { FHSX, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/12 8050, null", "/cast [nomod] 403" },
        { FHSX, "/targetenemy [noexists][dead]", "/cast [nomod] 8042", "/cast [nomod] 403" },
        { FHSX, "/targetenemy [noexists][dead]", "/cast [nomod] 403" },
    } },
    { "Level 40-60", {
        { FHSY, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/12 8050, null", "/cast [nomod] 403" },
        { FHSY, "/targetenemy [noexists][dead]", "/cast [nomod] 421", "/cast [nomod] 403" },
        { FHSY, "/targetenemy [noexists][dead]", "/cast [nomod] 8042", "/cast [nomod] 403" },
        { FHSY, "/targetenemy [noexists][dead]", "/cast [nomod] 403" },
    } },
})

local FH_PRIEST_DMG = Flat("RoninFHeal_Priest_Damage", 257,
    "Holy / Discipline Priest DAMAGE for WoW: Forever (solo, leveling). Levels 1-10, 10-40, 40-60. Shadow Word: Pain once on each target, Holy Fire and Mind Blast on cooldown, Penance when you have it, wand to fill (Smite if you have no wand). Keys: Shift = Lesser Heal (Flash Heal from 20) on yourself, Ctrl = Psychic Scream, Alt = Power Word: Shield on yourself. Damage macro for solo and leveling: it attacks your target. One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself.",
    {
    { "Level 1-10", {
        { FHRX, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/18 589, null", "/cast [nomod] 585" },
        { FHRX, "/targetenemy [noexists][dead]", "/cast [nomod] 585" },
    } },
    { "Level 10-40", {
        { FHRY, "/castsequence [nomod] reset=target/18 589, null", "/cast [nomod,equipped:Wands]!5019;[nomod]585" },
        { FHRY, "/cast [nomod] 14914", "/cast [nomod] 8092", "/cast [nomod,equipped:Wands]!5019;[nomod]585" },
        { FHRY, "/targetenemy [noexists][dead]", "/cast [nomod] 402174", "/cast [nomod,equipped:Wands]!5019;[nomod]585" },
        { FHRY, "/targetenemy [noexists][dead]", "/cast [nomod,equipped:Wands]!5019;[nomod]585" },
    } },
    { "Level 40-60", {
        { FHRY, "/castsequence [nomod] reset=target/18 589, null", "/cast [nomod,equipped:Wands]!5019;[nomod]585" },
        { FHRY, "/cast [nomod] 14914", "/cast [nomod] 8092", "/cast [nomod,equipped:Wands]!5019;[nomod]585" },
        { FHRY, "/targetenemy [noexists][dead]", "/cast [nomod] 402174", "/cast [nomod,equipped:Wands]!5019;[nomod]585" },
        { FHRY, "/targetenemy [noexists][dead]", "/cast [nomod,equipped:Wands]!5019;[nomod]585" },
    } },
})

Ronin.ForeverHealSequences = {
    ["RoninFHeal_Paladin"] = FH_PALADIN,
    ["RoninFHeal_Druid"] = FH_DRUID,
    ["RoninFHeal_Shaman"] = FH_SHAMAN,
    ["RoninFHeal_Priest"] = FH_PRIEST,
    ["RoninFHeal_Paladin_Damage"] = FH_PALADIN_DMG,
    ["RoninFHeal_Druid_Damage"] = FH_DRUID_DMG,
    ["RoninFHeal_Shaman_Damage"] = FH_SHAMAN_DMG,
    ["RoninFHeal_Priest_Damage"] = FH_PRIEST_DMG,
}
