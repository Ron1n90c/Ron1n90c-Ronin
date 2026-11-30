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

local FHPA = "/cast [mod:shift,@mouseover,help][mod:shift,@player]635;[mod:ctrl]853;[mod:alt,@mouseover,help][mod:alt,@player]1152"
local FHPB = "/cast [mod:shift,@mouseover,help][mod:shift,@player]635;[mod:ctrl]853;[mod:alt,@mouseover,help][mod:alt,@player]4987"
local FHPC = "/cast [mod:shift,@mouseover,help][mod:shift,@player]19750;[mod:ctrl]853;[mod:alt,@mouseover,help][mod:alt,@player]4987"
local FHDA = "/cast [mod:shift,@mouseover,help][mod:shift,@player]5185;[mod:ctrl]339;[mod:alt,@mouseover,help][mod:alt,@player]2782"
local FHDB = "/cast [mod:shift,@mouseover,help][mod:shift,@player]8936;[mod:ctrl]339;[mod:alt,@mouseover,help][mod:alt,@player]2782"
local FHSA = "/cast [mod:shift,@mouseover,help][mod:shift,@player]331;[mod:ctrl]8042;[mod:alt]5394"
local FHSB = "/cast [mod:shift,@mouseover,help][mod:shift,@player]8004;[mod:ctrl]8042;[mod:alt]5394"
local FHRA = "/cast [mod:shift,@mouseover,help][mod:shift,@player]2050;[mod:ctrl]8122;[mod:alt,@mouseover,help][mod:alt,@player]527"
local FHRB = "/cast [mod:shift,@mouseover,help][mod:shift,@player]2061;[mod:ctrl]8122;[mod:alt,@mouseover,help][mod:alt,@player]527"
local FHPX = "/cast [mod:shift,@player]635;[mod:ctrl]853"
local FHPY = "/cast [mod:shift,@player]19750;[mod:ctrl]853"
local FHDX = "/cast [mod:shift,@player]5185;[mod:ctrl]339"
local FHDY = "/cast [mod:shift,@player]8936;[mod:ctrl]339"
local FHSX = "/cast [mod:shift,@player]331;[mod:ctrl]8042;[mod:alt]5394"
local FHSY = "/cast [mod:shift,@player]8004;[mod:ctrl]8042;[mod:alt]5394"
local FHRX = "/cast [mod:shift,@player]2050;[mod:ctrl]8122;[mod:alt,@player]17"
local FHRY = "/cast [mod:shift,@player]2061;[mod:ctrl]8122;[mod:alt,@player]17"

local FH_PALADIN = Flat("RoninFHeal_Paladin", 65,
    "Holy Paladin for WoW: Forever. Levels 1-10, 10-40, 40-60. Keys: Shift = Holy Light (Flash of Light from 40), Ctrl = Hammer of Justice, Alt = Cleanse / Purify on the friend under the mouse. Flash of Light is the main heal (best healing per mana), Holy Light comes now and then. Holy Shock and Light's Vigil are yours to press (Light's Vigil before big damage, Holy Shock right after). For damage (solo, leveling) use RoninFHeal_Paladin_Damage (same row). Hover a frame and hold the key: it heals the friend under your mouse, otherwise you. Ronin picks the level range for your level (Update at 10 and 40).",
    {
    { "Level 1-10", {
        { FHPA, "/cast [@mouseover,help][@player]635" },
    } },
    { "Level 10-40", {
        { FHPB, "/cast [@mouseover,help][@player]19750", "/cast [@mouseover,help][@player]635" },
        { FHPB, "/cast [@mouseover,help][@player]635", "/cast [@mouseover,help][@player]19750" },
    } },
    { "Level 40-60", {
        { FHPC, "/cast [@mouseover,help][@player]19750" },
        { FHPC, "/cast [@mouseover,help][@player]19750", "/cast [@mouseover,help][@player]635" },
        { FHPC, "/cast [@mouseover,help][@player]635", "/cast [@mouseover,help][@player]19750" },
    } },
})

