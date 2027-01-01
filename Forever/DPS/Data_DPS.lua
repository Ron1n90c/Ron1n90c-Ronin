-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- Ronin DPS - WoW: Forever.
local _, Ronin = ...
-- WoW: FOREVER (spell IDs, rank 1, no [buff]/[debuff] conditions)
-- Level ranges: 1-10, 10-40, 40-60. Modifiers: Shift = heal, Ctrl = interrupt, Alt = class extra.
-- Steps are ladders (2-3 spells, the first one that is ready is cast). V5.2: /startattack where the swing must start
-- (melee steps whose spells do not start it: seals, shocks, shouts).
-- ---------------------------------------------------------------------------
local TGT = "/targetenemy [noexists][dead]"

-- 5.6 (Ron1n, 24 Dec 2026): trinkets. Every damage macro uses the LOWER trinket (slot 14) from level 40, in combat, off the global
-- cooldown. Never the upper one: there sits the Insignia of a PvP player, and that press is his. Step numbers: tools/forever_trinkets.py.
Ronin.FTR = { --@@FTR@@
    RoninFDPS_Druid_Balance = 2,
    RoninFDPS_Druid_Balance_AoE = 2,
    RoninFDPS_Druid_Cat = 1,
    RoninFDPS_Hunter = 4,
    RoninFDPS_Hunter_AoE = 2,
    RoninFDPS_Hunter_MM = 6,
    RoninFDPS_Hunter_MM_AoE = 4,
    RoninFDPS_Hunter_Surv = 6,
    RoninFDPS_Hunter_Surv_AoE = 5,
    RoninFDPS_Mage_Arcane = 4,
    RoninFDPS_Mage_Arcane_AoE = 4,
    RoninFDPS_Mage_Fire = 4,
    RoninFDPS_Mage_Fire_AoE = 4,
    RoninFDPS_Mage_Frost = 3,
    RoninFDPS_Mage_Frost_AoE = 3,
    RoninFDPS_Mage_Wand = 2,
    RoninFDPS_Paladin_Ret = 2,
    RoninFDPS_Paladin_Ret_AoE = 3,
    RoninFDPS_Paladin_Shock = 3,
    RoninFDPS_Paladin_Shock_AoE = 4,
    RoninFDPS_Priest = 3,
    RoninFDPS_Rogue_Assassin = 3,
    RoninFDPS_Rogue_Combat = 5,
    RoninFDPS_Rogue_Subtlety = 9,
    RoninFDPS_Shaman_Ele = 2,
    RoninFDPS_Shaman_Ele_AoE = 3,
    RoninFDPS_Shaman_Enh = 4,
    RoninFDPS_Shaman_Enh_AoE = 1,
    RoninFDPS_Warlock_Aff = 6,
    RoninFDPS_Warlock_Aff_AoE = 1,
    RoninFDPS_Warlock_Aff_Wand = 5,
    RoninFDPS_Warlock_Demo = 5,
    RoninFDPS_Warlock_Demo_AoE = 1,
    RoninFDPS_Warlock_Demo_Wand = 2,
    RoninFDPS_Warlock_Destro = 3,
    RoninFDPS_Warlock_Destro_AoE = 1,
    RoninFDPS_Warrior = 5,
    RoninFDPS_Warrior_AoE = 5,
    RoninFDPS_Warrior_Fury = 3,
    RoninFDPS_Warrior_Fury_AoE = 4,
}
local function Flat(name, specID, notes, versions)
    local v = {}
    for i, x in ipairs(versions) do
        local loop = { Type = "Loop", StepFunction = "Priority", Repeat = "1" }
        local seen = {}
        for n, m in ipairs(x[2]) do
            if x[1] == "Level 40-60" and Ronin.FTR[name] == n then   -- 5.6: the lower trinket, right behind the key line
                local c, key = {}, false   -- right behind the key line; a step without keys: before its first spell
                for _, l in ipairs(m) do if l:find("[mod:", 1, true) then key = true end end
                for _, l in ipairs(m) do
                    if not key and not c.t and l:sub(1, 5) == "/cast" then c.t = true; c[#c + 1] = "/use [combat]14" end
                    c[#c + 1] = l
                    if key and not c.t and l:find("[mod:", 1, true) then c.t = true; c[#c + 1] = "/use [combat]14" end
                end
                m = c
            end
            local text = table.concat(m, "\n")
            if x[2].ring or not seen[text] then seen[text] = true; loop[#loop + 1] = { Type = "Action", type = "macro", macro = text } end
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
-- V5.3: levels 1-10 have no Consecration (trainer 20): the 1-10 seal steps leave the Alt line out, so /startattack fits in
-- German (inline string: the main chunk is at Lua's 200-local limit)
local PM   = "/cast [mod:shift,@player]19750;[mod:ctrl]853;[mod:alt]26573"
-- Judgement no longer uses up the seal in Forever. 4.7.8 (player report + Ron1n, 13 Dec 2026): a castsequence
-- "reset=28" only resets after 28 s WITHOUT a press, so in a long boss fight the seal ran out and never came back.
-- 4.7.8: the seal before the pull ([nocombat]) + a refresh step (GSE Repeat). 4.9.0 (18 Dec 2026, player: "seal recast
-- every 4 seconds"): GSE resets a sequence to step 1 when combat ends, so the pull line + the refresh at the start of the
-- round put the seal on twice per mob. The pull lines are gone: the refresh step (a GSE Repeat at the start of the round,
-- layouts.json) is the first press of every fight and comes again once per round in long fights.
-- V5.2 (20 Dec 2026, Ron1n + players: "the seal hangs in long fights / trains", "Seal of Fury over and over"): the seal
-- is now timed by Holy Strike, not by the press rate: one castsequence "seal, Holy Strike x3" (reset=combat). The first
-- press of every fight puts the seal on, then three Holy Strikes (about 25-30 s, the seal lasts 30), then the seal again.
-- Leveling = one seal per mob, long fights and trains = a fresh seal before it runs out, at any press speed. Seal of
-- Seal of Righteousness up to 40, Seal of Command (the Retribution talent) from 40 (two chains do not fit 255 letters).
-- No [nomod]: with Shift / Ctrl / Alt the modifier line above plays first.
-- Exorcism (Undead / Demon only) and Hammer of Wrath (target below 20 %) are GSE Repeat steps tried every few clicks
-- (layouts.json): on any other target they ended the press ("Invalid target" in 15 % of the presses of Ron1n's log).
-- /startattack (V5.2, Ron1n: the old "no /startattack" rule is gone): seals and Judgement never start the melee swing.
local PSQA = "/castsequence reset=combat 20154, 679, 679, 679"   -- V5.3 (Ron1n, level 2 Paladin: "it never attacked"): Holy Strike comes at 6, so these steps get /startattack too (German 251 of 255)
local PSQB = "/castsequence reset=combat 20375, 679, 679, 679"
local SRA  = "/startattack"
local SRC  = "/cast [nomod]879"
local FPAL = Flat("RoninFDPS_Paladin_Ret", 70,
    "Retribution Paladin for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. The seal comes on the first press of every fight and again after every third Holy Strike (about every 25-30 seconds), so it never runs out in long fights and trains and is not recast for nothing: Seal of Righteousness up to level 40, Seal of Command (the Retribution talent) from 40. Judgement in every press, Exorcism on Undead and Demons, Hammer of Wrath below 20 %. Your melee swing starts by itself. Keys: Shift = Holy Light / Flash of Light, Ctrl = Hammer of Justice, Alt = Consecration.",
    {
    { "Level 1-10", {
        { TGT, SRA, "/cast [mod:shift,@player]635;[mod:ctrl]853", "/cast 20271", PSQA },
    } },
    { "Level 10-40", {
        { TGT, PMA, "/cast 20271", PSQA },
        { TGT, SRA, PMA, "/cast 20271", SRC },
    } },
    { "Level 40-60", {
        { TGT, SRA, PM, "/cast 20271", PSQB },
        { TGT, SRA, PM, "/cast 20271", SRC },
        { TGT, SRA, PM, "/cast 20271", "/cast [nomod]24275" },
    } },
})

-- PALADIN SHOCKADIN ALL IN (4.7.8, Ron1n's request): Holy + Retribution hybrid, spell power, Seal of Righteousness.
-- Everything that hits goes out on cooldown: Holy Shock, Judgement, Holy Strike, Consecration, Exorcism, Hammer of
-- Wrath, Divine Favor (off the GCD, right before Holy Shock, so that Holy Shock crits); 4.8.3: Holy Strike leads its own step at 40-60 again (Hammer of Wrath ended the press above 20 % health). Mana hungry on purpose ("All In").
local SHD  = "/cast [nomod]20216"
local CONSA_SH = "/cast [nomod]26573"
local SHK  = "/cast [nomod]1311606"
local FPAL_SHOCK = Flat("RoninFDPS_Paladin_Shock", 70,
    "Shockadin single target for WoW: Forever, built to save mana: Holy Shock and Judgement on cooldown, Holy Strike, Seal of Righteousness on the first press of every fight and again after every third Holy Strike (about every 25-30 seconds), no automatic Consecration (the AoE macro has it), Exorcism on Undead and Demons, Hammer of Wrath below 20 %, Divine Favor with its talent. Your melee swing starts by itself. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Holy Shock and Divine Favor need their talents; until then Holy Strike plays. Keys: Shift = Holy Light / Flash of Light, Ctrl = Hammer of Justice, Alt = Consecration.",
    {
    -- V5.2: the seal comes from the Holy Strike chain (see Retribution above); Holy Shock leads its own step (without it
    -- the step plays the chain); Exorcism / Hammer of Wrath are GSE Repeat steps (layouts.json).
    { "Level 1-10", {
        { TGT, SRA, "/cast [mod:shift,@player]635;[mod:ctrl]853", "/cast 20271", PSQA },
    } },
    { "Level 10-40", {
        { TGT, PMA, "/cast 20271", PSQA },
        { TGT, SRA, PMA, "/cast 20271", SHD, SHK },
        { TGT, SRA, PMA, "/cast 20271", SRC },
    } },
    { "Level 40-60", {
        { TGT, SRA, PM, "/cast 20271", "/castsequence reset=combat 20154, 679, 679, 679" },
        { TGT, SRA, PM, "/cast 20271", SHD, SHK },
        { TGT, SRA, PM, "/cast 20271", SRC },
        { TGT, SRA, PM, "/cast 20271", "/cast [nomod]24275" },
    } },
})

-- 4.8.7 (player request, controller): Shockadin AoE = the All In steps with Consecration; the single-target macro above has no automatic Consecration.
-- (defined inline in the sequence table at the end of this file: the main chunk is at the 200 local limit)

-- WARRIOR (Battle Stance DPS): Rend per target, Mortal Strike, Overpower, Execute, Heroic Strike.
-- V5.2 (Ron1n, 20 Dec 2026: the "no /startattack" rule is gone): every Warrior step starts the melee swing.
-- V5.3.1 (Ron1n, 21 Dec 2026): Ctrl = Hamstring (Pummel is learned at 38 and needs Berserker Stance: in Battle Stance Ctrl did
-- nothing); Fury 40-60 fights in Berserker Stance, so Ctrl stays Pummel there.
local WM  = "/startattack\n/cast [mod:shift]402927;[mod:ctrl]1715;[mod:alt]5246"
local BATTLE = "/cast [nostance:1] 2457"
-- V5.2 (two players: "Fury spams only Battle Shout"): no Battle Shout at the start of every fight any more (the first
-- rage of every mob went into it, the shout lasts 2 minutes): only the refresh step BSR, once per round in long fights.
-- V5.3.2 (Ron1n, 21 Dec 2026): Bloodrage (level 10, off the GCD, 60 s) as a line behind the lead in one step per range,
-- only where Ronin Simulation (real rage, 40 seeds) showed every spell cast as often or more. Since 28 Dec 2026 also Arms and Fury 40-60.
local BSH = "/cast [nomod] 78"
local BSR = "/cast [nomod] 6673"   -- 4.8: refresh step (last step, about every 90 presses, layouts.json "loops"): Battle Shout comes back in long fights
local FWAR = Flat("RoninFDPS_Warrior", 71,
    "Arms Warrior DPS for WoW: Forever, Battle Stance. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Mortal Strike needs its talent (40+); until then Heroic Strike fills. Bloodrage (from 10, off the global cooldown) gives rage. Spearing Strike joins in when you have the talent. Keys: Shift = Victory Rush, Ctrl = Hamstring (slows a target that runs away), Alt = Intimidating Shout.",
    {
    { "Level 1-10", {
        { TGT, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, WM, "/cast [nomod] 78" },
    } },
    { "Level 10-40", {
        { TGT, BATTLE, WM, "/cast [nomod] 12294", "/cast [nomod] 7384", "/cast [nomod] 78" },
        { TGT, BATTLE, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, BATTLE, WM, "/cast [nomod] 5308", "/cast [nomod] 7384", "/cast [nomod] 78" },
        { TGT, BATTLE, WM, "/cast [nomod] 7384", "/cast [nomod] 78" },   -- V5.2: after a dodge (Repeat step)
        { TGT, BATTLE, WM, "/cast [nomod] 78", "/cast [combat,nomod] 2687" },
    } },
    { "Level 40-60", {
        -- 28 Dec 2026 (log L-STVHEL4T): Heroic Strike took the rage of Mortal Strike and there was no Bloodrage. Overpower, Execute and Battle Shout are GSE Repeat
        -- steps, the order stands in layouts.json (rust/arms_search.py, damage per cast from that log).
        { TGT, BATTLE, WM, "/cast [combat,nomod] 2687", "/cast [nomod] 12294", "/cast [nomod] 1240193" },
        { TGT, BATTLE, WM, "/cast [nomod] 1310222", "/cast [nomod] 12294", "/cast [nomod] 1240193" },
        { TGT, BATTLE, WM, "/cast [nomod] 1240193", "/cast [nomod] 12294" },
        { "/targetenemy [noharm][dead]", BATTLE, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 12294", "/cast [nomod] 1240193" },
        { BATTLE, WM, "/cast [nomod] 78", "/cast [nomod] 12294" },
        { TGT, BATTLE, WM, "/cast [nomod] 7384", "/cast [nomod] 12294" },
        { TGT, BATTLE, WM, "/cast [nomod] 5308", "/cast [nomod] 7384" },
        { BATTLE, WM, BSR, "/cast [nomod] 78" },
    } },
})


-- WARRIOR FURY (Berserker Stance from level 30 up; below that it fights like the Arms macro).
local BERS = "/cast [nostance:3] 2458"
local WANDW = {}   -- one local only (Lua: max 200 locals in the file)
WANDW.dw = "/castsequence [nomod] reset=combat 12328, null"   -- 26 Dec 2026, guide: Fury has it (talent, 30)
local FFUR = Flat("RoninFDPS_Warrior_Fury", 72,
    "Fury Warrior DPS for WoW: Forever. Death Wish once per fight when you have the talent. Levels 1-10, 10-40 (Battle Stance until you learn Berserker Stance), 40-60 (Berserker Stance: Whirlwind, Bloodthirst, Execute). Bloodrage (from 10, off the global cooldown) gives rage at 10-40. Keys: Shift = Victory Rush, Ctrl = Hamstring (40-60 in Berserker Stance: Pummel), Alt = Intimidating Shout.",
    {
    { "Level 1-10", {
        { TGT, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, WM, "/cast [nomod] 78" },
    } },
    { "Level 10-40", {
        { TGT, BATTLE, WM, "/cast [nomod] 7384", "/cast [nomod] 5308", "/cast [nomod] 78" },
        { TGT, BATTLE, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { BATTLE, WM, WANDW.dw, "/cast [nomod] 5308", "/cast [nomod] 78" },
        { BATTLE, WM, BSR, "/cast [nomod] 78", "/cast [combat,nomod] 2687" },
    } },
    { "Level 40-60", {
        -- 28 Dec 2026: real fights of a level 60 Fury Warrior (log L-66N3C9KN, 97 fights): rage was always short, Heroic Strike took it from Bloodthirst, and
        -- the one target macro had no Bloodrage. Now Bloodrage at once, Execute and Battle Shout are GSE Repeat steps, the order stands in layouts.json.
        { TGT, BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", "/cast [combat,nomod] 2687", "/cast [nomod] 1680", "/cast [nomod] 23881" },
        { TGT, BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", "/cast [nomod] 23881", "/cast [nomod] 1680" },
        { BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", WANDW.dw, "/cast [nomod] 23881" },
        { TGT, BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", "/cast [nomod] 78", "/cast [nomod] 23881" },
        { TGT, BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", "/cast [nomod] 5308", "/cast [nomod] 23881" },
        { BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", BSR, "/cast [nomod] 78" },
    } },
})

-- DRUID CAT (made from RoninForever_Druid): caster below the Cat Form, then Claw, Rake, Rip, Ferocious Bite (short chains: finishers in short fights too).
local CM  = "/cast [mod:shift,@player]5185;[mod:ctrl]1238122"
-- 4.4.3: [noform] only (form numbers count only the forms you HAVE: without Aquatic Form, Cat is 2 and [noform:3] toggled you out)
-- V5.3 (20 Dec 2026, player log: "Claw: Must be in Cat Form" x80, the druid was in Bear Form): [form:1] = Bear / Dire Bear
-- (always the first form, level 10), so the macro also shifts Bear -> Cat.
-- V5.3b (20 Dec 2026, Ron1n): "!" = never cancel Cat Form. A druid without Bear Form has Cat as form 1, so [form:1]
-- would toggle Cat off; with "!" a press in Cat Form simply stays in Cat.
local CAT = "/cast [noform][form:1] !768"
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
    "Enhancement Shaman for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Healing Wave, Ctrl = Earth Shock, Alt = totems (Strength of Earth, then Searing / Windfury Totem; press again for the next one). Your melee swing starts by itself. Put the weapon imbue (Windfury Weapon) and Lightning Shield on by hand. From 10 the macro does not cast Lightning Bolt in melee (it resets your swing below 5 Maelstrom Weapon stacks): press it yourself at 5 stacks.",
    {
    { "Level 1-10", {
        { TGT, "/startattack", SMA, "/cast [nomod] 403" },
        { TGT, "/startattack", SMA, "/cast [nomod] 8042", "/cast [nomod] 403" },
    } },
    { "Level 10-40", {
        { TGT, "/startattack", SM, TOTA, "/cast [nomod] 17364", "/cast [nomod] 8042" },
        { SM, "/startattack", TOTA, "/castsequence [nomod] reset=target 8050, 17364", "/cast [nomod] 17364" },
        { TGT, "/startattack", SM, TOTA, "/cast [nomod] 8042", "/cast [nomod] 17364" },
    } },
    { "Level 40-60", {
        { TGT, "/startattack", SM, TOTB, "/cast [nomod] 17364", "/cast [nomod] 8042" },
        { SM, "/startattack", TOTB, "/castsequence [nomod] reset=target 8050, 17364", "/cast [nomod] 17364" },
        { SM, "/startattack", TOTB, "/cast [combat] 425336", "/cast [nomod] 17364", "/cast [nomod] 408341" },
        { "/startattack", SM, TOTB, "/cast [nomod] 8042", "/cast [nomod] 408341" },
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
-- Warlock keys: Shift = Drain Life, Ctrl = Fear (from 40: Death Coil, level 42), Alt = Rain of Fire at your cursor.
-- Mage keys: Shift = Evocation, Ctrl = Counterspell, Alt = Frost Nova. No wand lines (Shoot is a toggle): use your wand by hand.
-- DoTs are single-spell castsequences with a fallback cast, so they never stall on a spell you have not learned yet.
-- V5.3.1 (Ron1n, 21 Dec 2026): Ctrl = Fear below 40 (Death Coil comes at 42, Ctrl did nothing before), Death Coil from 40.
local WLM  = "/cast [mod:shift]689;[mod:ctrl]5782;[mod:alt,@cursor]5740"
local WRK  = "/cast [nomod] 1316697"
local LCH  = "/stopmacro [channeling]"
local PETA = "/cast [nopet,nodead]688"
local PETB = "/cast [nopet,nodead]697"
local PATK = "/petattack"
local MGM  = "/cast [mod:shift]12051;[mod:ctrl]2139;[mod:alt]122"
-- 5.4: Counterspell is level 24, so the 1-10 steps have Polymorph (8) on Ctrl, written out (this file is at the 200-local limit).
local FAFF = Flat("RoninFDPS_Warlock_Aff", 265,
    "Affliction Warlock for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Drain Life, Ctrl = Fear (from 40: Death Coil, learned at 42), Alt = Rain of Fire (at your cursor). The macro summons your Imp (1-10) or Voidwalker and sends it in. Wrack (the Forever filler, a channel) is used when you know it, otherwise Shadow Bolt. Use your wand and Life Tap by hand.",
    {
    { "Level 1-10", {
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target/24 980, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/cast [nomod] 686" },
    } },
    { "Level 10-40", {
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target 172, 686, 686", "/cast [nomod] 686" },
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target 980, 686", "/cast [nomod] 686" },
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target 18265, 686", "/cast [nomod] 686" },
        { LCH, TGT, WLM, "/castsequence [nomod] reset=target 348, 686", "/cast [nomod] 686" },
        { LCH, TGT, WLM, PETB, PATK, "/cast [nomod] 686" },
    } },
    { "Level 40-60", {
        { LCH, TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", "/castsequence [nomod] reset=target 172, 1316697", WRK, "/cast [nomod] 686" },
        { LCH, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", "/castsequence [nomod] reset=target 980, 1316697", WRK, "/cast [nomod] 686" },
        { LCH, TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", "/castsequence [nomod] reset=target/30 18265, null", WRK, "/cast [nomod] 686" },
        { LCH, TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", "/castsequence [nomod] reset=target 348, 1316697", WRK, "/cast [nomod] 686" },
        { LCH, TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", "/castsequence [nomod] reset=target/60 440892, null", WRK, "/cast [nomod] 686" },
        { LCH, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", PETB, PATK, WRK, "/cast [nomod] 686" },
    } },
})
local FDEM = Flat("RoninFDPS_Warlock_Demo", 266,
    "Demonology Warlock for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Drain Life, Ctrl = Fear (from 40: Death Coil, learned at 42), Alt = Rain of Fire (at your cursor). The macro summons your Imp (1-10) or Voidwalker and sends it in; swap the summon line for your Succubus after 20 if you prefer. Soul Link is refreshed out of combat.",
    {
    { "Level 1-10", {
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target/24 980, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/cast [nomod] 686" },
    } },
    { "Level 10-40", {
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target 172, 686", "/cast [nomod] 686" },
        { WLM, PETB, PATK, "/castsequence [nomod] reset=target 348, 686", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target 980, 686", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=target/15 5676, null", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/castsequence [nomod] reset=combat 19028, null", "/cast [nomod] 686" },
    } },
    { "Level 40-60", {
        { TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", PATK, "/castsequence [nomod] reset=target 172, 686, 686", "/cast [nomod] 686" },
        { "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", PETB, PATK, "/castsequence [nomod] reset=target 348, 686", "/cast [nomod] 686" },
        { TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", PATK, "/castsequence [nomod] reset=target 980, 686", "/cast [nomod] 686" },
        { TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", PATK, "/castsequence [nomod] reset=target/15 5676, null", "/cast [nomod] 686" },
        { TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", PATK, "/castsequence [nomod] reset=combat 19028, null", "/cast [nomod] 686" },
    } },
})
local FDES = Flat("RoninFDPS_Warlock_Destro", 267,
    "Destruction Warlock for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Drain Life, Ctrl = Fear (from 40: Death Coil, learned at 42), Alt = Rain of Fire (at your cursor). Shadowburn from 20, Conflagrate from 25, Incinerate from 40. The macro summons your Imp (1-10) or Voidwalker and sends it in.",
    {
    { "Level 1-10", {
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/15 348, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/castsequence [nomod] reset=target/18 172, null", "/cast [nomod] 686" },
        { TGT, WLM, PETA, PATK, "/cast [nomod] 686" },
    } },
    { "Level 10-40", {
        { WLM, PETB, PATK, "/castsequence [nomod] reset=target 348, 686", "/cast [nomod] 686" },
        { TGT, WLM, PATK, "/cast [nomod] 1293817", "/cast [nomod] 17877", "/cast [nomod] 686" },
        { WLM, PETB, PATK, "/castsequence [nomod] reset=target 172, 686", "/cast [nomod] 686" },
        { TGT, WLM, PETB, PATK, "/cast [nomod] 686" },
    } },
    { "Level 40-60", {
        { "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", "/castsequence [nomod] reset=target 348, 412758", "/cast [nomod] 412758", "/cast [nomod] 686" },
        { TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", PATK, "/cast [nomod] 1293817", "/cast [nomod] 17877", "/cast [nomod] 412758", "/cast [nomod] 686" },
        { "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", "/castsequence [nomod] reset=target 172, 412758", "/cast [nomod] 412758", "/cast [nomod] 686" },
        { "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", "/castsequence [nomod] reset=target 980, 412758", "/cast [nomod] 412758", "/cast [nomod] 686" },
        { TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", PETB, PATK, "/cast [nomod] 412758", "/cast [nomod] 686" },
    } },
})
-- 4.6.1 (Ron1n, 9 Dec 2026): Warlock WAND macros for leveling (Affliction, Demonology). DoTs once per target, the demon
-- on the target, then the wand (Shadow Bolt when you have no wand): the classic mana-saving way to level a Warlock.
-- Same keys as the main macro. The wand line keeps "!Shoot" so a press never stops the wand that is already firing.
do
local WWND = "/cast [nomod,equipped:Wands]!5019;[nomod]686"
local TGTW = "/targetenemy [noharm][dead]"
local WLW  = "/cast [mod:shift]689;[mod:ctrl]5782"   -- shorter keys: German names must fit 255 (no Rain of Fire in a wand macro)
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
    "Affliction Warlock WAND for WoW: Forever (leveling, saves mana). All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Drain Life, Ctrl = Fear (from 40: Death Coil, learned at 42). Corruption, Bane of Agony and Siphon Life once per target, your demon on it, then your wand (Shadow Bolt if you have no wand). Life Tap by hand. For faster kills use the normal Affliction macro.",
    {
    WD1,
    { "Level 10-40", {
        { LCH, TGTW, WLW, WDC, WWND },
        { LCH, TGTW, WLW, WDA, WWND },
        { LCH, TGTW, WLW, "/castsequence [nomod] reset=target/30 18265, null", WWND },
        { LCH, TGTW, WLW, PETB, PATK, WWND },
    } },
    { "Level 40-60", {
        { LCH, TGTW, "/cast [mod:shift]689;[mod:ctrl]6789", WDC, WWND },
        { LCH, TGTW, "/cast [mod:shift]689;[mod:ctrl]6789", WDA, WWND },
        { LCH, TGTW, "/cast [mod:shift]689;[mod:ctrl]6789", "/castsequence [nomod] reset=target/30 18265, null", WWND },
        { LCH, TGTW, "/cast [mod:shift]689;[mod:ctrl]6789", "/castsequence [nomod] reset=target/60 440892, null", WWND },
        { LCH, TGTW, "/cast [mod:shift]689;[mod:ctrl]6789", PETB, PATK, WWND },
    } },
})
WANDW.demo = Flat("RoninFDPS_Warlock_Demo_Wand", 266,
    "Demonology Warlock WAND for WoW: Forever (leveling, saves mana). All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Drain Life, Ctrl = Fear (from 40: Death Coil, learned at 42). Corruption, Immolate and Bane of Agony once per target, your Voidwalker on it, then your wand (Shadow Bolt if you have no wand). Soul Link is refreshed out of combat. Life Tap by hand. For faster kills use the normal Demonology macro.",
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
        { LCH, TGTW, "/cast [mod:shift]689;[mod:ctrl]6789", PATK, WDC, WWND },
        { LCH, TGTW, "/cast [mod:shift]689;[mod:ctrl]6789", PETB, PATK, WWND },
        { LCH, TGTW, "/cast [mod:shift]689;[mod:ctrl]6789", PATK, WDI, WWND },
        { LCH, TGTW, "/cast [mod:shift]689;[mod:ctrl]6789", PATK, WDA, WWND },
        { LCH, TGTW, "/cast [mod:shift]689;[mod:ctrl]6789", "/castsequence [nomod] reset=combat 19028, null", WWND },
    } },
})
end
local FARC = Flat("RoninFDPS_Mage_Arcane", 62,
    "Arcane Mage for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Evocation, Ctrl = Counterspell (1-10: Polymorph), Alt = Frost Nova. Fireball until you learn Frostbolt (level 4), Arcane Missiles from 8, Arcane Blast from 20. Use your wand and Arcane Intellect by hand.",
    {
    { "Level 1-10", {
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 5143", "/cast [nomod] 116", "/cast [nomod] 133" },
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 2136", "/cast [nomod] 116", "/cast [nomod] 133" },
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 116", "/cast [nomod] 133" },
    } },
    { "Level 10-40", {
        { "/stopmacro [channeling,nomod]", TGT, MGM, "/cast [nomod] 400574", "/cast [nomod] 5143", "/cast [nomod] 116" },
        { "/stopmacro [channeling,nomod]", TGT, MGM, "/cast [nomod] 5143", "/cast [nomod] 400574", "/cast [nomod] 116" },
        { "/stopmacro [channeling,nomod]", TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 400574", "/cast [nomod] 116" },
    } },
    { "Level 40-60", {
        { TGT, MGM, "/cast [nomod] 400574", "/cast [nomod] 5143" },
        { TGT, MGM, "/castsequence [nomod] reset=30 2136, 2136, 2136, 11366", "/cast [nomod] 400574" },
        { TGT, MGM, "/cast [nomod] 1326079", "/cast [nomod] 400574" },
        { TGT, MGM, "/cast [combat,nomod] 12042", "/cast [nomod] 400574" },
    } },
})
local FFIR = Flat("RoninFDPS_Mage_Fire", 63,
    "Fire Mage for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Evocation, Ctrl = Counterspell (1-10: Polymorph), Alt = Frost Nova. Frostfire Bolt replaces Fireball at 40 (the macro uses both, the first one you know). Use your wand by hand.",
    {
    { "Level 1-10", {
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 133" },
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 2136", "/cast [nomod] 133" },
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
    "Frost Mage for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Evocation, Ctrl = Counterspell (1-10: Polymorph), Alt = Frost Nova. Fireball until you learn Frostbolt (level 4), then Frostbolt, Fire Blast, Ice Barrier from 40. Ice Lance is not in the loop: press it yourself on a frozen target (after Frost Nova). Use your wand, Frost Armor and Arcane Intellect by hand.",
    {
    { "Level 1-10", {
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 116", "/cast [nomod] 133" },
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 2136", "/cast [nomod] 116", "/cast [nomod] 133" },
    } },
    { "Level 10-40", {
        { TGT, MGM, "/cast [nomod] 116" },
        { TGT, MGM, "/cast [nomod] 2136", "/cast [nomod] 116" },
    } },
    { "Level 40-60", { ring = true,   -- 26 Dec 2026: no Fire Blast from 40 (not in the guide, 1 to 4 % less damage with it, 20 yards)
        { TGT, MGM, "/cast [nomod] 116" },
        { TGT, MGM, "/cast [nomod] 116" },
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
        { TGT, HUM, RAP },   -- V5.2: a mob in melee (shots fail "too close"): Raptor Strike, a GSE Repeat step (layouts.json)
    } },
    { "Level 40-60", {
        { HUM, PETH, PATK, HAWK, ARC },
        { HUM, HAUTO, HSS, HAWK, AIM },
        { TGT, HUM, HAUTO, AIM, ARC },
        { HUM, HMK, HAWK, ARC },
        { HUM, "/cast [nomod,combat] 19574", "/cast [nomod,combat] 3045", AIM, ARC },
        { TGT, HUM, RAP },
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
        { TGT, HUM, RAP },   -- V5.2: a mob in melee (shots fail "too close"): Raptor Strike, a GSE Repeat step (layouts.json)
    } },
    { "Level 40-60", {
        { TGT, HUM, HAUTO, SNI, AIM, ARC },
        { HUM, HAUTO, HSS, AIM, ARC },
        { TGT, HUM, PATK, ARC },
        { HUM, HMK, AIM, ARC },
        { HUM, "/cast [nomod,combat] 3045", SNI, AIM, ARC },
        { TGT, HUM, RAP },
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
    "Priest DAMAGE for WoW: Forever (leveling, solo). All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = heal on yourself (Lesser Heal, Flash Heal from 40), Ctrl = Psychic Scream, Alt = Power Word: Shield on yourself. Shadow Word: Pain comes back by itself, Mind Blast on cooldown, wand to fill (Smite if you have no wand), Holy Fire and Penance when you have them, Mind Flay as soon as you have its talent (20), Shadow Word: Death from 40 (the wand when you run out of mana). The macro waits while Mind Flay channels.",
    {
    { "Level 1-10", {
        { TGT, PRA, "/castsequence [nomod] reset=target/18 589, null", "/cast [nomod] 585" },
        { TGT, PRA, "/cast [nomod] 585" },
    } },
    { "Level 10-40", {
        -- 4.8.1 (player report, level 20): Holy Fire stood behind Mind Blast in one step (a press only plays the first
        -- GCD spell it knows, so Holy Fire never came) and Mind Flay (talent, 20) was not in 10-40 at all.
        { CHAN, PRA, "/castsequence [nomod] reset=target 589, 15407, 15407", "/cast 15407" },
        { CHAN, PRA, "/cast [nomod] 8092", WAND },
        { CHAN, PRA, "/cast [nomod] 14914", WAND },
        { CHAN, TGTS, PRA, "/cast [nomod] 402174", WAND },
        { CHAN, PRA, "/cast [nomod] 15407", WAND },
    } },
    { "Level 40-60", {
        -- V5.0 (19 Dec 2026, corrected spell data): Mind Flay channels 3 s, so Mind Blast in one step only came about once
        -- a minute (ready but not pressed ~50 s/min). Mind Blast (8 s, core) now also leads the Vampiric Embrace step and the last step (German names: 255 letters).
        { CHAN, PRB, "/castsequence [nomod] reset=target 589, 15407, 15407", "/cast [nomod] 15407" },
        { CHAN, TGTS, PRB, "/cast [nomod] 8092", "/cast [nomod] 15407" },
        { CHAN, PRB, "/castsequence [nomod] reset=target/24 2944, null", "/cast [nomod] 15407" },
        { CHAN, PRB, "/castsequence [nomod] reset=target/60 15286, null", "/cast [nomod] 15407" },
        { CHAN, PRB, "/cast [nomod] 8092", "/cast [nomod] 15407", WANDO },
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
    "Balance Druid for WoW: Forever. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Keys: Shift = Healing Touch (Regrowth from 10) on yourself, Ctrl = Entangling Roots, Alt = Faerie Fire (from 40: Hurricane at your cursor). Faerie Fire goes once on each target, Moonfire and Insect Swarm come back by themselves, then Wrath and two Starfire. From 40 the macro keeps Moonkin Form up (if you have the talent).",
    {
    { "Level 1-10", {
        { TGT, BMA, "/castsequence [nomod] reset=target/12 8921, null", "/cast [nomod] 5176" },
        { TGT, BMA, "/cast [nomod] 5176" },
    } },
    { "Level 10-40", {
        { TGT, BMB, "/castsequence [nomod] reset=target 8921, 5176", "/cast [nomod] 5176" },
        { TGT, BMB, "/castsequence [nomod] reset=target/40 770, null", "/cast [nomod] 5176" },
        { TGT, BMB, "/castsequence [nomod] reset=target 5570, 5176", "/cast [nomod] 5176" },
        { TGT, BMB, "/castsequence [nomod] reset=8 5176, 2912, 2912", "/cast [nomod] 5176" },
    } },
    { "Level 40-60", {
        { UNMK, BMC, "/castsequence [nomod] reset=target 5570, 5176", WRF },
        { UNMK, BMC, "/castsequence [nomod] reset=target 8921, 5176", WRF },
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
    "Retribution Paladin AoE for WoW: Forever. Consecration on cooldown, Judgement, Holy Strike, the seal on the first press of every fight and again after every third Holy Strike (Seal of Righteousness up to 40, Seal of Command from 40), Exorcism on Undead and Demons, Hammer of Wrath below 20 %. Your melee swing starts by itself. Keys: Shift = Holy Light / Flash of Light, Ctrl = Hammer of Justice, Alt = Consecration. Consecration is expensive: on long fights watch your mana." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, SRA, "/cast [mod:shift,@player]635;[mod:ctrl]853", "/cast 20271", PSQA },
        { TGT, SRA, PMA, "/cast 20271", CONSA },
    } },
    { "Level 10-40", {
        { TGT, PMA, "/cast 20271", PSQA },
        { TGT, SRA, PMA, "/cast 20271", CONSA },
        { TGT, SRA, PMA, "/cast 20271", SRC },
    } },
    { "Level 40-60", {
        { TGT, SRA, PM, "/cast 20271", PSQB },
        { TGT, SRA, PM, "/cast 20271", CONSA },
        { TGT, SRA, PM, "/cast 20271", SRC },
        { TGT, SRA, PM, "/cast 20271", "/cast [nomod]24275" },
    } },
})

-- 4.8.8 (player log 17 Dec 2026, Fury AoE Cleave "Not enough rage" x2703 / 5490 presses): Heroic Strike and Cleave
-- queue on EVERY press behind the lead (off the GCD), so in every step they ate the rage that Bloodthirst, Whirlwind and
-- Mortal Strike need. They stay only in the shout / Rend steps (rage dump when there is spare rage, Class Book).
local FWAR_AOE = Flat("RoninFDPS_Warrior_AoE", 71,
    "Arms Warrior AoE for WoW: Forever, Battle Stance. Sweeping Strikes, Thunder Clap, Cleave as the rage dump, Mortal Strike, Overpower, Execute, Rend on your target. Cleave comes at 20 (before that the macro uses Thunder Clap and Heroic Strike only at 1-10). Bloodrage (from 10, off the global cooldown) for more rage. Keys: Shift = Victory Rush, Ctrl = Hamstring, Alt = Intimidating Shout." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, WM, TCL, "/cast [nomod] 78" },
        { TGT, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, WM, "/cast [nomod] 78" },
    } },
    { "Level 10-40", {
        { TGT, BATTLE, WM, "/cast [nomod] 12292", TCL, "/cast [combat,nomod] 2687" },
        { TGT, BATTLE, WM, "/cast [nomod] 12294", "/cast [nomod] 7384" },
        { TGT, BATTLE, WM, TCL, "/cast [nomod] 5308" },
        { TGT, BATTLE, WM, "/castsequence [nomod] reset=target 772, null", CLV },
        { BATTLE, WM, CLV },
        { BATTLE, WM, BSR, "/cast [nomod] 78" },
    } },
    { "Level 40-60", {
        -- 28 Dec 2026 (log L-STVHEL4T): Cleave took the rage, Overpower and Execute stood behind another spell and never came. Overpower, Execute and Battle Shout are
        -- GSE Repeat steps, the order stands in layouts.json (rust/arms_search.py --aoe).
        { TGT, BATTLE, WM, "/cast [combat,nomod] 2687", "/cast [nomod] 12294", TCL },
        { TGT, BATTLE, WM, "/cast [nomod] 1310222", "/cast [nomod] 12294", TCL },
        { TGT, BATTLE, WM, "/cast [nomod] 12292", TCL },
        { TGT, BATTLE, WM, "/castsequence [nomod] reset=target 772, null", TCL },
        { BATTLE, WM, "/cast [nomod] 7384", "/cast [nomod] 12294" },
        { TGT, BATTLE, WM, "/cast [nomod] 5308", "/cast [nomod] 7384" },
        { BATTLE, WM, BSR, CLV },
    } },
})

local FFUR_AOE = Flat("RoninFDPS_Warrior_Fury_AoE", 72,
    "Fury Warrior AoE for WoW: Forever. Death Wish once per fight when you have the talent. 10-40 in Battle Stance: Thunder Clap, Overpower, Execute, Cleave. 40-60 in Berserker Stance: Whirlwind on cooldown, Bloodthirst between Whirlwinds, Execute, Cleave as the rage dump. Bloodrage (from 10, off the global cooldown) for more rage. Keys: Shift = Victory Rush, Ctrl = Hamstring (40-60 in Berserker Stance: Pummel), Alt = Intimidating Shout." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, WM, TCL, "/cast [nomod] 78" },
        { TGT, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
        { TGT, WM, "/cast [nomod] 78" },
    } },
    { "Level 10-40", {
        { TGT, BATTLE, WM, TCL, "/cast [nomod] 7384", "/cast [combat,nomod] 2687" },
        { TGT, BATTLE, WM, "/cast [nomod] 5308", TCL },
        { TGT, BATTLE, WM, WANDW.dw, CLV },
        { BATTLE, WM, BSR, "/cast [nomod] 78" },
    } },
    { "Level 40-60", {
        -- 28 Dec 2026: real fights of a level 60 Fury Warrior (log L-66N3C9KN, 97 fights): rage was always short, Heroic Strike took it from Bloodthirst, and
        -- the one target macro had no Bloodrage. Now Bloodrage at once, Execute and Battle Shout are GSE Repeat steps, the order stands in layouts.json.
        { TGT, BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", "/cast [combat,nomod] 2687", "/cast [nomod] 1680", "/cast [nomod] 23881" },
        { TGT, BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", "/cast [nomod] 23881", "/cast [nomod] 1680" },
        { BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", WANDW.dw, "/cast [nomod] 23881" },
        { TGT, BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", CLV, "/cast [nomod] 23881" },
        { TGT, BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", "/cast [nomod] 5308", "/cast [nomod] 23881" },
        { BERS, "/startattack\n/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]5246", BSR, "/cast [nomod] 78" },
    } },
})

local MAGMA = "/castsequence [nomod] reset=20 8190, null"
local FSHK  = "/castsequence [nomod] reset=target 8050, 408341"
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
        { TGT, "/startattack", SMA, "/cast [nomod] 403" },
        { TGT, "/startattack", SMA, "/cast [nomod] 8042", "/cast [nomod] 403" },
    } },
    { "Level 10-40", {
        { TGT, "/startattack", SMX, SST, FNV, ESH },
        { TGT, SMX, MAGMA, FNV, SST },
        { "/startattack", SMX, FSHK, FNV, SST },
    } },
    { "Level 40-60", {
        { TGT, "/startattack", SMW, SST, FNV, ESH },
        { TGT, SMW, MAGMA, FNV, SST },
        { "/startattack", SMW, FSHK, FNV, SST },
        { TGT, "/startattack", SMW, "/cast [combat,nomod] 425336", SST, FNV },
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
        { TGT, SMX, "/castsequence [nomod] reset=target/12 8050, null", FNV, LBT },
        { TGT, SMX, CHL, FNV, LBT },
        { TGT, SMX, LBT },   -- 26 Dec 2026: the filler led no step and never came
    } },
    { "Level 40-60", {
        { TGT, SMX, MAGMA, CHL, LBT },
        { TGT, SMX, "/castsequence [nomod] reset=target/12 8050, null", FNV, LBT },
        { TGT, SMX, "/cast [combat,nomod] 16166", CHL, LBT },
        { TGT, SMX, CHL, FNV, LBT },
        { TGT, SMX, LBT },   -- 26 Dec 2026: the filler led no step and never came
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
        { HUM, HMK, ARC },
        { TGT, HUM, "/cast [nomod] 1495", RAP, MSH },
    } },
    { "Level 40-60", {
        { CHN, TGT, HUM, HAUTO, MSH, VOLLEY },
        { CHN, HUM, HTRAP, VOLLEY },
        { CHN, HUM, PETH, PATK, HAWK, VOLLEY },
        { CHN, HUM, HMK, ARC, VOLLEY },
        { CHN, HUM, "/cast [nomod] 1495", RAP, VOLLEY },
        { CHN, HUM, "/cast [nomod,combat] 19574", "/cast [nomod,combat] 3045", VOLLEY },
    } },
})
local FHUN_MM_AOE = Flat("RoninFDPS_Hunter_MM_AoE", 254,
    "Marksmanship Hunter AoE for WoW: Forever. Multi-Shot on cooldown, Serpent Sting, Explosive Trap, Hunter's Mark, Rapid Fire; from 40 Volley at your mouse cursor (point the mouse at the pack). The macro never breaks Volley while it channels. 40-60 does not call a pet (Lone Wolf). Sniper Shot is in the single target macro." .. HKEYS .. AOE_NOTE,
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
        { CHN, HUM, HTRAP, VOLLEY },
        { CHN, HUM, PATK, HSS, VOLLEY },
        { CHN, HUM, HMK, ARC, VOLLEY },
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
    return Flat(name, spec, head .. " Keys: Shift = Drain Life, Ctrl = Fear (from 40: Death Coil, learned at 42), Alt = Rain of Fire (at your cursor)." .. WLK_AOE_NOTE, {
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
        { CHN, TGT, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", HELL, "/cast [nomod] 686" },
        { CHN, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", dot1, HELL, "/cast [nomod] 686" },
        { CHN, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", dot2, HELL, "/cast [nomod] 686" },
        { CHN, "/cast [mod:shift]689;[mod:ctrl]6789;[mod:alt,@cursor]5740", PETB, PATK, HELL, "/cast [nomod] 686" },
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
-- 26 Dec 2026, guide: Flamestrike > Blizzard > Cone of Cold > Arcane Explosion. The two take turns; Flamestrike burns 8 s, Blizzard lasts 8 s.
WANDW.fb = "/castsequence [nomod,@cursor] 2120, 10"
WANDW.fo = "/castsequence [nomod,@cursor] reset=combat 2120, null"   -- Arcane: only before the pull (guide)
local FFRO_AOE = Flat("RoninFDPS_Mage_Frost_AoE", 64,
    "Frost Mage AoE for WoW: Forever. Cone of Cold on cooldown, Flamestrike and Blizzard take turns at your mouse cursor (point the mouse at the pack); Arcane Explosion before you learn Blizzard. The macro never breaks Blizzard while it channels. Keys: Shift = Evocation, Ctrl = Counterspell (1-10: Polymorph), Alt = Frost Nova." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 116", "/cast [nomod] 133" },
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 2136", "/cast [nomod] 116", "/cast [nomod] 133" },
    } },
    { "Level 10-40", {
        { CHN, TGT, MGM, "/cast [nomod] 120", BLIZ, "/cast [nomod] 116" },
        { CHN, TGT, MGM, WANDW.fb, AEX, "/cast [nomod] 116" },
    } },
    { "Level 40-60", {
        { CHN, TGT, MGM, "/cast [nomod] 120", BLIZ, "/cast [nomod] 116" },
        { CHN, TGT, MGM, WANDW.fb, "/cast [nomod] 116" },
        { CHN, TGT, MGM, "/cast [combat,nomod] 11426", BLIZ, "/cast [nomod] 116" },
    } },
})
-- V5.4 (Ron1n, 21 Dec 2026): Mage WAND macro for leveling (like the Warlock Wand macros): two bolts on every new target,
-- then the wand (the bolt again when you have no wand). "!Shoot" never stops a wand that is already firing. Any Mage tree.
WANDW.mage = Flat("RoninFDPS_Mage_Wand", 64,   -- in WANDW: no new local (200-local limit)
    "Mage WAND for WoW: Forever (leveling, saves mana, any talent tree). All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Two Fireballs (1-10) or two Frostbolts (from 10) on every new target, then your wand (the bolt again if you have no wand). Keys: Shift = Evocation, Ctrl = Counterspell (1-10: Polymorph), Alt = Frost Nova. For faster kills use the normal Mage macro.",
    {
    { "Level 1-10", {
        { "/targetenemy [noharm][dead]", "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/castsequence [nomod] reset=target 133, 133, null", "/cast [nomod,equipped:Wands]!5019;[nomod]133" },
        { "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/castsequence [nomod] reset=target 133, 133, null", "/cast [nomod,equipped:Wands]!5019;[nomod]133" },
    } },
    { "Level 10-40", {
        { "/targetenemy [noharm][dead]", MGM, "/castsequence [nomod] reset=target 116, 116, null", "/cast [nomod,equipped:Wands]!5019;[nomod]116" },
        { MGM, "/castsequence [nomod] reset=target 116, 116, null", "/cast [nomod,equipped:Wands]!5019;[nomod]116" },
    } },
    { "Level 40-60", {
        { "/targetenemy [noharm][dead]", MGM, "/castsequence [nomod] reset=target 116, 116, null", "/cast [nomod,equipped:Wands]!5019;[nomod]116" },
        { MGM, "/castsequence [nomod] reset=target 116, 116, null", "/cast [nomod,equipped:Wands]!5019;[nomod]116" },
    } },
})
local FFIR_AOE = Flat("RoninFDPS_Mage_Fire_AoE", 63,
    "Fire Mage AoE for WoW: Forever. Flamestrike at your mouse cursor (point the mouse at the pack), Blast Wave on cooldown, Cone of Cold, Arcane Explosion; Fireball before you learn them. Keys: Shift = Evocation, Ctrl = Counterspell (1-10: Polymorph), Alt = Frost Nova." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 133" },
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 2136", "/cast [nomod] 133" },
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
    "Arcane Mage AoE for WoW: Forever. One Flamestrike at your mouse cursor before the pull, then Arcane Explosion on the pack around you (stand in it, Frost Nova on Alt to hold them), Cone of Cold on cooldown, Arcane Power from 40; Frostbolt before you learn Arcane Explosion. Keys: Shift = Evocation, Ctrl = Counterspell (1-10: Polymorph), Alt = Frost Nova." .. AOE_NOTE,
    {
    { "Level 1-10", {
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 5143", "/cast [nomod] 116", "/cast [nomod] 133" },
        { TGT, "/cast [mod:shift]12051;[mod:ctrl]118;[mod:alt]122", "/cast [nomod] 116", "/cast [nomod] 133" },
    } },
    { "Level 10-40", {
        { TGT, MGM, WANDW.fo, AEX, "/cast [nomod] 116" },
        { TGT, MGM, AEX, "/cast [nomod] 116" },
        { TGT, MGM, "/cast [nomod] 120", AEX, "/cast [nomod] 116" },
    } },
    { "Level 40-60", {
        { TGT, MGM, WANDW.fo, AEX, "/cast [nomod] 400574" },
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
        { TGT, BMB, "/castsequence [nomod] reset=target 8921, 5176", "/cast [nomod] 5176" },
        { TGT, BMB, "/castsequence [nomod] reset=target 5570, 5176", "/cast [nomod] 5176" },
        { TGT, BMB, "/cast [nomod] 5176" },
    } },
    { "Level 40-60", {
        { CHN, TGT, UNMK, BMB, HURR, WRF },
        { CHN, UNMK, BMB, "/castsequence [nomod] reset=target 8921, 5176, 5176", WRF },
        { CHN, UNMK, BMB, "/castsequence [nomod] reset=target 5570, 5176", WRF },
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
-- V5.3.1 (Ron1n, 21 Dec 2026): Combat Shift = Cheap Shot from Stealth (level 26, works from the front, not only from
-- behind like Garrote). 10-40: Cheap Shot in step 1, Garrote in the Blade Flurry step (before 26 Shift = Garrote; 250 letters).
local RCH1 = "/castsequence [nomod] reset=target 1752, 1752, 1752, 2098"
-- 1 Jan 2027 (a player: "the PvP one kills mobs faster"): every new enemy starts the chain again, and the first combo points went into Slice and Dice, on a mob that dies in ten seconds.
-- Now Eviscerate comes first, Slice and Dice after it. Until rank 2 (level 42, 20 -> 30 %) Eviscerate alone is better in every fight, the guides say the same.
local RCH2 = "/castsequence [nomod] reset=target 1752, 1752, 1752, 2098"
local RCH3 = "/castsequence [nomod] reset=target 1752, 1752, 1752, 2098, 1752, 5171"
local RCHM = "/castsequence [nomod] reset=target 399956, 399956, 2098, 399956, 5171, 399956, 399956, 1943"
local RCHH = "/castsequence [nomod] reset=target 16511, 16511, 2098, 16511, 5171, 16511, 16511, 1943, 16511, 1316709"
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
local RNOTE = " No AoE: rogues hit one target (Combat: Blade Flurry hits a second one). Keys: Shift = opener from Stealth, Ctrl = Kick (Gouge at 1-10), Alt = Evasion; hold the key, it fires within a few presses. Stealth, Vanish, Sprint, Sap, Blind, Kidney Shot and the poisons stay in your hands. Below 10: Sinister Strike x3, Eviscerate; from 10 the same, with your new strikes; from 40 Slice and Dice joins in after the first finisher. The combo chain starts again on every new target, so the first combo points hit at once."
local FROG_C = Flat("RoninFDPS_Rogue_Combat", 260,
    "Combat Rogue for WoW: Forever (swords, maces or fist weapons). All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Sinister Strike builds, Eviscerate comes first on every new enemy, Slice and Dice right after it (from 40), Shank on cooldown, Riposte after a parry, Blade Flurry and Adrenaline Rush when ready (from their talents). Shift = Cheap Shot from Stealth (from 26, works from the front; Garrote from behind before 26)." .. RNOTE,
    {
    RLV1,
    { "Level 10-40", {
        { "/cast [mod:shift]1833;[mod:ctrl]1766;[mod:alt]5277", RCH2, RSS },
        { TGT, RSH, RCH2, RSS },
        { TGT, RRIP, RCH2, RSS },
        { "/cast [mod:shift]703", RBF, RCH2, RSS },
    } },
    { "Level 40-60", {
        { "/cast [mod:shift]1833;[mod:ctrl]1766;[mod:alt]5277", RCH3, RSS },
        { TGT, RSH, RCH3, RSS },
        { TGT, RRIP, RCH3, RSS },
        { RBF, RCH3, RSS },
        { RAR, RCH3, RSS },
    } },
})
local FROG_A = Flat("RoninFDPS_Rogue_Assassin", 259,
    "Assassination Rogue for WoW: Forever. Levels 1-10, 10-40 (Sinister Strike), 40-60 (Mutilate: needs the talent and a dagger in both hands; without them use the Combat macro). 40-60: Mutilate x2, Eviscerate, Mutilate, Slice and Dice, Mutilate x2, Rupture, Shank on cooldown. Cold Blood and Expose Armor by hand. Shift = Garrote from Stealth (behind the target)." .. RNOTE,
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
    "Subtlety Rogue for WoW: Forever (daggers are best). Levels 1-10, 10-40 (Sinister Strike, Ghostly Strike), 40-60 (Hemorrhage x2, Eviscerate, Hemorrhage, Slice and Dice, Hemorrhage x2, Rupture, Hemorrhage, Death Mark; needs the talents; Shank with Boot Knife and Ghostly Strike add combo points). Shank and Ghostly Strike on cooldown; in the 7 seconds after Ghostly Strike the macro puts Garrote on (Dirty Deeds lets it hit from the front). Premeditation, Preparation and Vanish by hand. Shift = Garrote from Stealth (40-60: Ambush, needs a dagger, behind the target)." .. RNOTE,
    {
    RLV1,
    RLV2(RGS),
    -- 26 Dec 2026: Garrote right after Ghostly Strike (Class Book), a ring of 29 steps in this order: H chain, S Shank, G Ghostly Strike, g Garrote (rust/rogue_ring.py)
    { "Level 40-60", (function()
        local st = { H = { RTMA, RCHH, RHE }, S = { TGT, RSH, RCHH, RHE }, G = { TGT, RGS, RCHH, RHE }, g = { TGT, "/cast [nomod] 703", RHE } }
        local o = { ring = true }; for c in ("HHHHHGGSggSSSGgHgSSGSgHHgGHHg"):gmatch(".") do o[#o + 1] = st[c] end; return o
    end)() },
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
    RoninFDPS_Paladin_Shock = FPAL_SHOCK,
    RoninFDPS_Paladin_Shock_AoE = Flat("RoninFDPS_Paladin_Shock_AoE", 70,
    "Shockadin AoE for WoW: Forever (packs), built to save mana: Consecration about every 10 seconds, Holy Shock and Judgement on cooldown, Holy Strike, Seal of Righteousness on the first press of every fight and again after every third Holy Strike (about every 25-30 seconds), Exorcism on Undead and Demons, Hammer of Wrath below 20 %, Divine Favor with its talent. Your melee swing starts by itself. All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself. Holy Shock and Divine Favor need their talents; until then Holy Strike plays. Keys: Shift = Holy Light / Flash of Light, Ctrl = Hammer of Justice, Alt = Consecration.",
    {
    { "Level 1-10", {
        { TGT, SRA, "/cast [mod:shift,@player]635;[mod:ctrl]853", "/cast 20271", PSQA },
        { TGT, SRA, PMA, "/cast 20271", CONSA_SH },
    } },
    { "Level 10-40", {
        { TGT, PMA, "/cast 20271", PSQA },
        { TGT, SRA, PMA, "/cast 20271", SHD, SHK },
        { TGT, SRA, PMA, "/cast 20271", CONSA_SH },
        { TGT, SRA, PMA, "/cast 20271", SRC },
    } },
    { "Level 40-60", {
        { TGT, SRA, PM, "/cast 20271", "/castsequence reset=combat 20154, 679, 679, 679" },
        { TGT, SRA, PM, "/cast 20271", SHD, SHK },
        { TGT, SRA, PM, "/cast 20271", CONSA_SH },
        { TGT, SRA, PM, "/cast 20271", SRC },
        { TGT, SRA, PM, "/cast 20271", "/cast [nomod]24275" },
    } },
}),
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
    RoninFDPS_Mage_Wand   = WANDW.mage,
    RoninFDPS_Rogue_Combat = FROG_C,
    RoninFDPS_Rogue_Assassin = FROG_A,
    RoninFDPS_Rogue_Subtlety = FROG_S,
}