local FH_DRUID = Flat("RoninFHeal_Druid", 105,
    "Restoration Druid for WoW: Forever. Levels 1-10, 10-40, 40-60. Keys: Shift = Healing Touch (Regrowth from 10), Ctrl = Entangling Roots, Alt = Remove Curse on the friend under the mouse. Regrowth is the main heal, Rejuvenation now and then, Lifebloom and Swiftmend when you have them, Healing Touch only before you learn Regrowth. Wild Growth is in the AoE macro; Tranquility is yours to press. For damage (solo, leveling) use RoninFHeal_Druid_Damage (same row). Hover a frame and hold the key: it heals the friend under your mouse, otherwise you. Ronin picks the level range for your level (Update at 10 and 40).",
    {
    { "Level 1-10", {
        { FHDA, "/cast [@mouseover,help][@player]5185" },
        { FHDA, "/cast [@mouseover,help][@player]774", "/cast [@mouseover,help][@player]5185" },
    } },
    { "Level 10-40", {
        { FHDB, "/cast [@mouseover,help][@player]8936", "/cast [@mouseover,help][@player]5185" },
        { FHDB, "/cast [@mouseover,help][@player]774", "/cast [@mouseover,help][@player]8936" },
        { FHDB, "/cast [@mouseover,help][@player]8936", "/cast [@mouseover,help][@player]774" },
    } },
    { "Level 40-60", {
        { FHDB, "/cast [@mouseover,help][@player]8936" },
        { FHDB, "/cast [@mouseover,help][@player]Lifebloom", "/cast [@mouseover,help][@player]774" },
        { FHDB, "/cast [@mouseover,help][@player]18562", "/cast [@mouseover,help][@player]8936" },
        { FHDB, "/cast [@mouseover,help][@player]8936", "/cast [@mouseover,help][@player]774" },
    } },
})

local FH_SHAMAN = Flat("RoninFHeal_Shaman", 264,
    "Restoration Shaman for WoW: Forever. Levels 1-10, 10-40, 40-60. Keys: Shift = Healing Wave (Lesser Healing Wave from 40), Ctrl = Earth Shock, Alt = Healing Stream Totem. Riptide first when it is ready, Healing Wave is the main heal; for group damage use the AoE macro (Chain Heal from 40). Nature's Swiftness and Mana Tide Totem are yours to press. For damage (solo, leveling) use RoninFHeal_Shaman_Damage (same row). Hover a frame and hold the key: it heals the friend under your mouse, otherwise you. Ronin picks the level range for your level (Update at 10 and 40).",
    {
    { "Level 1-10", {
        { FHSA, "/cast [@mouseover,help][@player]331" },
    } },
    { "Level 10-40", {
        { FHSA, "/cast [@mouseover,help][@player]Riptide", "/cast [@mouseover,help][@player]331" },
        { FHSA, "/cast [@mouseover,help][@player]331", "/cast [@mouseover,help][@player]8004" },
        { FHSA, "/cast [@mouseover,help][@player]8004", "/cast [@mouseover,help][@player]331" },
    } },
    { "Level 40-60", {
        { FHSB, "/cast [@mouseover,help][@player]Riptide", "/cast [@mouseover,help][@player]331" },
        { FHSB, "/cast [@mouseover,help][@player]331", "/cast [@mouseover,help][@player]1064" },
        { FHSB, "/cast [@mouseover,help][@player]1064", "/cast [@mouseover,help][@player]331" },
        { FHSB, "/cast [@mouseover,help][@player]Riptide", "/cast [@mouseover,help][@player]1064" },
    } },
})

local FH_PRIEST = Flat("RoninFHeal_Priest", 257,
    "Holy Priest for WoW: Forever. Levels 1-10, 10-40, 40-60. Keys: Shift = Lesser Heal (Flash Heal from 20), Ctrl = Psychic Scream, Alt = Dispel Magic on the friend under the mouse. Heal and Greater Heal are the main heals, Flash Heal only on Shift (it costs a lot of mana). Power Word: Shield, Renew, Prayer of Mending and Circle of Healing when you have them. Prayer of Healing is in the AoE macro (RoninFHeal_Priest_AoE). For damage (solo, leveling) use RoninFHeal_Priest_Damage (same row). Hover a frame and hold the key: it heals the friend under your mouse, otherwise you. Ronin picks the level range for your level (Update at 10 and 40).",
    {
    { "Level 1-10", {
        { FHRA, "/cast [@mouseover,help][@player]2050" },
        { FHRA, "/cast [@mouseover,help][@player]17", "/cast [@mouseover,help][@player]139" },
    } },
    { "Level 10-40", {
        { FHRB, "/cast [@mouseover,help][@player]Heal", "/cast [@mouseover,help][@player]2050" },
        { FHRB, "/cast [@mouseover,help][@player]139", "/cast [@mouseover,help][@player]Heal" },
        { FHRB, "/cast [@mouseover,help][@player]17", "/cast [@mouseover,help][@player]Heal" },
    } },
    { "Level 40-60", {
        { FHRB, "/cast [@mouseover,help][@player]2060", "/cast [@mouseover,help][@player]Heal" },
        { FHRB, "/cast [@mouseover,help][@player]139", "/cast [@mouseover,help][@player]2060" },
        { FHRB, "/cast [@mouseover,help][@player]Prayer of Mending", "/cast [@mouseover,help][@player]Heal" },
        { FHRB, "/cast [@mouseover,help][@player]17", "/cast [@mouseover,help][@player]Heal" },
        { FHRB, "/cast [@mouseover,help][@player]Circle of Healing", "/cast [@mouseover,help][@player]2060" },
    } },
})

local FH_DRUID_AOE = Flat("RoninFHeal_Druid_AoE", 105,
    "Restoration Druid AoE for WoW: Forever. Levels 1-10, 10-40, 40-60. Wild Growth on cooldown (when you have it), Rejuvenation and Regrowth on the friend under your mouse (move the mouse over the hurt friends), Swiftmend. Keys: Shift = Healing Touch (Regrowth from 10), Ctrl = Entangling Roots, Alt = Remove Curse. Tranquility is yours to press. AoE macro: use it when several friends take damage; the single-target macro for one friend. Hover a frame and hold the key: it heals the friend under your mouse, otherwise you. Ronin picks the level range for your level (Update at 10 and 40).",
    {
    { "Level 1-10", {
        { FHDA, "/cast [@mouseover,help][@player]774", "/cast [@mouseover,help][@player]5185" },
        { FHDA, "/cast [@mouseover,help][@player]5185" },
    } },
    { "Level 10-40", {
        { FHDB, "/cast [@mouseover,help][@player]774", "/cast [@mouseover,help][@player]8936" },
        { FHDB, "/cast [@mouseover,help][@player]8936", "/cast [@mouseover,help][@player]774" },
        { FHDB, "/cast [@mouseover,help][@player]774", "/cast [@mouseover,help][@player]5185" },
    } },
    { "Level 40-60", {
        { FHDB, "/cast [@mouseover,help][@player]Wild Growth", "/cast [@mouseover,help][@player]774" },
        { FHDB, "/cast [@mouseover,help][@player]774", "/cast [@mouseover,help][@player]8936" },
        { FHDB, "/cast [@mouseover,help][@player]Wild Growth", "/cast [@mouseover,help][@player]8936" },
        { FHDB, "/cast [@mouseover,help][@player]18562", "/cast [@mouseover,help][@player]774" },
    } },
})

local FH_SHAMAN_AOE = Flat("RoninFHeal_Shaman_AoE", 264,
    "Restoration Shaman AoE for WoW: Forever. Levels 1-10, 10-40, 40-60. Riptide on cooldown, Chain Heal on the friend under your mouse (from 40), Healing Stream Totem every minute (from 20), Healing Wave before Chain Heal. Keys: Shift = Healing Wave (Lesser Healing Wave from 40), Ctrl = Earth Shock, Alt = Healing Stream Totem. Mana Tide Totem is yours to press. AoE macro: use it when several friends take damage; the single-target macro for one friend. Hover a frame and hold the key: it heals the friend under your mouse, otherwise you. Ronin picks the level range for your level (Update at 10 and 40).",
    {
    { "Level 1-10", {
        { FHSA, "/cast [@mouseover,help][@player]331" },
    } },
    { "Level 10-40", {
        { FHSA, "/cast [@mouseover,help][@player]Riptide", "/cast [@mouseover,help][@player]331" },
        { FHSA, "/castsequence [nomod] reset=60 5394, null", "/cast [@mouseover,help][@player]331" },
        { FHSA, "/cast [@mouseover,help][@player]331" },
    } },
    { "Level 40-60", {
        { FHSB, "/cast [@mouseover,help][@player]Riptide", "/cast [@mouseover,help][@player]1064" },
        { FHSB, "/cast [@mouseover,help][@player]1064" },
        { FHSB, "/castsequence [nomod] reset=60 5394, null", "/cast [@mouseover,help][@player]1064" },
        { FHSB, "/cast [@mouseover,help][@player]1064", "/cast [@mouseover,help][@player]331" },
    } },
})

local FH_PRIEST_AOE = Flat("RoninFHeal_Priest_AoE", 257,
    "Holy Priest AoE for WoW: Forever. Levels 1-10, 10-40, 40-60. Prayer of Healing for your party (from 30), Circle of Healing and Prayer of Mending on the friend under your mouse (when you have them), Renew and Power Word: Shield to cover the group. Keys: Shift = Lesser Heal (Flash Heal from 20), Ctrl = Psychic Scream, Alt = Dispel Magic. Prayer of Healing costs a lot of mana: use this macro when several friends are hurt. AoE macro: use it when several friends take damage; the single-target macro for one friend. Hover a frame and hold the key: it heals the friend under your mouse, otherwise you. Ronin picks the level range for your level (Update at 10 and 40).",
    {
    { "Level 1-10", {
        { FHRA, "/cast [@mouseover,help][@player]2050" },
        { FHRA, "/cast [@mouseover,help][@player]17", "/cast [@mouseover,help][@player]139" },
    } },
    { "Level 10-40", {
        { FHRB, "/cast [@mouseover,help][@player]139", "/cast [@mouseover,help][@player]Heal" },
        { FHRB, "/cast 596", "/cast [@mouseover,help][@player]Heal" },
        { FHRB, "/cast [@mouseover,help][@player]17", "/cast [@mouseover,help][@player]139" },
    } },
    { "Level 40-60", {
        { FHRB, "/cast [@mouseover,help][@player]Circle of Healing", "/cast 596" },
        { FHRB, "/cast [@mouseover,help][@player]Prayer of Mending", "/cast 596" },
        { FHRB, "/cast [@mouseover,help][@player]139", "/cast 596" },
        { FHRB, "/cast [@mouseover,help][@player]17", "/cast [@mouseover,help][@player]2060" },
    } },
})

local FH_PALADIN_DMG = Flat("RoninFHeal_Paladin_Damage", 65,
    "Holy Paladin DAMAGE for WoW: Forever (solo, leveling). Levels 1-10, 10-40, 40-60. Seal of Righteousness once a fight, Judgement in every step, Holy Strike, Holy Shock and Exorcism when you have them, Hammer of Wrath on low targets. Keys: Shift = Holy Light (Flash of Light from 40) on yourself, Ctrl = Hammer of Justice. Damage macro for solo and leveling: it attacks your target. Ronin picks the level range for your level (Update at 10 and 40).",
    {
    { "Level 1-10", {
        { FHPX, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=combat/28 20154, null", "/cast 20271", "/cast 679" },
        { FHPX, "/targetenemy [noexists][dead]", "/cast 20271", "/cast 679" },
    } },
    { "Level 10-40", {
        { FHPX, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=combat/28 20154, null", "/cast 20271", "/cast 679" },
        { FHPX, "/targetenemy [noexists][dead]", "/cast 20271", "/cast [nomod] 20473", "/cast 679" },
        { FHPX, "/targetenemy [noexists][dead]", "/cast 20271", "/cast 679", "/cast [nomod] 879" },
    } },
    { "Level 40-60", {
        { FHPY, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=combat/28 20154, null", "/cast 20271", "/cast 679" },
        { FHPY, "/targetenemy [noexists][dead]", "/cast 20271", "/cast [nomod] 24275", "/cast [nomod] 20473", "/cast 679" },
        { FHPY, "/targetenemy [noexists][dead]", "/cast 20271", "/cast 679", "/cast [nomod] 879" },
    } },
})

local FH_DRUID_DMG = Flat("RoninFHeal_Druid_Damage", 105,
    "Restoration Druid DAMAGE for WoW: Forever (solo, leveling). Levels 1-10, 10-40, 40-60. Moonfire once on each target, Faerie Fire (from 18), Wrath to fill (it is cheap). Keys: Shift = Healing Touch (Regrowth from 10) on yourself, Ctrl = Entangling Roots. Damage macro for solo and leveling: it attacks your target. Ronin picks the level range for your level (Update at 10 and 40).",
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
    "Restoration Shaman DAMAGE for WoW: Forever (solo, leveling). Levels 1-10, 10-40, 40-60. Flame Shock once on each target, Earth Shock, Lightning Bolt to fill, Chain Lightning from 40. Keys: Shift = Healing Wave (Lesser Healing Wave from 40) on yourself, Ctrl = Earth Shock, Alt = Healing Stream Totem. Damage macro for solo and leveling: it attacks your target. Ronin picks the level range for your level (Update at 10 and 40).",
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
    "Holy Priest DAMAGE for WoW: Forever (solo, leveling). Levels 1-10, 10-40, 40-60. Shadow Word: Pain once on each target, Holy Fire and Mind Blast on cooldown, Penance when you have it, wand to fill (Smite if you have no wand). Keys: Shift = Lesser Heal (Flash Heal from 20) on yourself, Ctrl = Psychic Scream, Alt = Power Word: Shield on yourself. Damage macro for solo and leveling: it attacks your target. Ronin picks the level range for your level (Update at 10 and 40).",
    {
    { "Level 1-10", {
        { FHRX, "/targetenemy [noexists][dead]", "/castsequence [nomod] reset=target/18 589, null", "/cast [nomod] 585" },
        { FHRX, "/targetenemy [noexists][dead]", "/cast [nomod] 585" },
    } },
    { "Level 10-40", {
        { FHRY, "/castsequence [nomod] reset=target/18 589, null", "/cast [nomod,equipped:Wands]!Shoot;[nomod]585" },
        { FHRY, "/targetenemy [noexists][dead]", "/cast [nomod] 14914", "/cast [nomod] 8092", "/cast [nomod,equipped:Wands]!Shoot;[nomod]585" },
        { FHRY, "/targetenemy [noexists][dead]", "/cast [nomod] Penance", "/cast [nomod,equipped:Wands]!Shoot;[nomod]585" },
        { FHRY, "/targetenemy [noexists][dead]", "/cast [nomod,equipped:Wands]!Shoot;[nomod]585" },
    } },
    { "Level 40-60", {
        { FHRY, "/castsequence [nomod] reset=target/18 589, null", "/cast [nomod,equipped:Wands]!Shoot;[nomod]585" },
        { FHRY, "/targetenemy [noexists][dead]", "/cast [nomod] 14914", "/cast [nomod] 8092", "/cast [nomod,equipped:Wands]!Shoot;[nomod]585" },
        { FHRY, "/targetenemy [noexists][dead]", "/cast [nomod] Penance", "/cast [nomod,equipped:Wands]!Shoot;[nomod]585" },
        { FHRY, "/targetenemy [noexists][dead]", "/cast [nomod,equipped:Wands]!Shoot;[nomod]585" },
    } },
})

Ronin.ForeverHealSequences = {
    ["RoninFHeal_Paladin"] = FH_PALADIN,
    ["RoninFHeal_Druid"] = FH_DRUID,
    ["RoninFHeal_Shaman"] = FH_SHAMAN,
    ["RoninFHeal_Priest"] = FH_PRIEST,
    ["RoninFHeal_Druid_AoE"] = FH_DRUID_AOE,
    ["RoninFHeal_Shaman_AoE"] = FH_SHAMAN_AOE,
    ["RoninFHeal_Priest_AoE"] = FH_PRIEST_AOE,
    ["RoninFHeal_Paladin_Damage"] = FH_PALADIN_DMG,
    ["RoninFHeal_Druid_Damage"] = FH_DRUID_DMG,
    ["RoninFHeal_Shaman_Damage"] = FH_SHAMAN_DMG,
    ["RoninFHeal_Priest_Damage"] = FH_PRIEST_DMG,
}
