-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- Ronin Forever V5.6.1 - Tank macros for WoW: Forever (GSE)
--
-- Same style for all three classes: PRIORITY mode like Ronin Retail (the list order below is the
-- priority order), spell IDs (rank 1 ID; the client casts the highest rank you know). The source below uses names, the build replaces them with IDs, short
-- macros, one /castsequence for the refresh spells (seal, shouts, roars).
-- Versions: Leveling 1-10, 10-40, 40-60 (all classes).
-- Modifiers (every step): Shift = heal, Ctrl = interrupt, Alt = class extra (Paladin Consecration, Warrior Concussion Blow, Druid Bash).
-- Rules: tank only, no trinkets, no big defensives (you press those),
-- every step <= 255 characters AFTER GSE compiling (kept <= 250).
-- Forever has NO [buff]/[debuff] macro conditions, only [nostance]/[noform]/
-- [combat]/[mod]/... so refreshes are timed castsequences.
-- After a GSE update the macros must be put on the action bar again.
local _, Ronin = ...

local TGT = "/targetenemy [noexists][dead]"

-- steps: list of macros (list of lines). Sequential, like the originals.
local function Flat(name, specID, default, versions, notes)
    local v = {}
    for i, x in ipairs(versions) do
        local acts = {}
        for j, m in ipairs(x[2]) do
            acts[j] = { Type = "Action", type = "macro", macro = table.concat(m, "\n"), Interval = "3" }
        end
        -- ONE Loop with StepFunction "Priority" (like Retail): the first steps come up
        -- most often. A step that appears twice in the list is kept only once.
        local seen, loop = {}, { Type = "Loop", StepFunction = "Priority", Repeat = "1" }
        for _, a in ipairs(acts) do
            if not seen[a.macro] then seen[a.macro] = true; loop[#loop + 1] = a end
        end
        v[i] = { Label = x[1], Actions = { loop }, InbuiltVariables = { Combat = true } }
    end
    return {
        -- Only Default (4.4.1): a context value (Dungeon, Raid ...) wins over Default in GSE, so it would keep level 1-10
        -- in every dungeon. The installer sets Default to the level range of the player at import.
        MetaData = {
            Name = name, Author = "Ronin", SpecID = specID, Default = default, Notes = notes, Help = notes,
        },
        Versions = v,
    }
end

-- ---------------------------------------------------------------------------
-- PROTECTION PALADIN
-- Short macros, few blocks: a step can hold 2-3 spells in a row, the first one that is
-- ready is cast (Holy Shield, Exorcism, Holy Shock ... as you learn them).
-- Shift = Holy Light / Flash of Light, Ctrl = Hammer of Justice, Alt = Consecration.
-- Righteous Fury: you press it yourself.
-- ---------------------------------------------------------------------------
local PM1 = "/cast [mod:shift,@player]635;[mod:ctrl]853;[mod:alt]26573"
local PM0 = "/cast [mod:shift,@player]635;[mod:ctrl]853"   -- V5.3: levels 1-10 (no Consecration before 20)
local PM  = "/cast [mod:shift,@player]19750;[mod:ctrl]853;[mod:alt]26573"
-- In Forever Judgement no longer uses up the seal. 4.7.8 (13 Dec 2026): seal before the pull ([nocombat]) and a refresh
-- step that GSE repeats (layouts.json "reps"): a castsequence reset=28 never reset while you press. 4.9.0 (18 Dec 2026):
-- GSE resets a sequence to step 1 when combat ends, so pull line + refresh = the seal twice per mob: the pull lines are
-- gone, the refresh step (GSE Repeat at the start of the round) is the first press of every fight.
-- V5.2 (20 Dec 2026, Ron1n + a player: "Seal of Fury over and over", "the seal hangs in long fights"): the seal is timed by
-- Holy Strike: one castsequence "seal, Holy Strike x3", reset=combat.
-- First press of every fight = the seal, then it comes back after the third (fourth) Holy Strike, before the 30 s run
-- out, at any press speed; never twice on a short pull. /startattack: seals and Judgement do not start the swing.
local PSEQ1 = "/castsequence reset=combat 20154, 679, 679, 679"
local PSEQ  = "/castsequence reset=combat 1311649, 679, 679, 679"
local SR1   = PSEQ   -- 40-60: the same chain (four Holy Strikes do not fit 255 letters in German)
local SRF   = "/cast [nomod]20925"
local function P(m, ...) return { TGT, "/startattack", m, ... } end

local NOTE_PAL = "Protection Paladin tank for WoW: Forever, single target. Seal of Fury (Seal of Righteousness below 10) on the first press of every fight and again after every third Holy Strike, so it never runs out in long pulls and is not recast for nothing; Judgement in every press, Holy Strike, Holy Shield when you have it. Your melee swing starts by itself. Keys: Shift = Holy Light (Flash of Light from 40), Ctrl = Hammer of Justice, Alt = Consecration. Righteous Fury is yours to press. Packs: RoninForever_Paladin_AoE (same row). One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself."
local PALADIN = Flat("RoninForever_Paladin", 66, 1, {
    { "Level 1-10", {
        { TGT, "/startattack", PM0, "/cast 20271", PSEQ1 },   -- V5.3: /startattack (Holy Strike only comes at 6); 1-10 has no Consecration (trainer 20): no Alt line
    } },
    { "Level 10-40", {
        P(PM1, "/cast 20271", PSEQ),
        P(PM1, "/cast 20271", SRF),
    } },
    { "Level 40-60", {
        P(PM, "/cast 20271", SR1),
        P(PM, "/cast 20271", SRF),
    } },
}, NOTE_PAL)

-- ---------------------------------------------------------------------------
-- PROTECTION WARRIOR (Defensive Stance from level 10; no Devastate in Forever)
-- Shift = Victory Rush, Ctrl = Shield Bash (1-10: Hamstring), Alt = Concussion Blow.
-- Shield Slam first, Revenge as the fallback in the same step (whichever is ready).
-- Heroic Strike is NOT used from 10 on (rage goes to threat spells).
-- ---------------------------------------------------------------------------
local WM  = "/cast [mod:shift]402927;[mod:ctrl]72;[mod:alt]12809"
-- V5.3 (Ron1n, 20 Dec 2026: a low-level character "never attacked"): a warrior starts with no rage, Heroic Strike
-- fails, nothing starts the swing. /startattack in the 1-10 Protection steps (from 10 the tank gets rage from hits).
local WMS = "/startattack\n/cast [mod:shift]402927;[mod:ctrl]1715;[mod:alt]12809"  -- 5.4: Shield Bash is 12, so 1-10 has Hamstring (8, Battle Stance)
local STANCE  = "/cast [nostance:2] 71"
local DEMO = "/castsequence [nomod] reset=combat/28 1160, null"
local BSH  = "/castsequence [nomod] reset=combat/110 6673, null"
-- 4.8 (Ron1n, 13-15 Dec 2026): a castsequence "reset=combat/N" only resets after N s WITHOUT a press, so in a long boss
-- fight the shouts never came back (same trap as the 4.7.7 seals). The castsequences stay for the pull (and every new
-- combat); a refresh step (the LAST step) that GSE plays only about every 30 presses (layouts.json "loops") brings
-- Demoralizing Shout back (2 of 3 refreshes) and Battle Shout (1 of 3) in long fights. A macro cannot read buffs or
-- debuffs: Ronin times them.
local WREF = "/castsequence [nomod] 1160, 1160, 6673"
-- 27 Dec 2026 (combat log L-WTNEMC2W, reports R-A5UDE2U4, R-C4EVHJE8): Bloodrage came 6 s after the pull. Now it stands in the step of the first
-- presses, only in combat: rage at once. The spell behind the one that ends the press made room (255 letters in German).
local BRF = "/cast [combat,nomod] 2687"
local function W(...) return { TGT, STANCE, WM, ... } end

local NOTE_WAR = "Protection Warrior tank for WoW: Forever, single target. Defensive Stance from 10: Shield Slam, Revenge, Shield Block, Thunder Clap, Sunder Armor, Rend, Demoralizing Shout and Battle Shout. Keys: Shift = Victory Rush, Ctrl = Shield Bash (1-10: Hamstring), Alt = Concussion Blow. Packs: RoninForever_Warrior_AoE (same row). One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself."
local WARRIOR = Flat("RoninForever_Warrior", 73, 1, {
    -- below 10 there is no Defensive Stance: Battle Stance fighting
    { "Level 1-10", {
        { TGT, WMS, "/cast [nomod] 78" },
        { TGT, WMS, "/cast [nomod] 6343", "/cast [nomod] 78" },
        { TGT, WMS, "/castsequence [nomod] reset=combat 6673, null", "/cast [nomod] 78" },
        { TGT, WMS, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 78" },
    } },
    { "Level 10-40", {
        W(BRF, "/cast [nomod] 6572", "/cast [nomod] 7386"),
        W("/cast [combat,nomod] 2565", "/cast [nomod] 6572", "/cast [nomod] 7386"),
        -- 30 Dec 2026 (log L-9TASEADY: Thunder Clap in 5 of 39 fights): it stood behind Revenge and never came. It counts casts now
        W("/castsequence [nomod] reset=combat 6343, 7386", "/cast [nomod] 7386"),
        { STANCE, WM, DEMO, "/cast [combat,nomod] 7386" },
        W("/castsequence [nomod] reset=target 772, null", "/cast [combat,nomod] 7386"),
        { STANCE, WM, BSH, "/cast [combat,nomod] 7386" },
        { STANCE, WM, WREF, "/cast [combat,nomod] 7386" },
    } },
    { "Level 40-60", {
        W(BRF, "/cast [nomod] 23922", "/cast [nomod] 7386"),
        W("/cast [combat,nomod] 2565", "/cast [nomod] 6572", "/cast [nomod] 7386"),
        -- 30 Dec 2026 (log L-9TASEADY: Thunder Clap in 5 of 39 fights): it stood behind Revenge and never came. It counts casts now
        W("/castsequence [nomod] reset=combat 6343, 6572, 6572", "/cast [nomod] 7386"),
        { STANCE, WM, DEMO, "/cast [nomod] 23922", "/cast [nomod] 7386" },   -- 26 Dec 2026: Shield Slam (guide: main threat) before Sunder Armor: 2.9 -> 5.4 a minute
        { STANCE, WM, "/castsequence [nomod] reset=target 772, null", "/cast [nomod] 23922", "/cast [combat,nomod] 7386" },
        { STANCE, WM, BSH, "/cast [combat,nomod] 7386" },
        { STANCE, WM, WREF, "/cast [combat,nomod] 7386" },
    } },
}, NOTE_WAR)

-- ---------------------------------------------------------------------------
-- FERAL DRUID TANK (single target; hold Alt for Swipe on packs)
--   1-10   caster (Bear Form is a level 10 quest): Moonfire once per target, then Wrath.
--   10-40  Bear Form; ONE step holds Primal Bite, Lacerate, Maul - the first ready one is cast.
--   40-60  Dire Bear Form + Frenzied Regeneration (Shift).
-- Roar / Faerie Fire re-apply on a new target and every 25/30 s (no [debuff] in Forever).
-- Shift = heal, Ctrl = Bash (melee interrupt / stun), Alt = Swipe (AoE, like Consecration on the Paladin) -
-- Entangling Roots as a caster. 4.4.1: Swipe replaces Lacerate on packs (Forever guides); Feral Charge needs 8-25 yd, so
-- it is useless from melee and goes on its own key.
-- Travel form: put it on a separate key (casting your own form again takes it OFF).
-- ---------------------------------------------------------------------------
local DM1  = "/cast [mod:shift,@player]5185;[mod:alt]339"
local DM   = "/cast [mod:shift,@player]5185;[mod:ctrl]5211;[mod:alt]779"
local DM4  = "/cast [mod:shift]22842;[mod:ctrl]5211;[mod:alt]779"
local BEAR = "/cast [noform:1] 5487"
local DIRE = "/cast [noform:1] 9634"
local ROAR   = "/castsequence [nomod] reset=target/25 99, null"
local FAERIE = "/castsequence [nomod] reset=target/30 770, null"
local BREF   = "/castsequence [nomod] 99, 770"   -- 4.8: refresh step for long fights (last step, about every 30 presses)
-- 30 Dec 2026 (guide: "pre-pull Enrage", from level 12): 10 rage at once and 20 more in 10 s, so the first Maul or Swipe comes at once. Only on the way to an enemy: a fight never starts it.
local ENR  = "/cast [nocombat,harm] 5229"
local function B(...) return { TGT, BEAR, DM, ... } end
-- V5.3 (20 Dec 2026, player log: "Maul: Must be in Bear Form"): Maul is trained at 10, Bear Form comes from the class quest.
-- Until then a press did nothing; now Wrath as a caster (a Bear press never reaches it: [noform] is false in Bear Form).
local CWR = "/cast [noform,nomod] 5176"
local function B10(...) local t = { TGT, BEAR, DM, ... }; t[#t + 1] = CWR; return t end
local function D(...) return { TGT, DIRE, DM4, ... } end

local NOTE_DRU = "Bear tank for WoW: Forever, single target. The Bear steps start once you have Bear Form (druid class quest at level 10): until then the macro casts Moonfire and Wrath. Caster until Bear Form (level 10), then Primal Bite, Lacerate, Maul, Faerie Fire and Demoralizing Roar; Dire Bear Form from 40. Keys: Shift = Healing Touch (Frenzied Regeneration from 40), Ctrl = Bash, Alt = Swipe. Feral Charge goes on its own key. Packs: RoninForever_Druid_AoE (same row). One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself."
local DRUID = Flat("RoninForever_Druid", 103, 1, {
    { "Level 1-10", {
        { TGT, DM1, "/castsequence [nomod] reset=target 8921, 5176, 5176, 5176", "/cast [nomod] 5176" },
        { TGT, DM1, "/cast [nomod] 5176" },
    } },
    { "Level 10-40", {
        B10("/cast [nomod] 407995", "/cast [nomod] 1328617", "/cast [nomod] 6807"),
        B10("/cast [nomod] 1328617", "/cast [nomod] 6807"),
        B10(FAERIE, "/cast [nomod] 1328617"),
        B10("/cast [nomod] 6807"),
        B(ROAR, "/cast [nomod] 1328617"),   -- V5.3: no Wrath line here (German length)
        B(ENR, BREF, "/cast [nomod] 6807"),   -- no Wrath line here: with it the step is too long, and the game language would cost the Shift line
    } },
    { "Level 40-60", {
        D("/cast [nomod] 407995", "/cast [nomod] 1328617", "/cast [nomod] 6807"),
        D("/cast [nomod] 407995", "/cast [nomod] 1328617"),   -- 26 Dec 2026, guide: Primal Bite before the Lacerate filler (0.9 -> about 4 a minute)
        D(FAERIE, "/cast [nomod] 1328617"),
        D("/cast [nomod] 6807"),
        D(ROAR, "/cast [nomod] 1328617"),
        D(ENR, BREF, "/cast [nomod] 6807"),
    } },
}, NOTE_DRU)

-- ===========================================================================
-- AoE TANK MACROS (4.4.1): one more macro per tank for packs, same keys as the single-target macro.
-- Forever guides: Warrior Thunder Clap > Shield Slam > Revenge > Sunder Armor > Cleave (Cleave only with spare rage);
-- Paladin keeps Consecration up on packs (Hammer of the Righteous is not in WoW: Forever); Bear: Swipe replaces Lacerate, Maul with spare rage.
-- Level 1-10 plays like the single-target macro (no AoE spells yet).
-- ===========================================================================
local HS = "/cast 679"
local J  = "/cast 20271"
local CONS = "/cast [nomod]26573"
local NOTE_PAL_AOE = "Protection Paladin AoE for WoW: Forever, for packs. Consecration on cooldown, Judgement, Holy Shield, Holy Strike, the seal on the first press of every fight and again after every third Holy Strike. Consecration costs a lot of mana. Your melee swing starts by itself. Keys: Shift = Holy Light (Flash of Light from 40), Ctrl = Hammer of Justice, Alt = Consecration. One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself."
local PALADIN_AOE = Flat("RoninForever_Paladin_AoE", 66, 1, {
    { "Level 1-10", {
        { TGT, "/startattack", PM0, J, PSEQ1 },
    } },
    { "Level 10-40", {
        P(PM1, J, CONS),
        P(PM1, J, PSEQ),
        P(PM1, J, SRF),
    } },
    { "Level 40-60", {
        P(PM, J, CONS),
        P(PM, J, SR1),
        P(PM, J, SRF),
    } },
}, NOTE_PAL_AOE)

-- SHOCK PROT (a player asked, 31 Dec 2026): Protection with Holy Shock from the Holy tree (22 / 21 / 8), without Shieldsworn. Every guide plays the same row and adds Holy Shock on cooldown.
-- One step for each of the three (sim: all of them on cooldown at every press speed in the first minute); Layouts.lua plays them one after the other.
local SHK = "/cast [nomod]1311606"
local NOTE_SHP = "Shock Prot, Protection Paladin with Holy Shock for WoW: Forever. More threat on one target, a little less armor, and it drinks more mana. Keys: Shift = Holy Light (Flash of Light from 40), Ctrl = Hammer of Justice, Alt = Consecration. Righteous Fury and Divine Favor are yours to press."
local SHOCKPROT = Flat("RoninForever_Paladin_Shock", 66, 1, {
    { "Level 1-10", { { TGT, "/startattack", PM0, J, PSEQ1 } } },
    { "Level 10-40", { P(PM1, J, PSEQ), P(PM1, J, SRF), P(PM1, J, SHK) } },
    { "Level 40-60", { P(PM, J, SR1), P(PM, J, SRF), P(PM, J, SHK) } },
}, NOTE_SHP)
local SHOCKPROT_AOE = Flat("RoninForever_Paladin_Shock_AoE", 66, 1, {
    { "Level 1-10", { { TGT, "/startattack", PM0, J, PSEQ1 } } },
    { "Level 10-40", { P(PM1, J, CONS), P(PM1, J, PSEQ), P(PM1, J, SRF), P(PM1, J, SHK) } },
    { "Level 40-60", { P(PM, J, CONS), P(PM, J, SR1), P(PM, J, SRF), P(PM, J, SHK) } },
}, NOTE_SHP)

local TC = "/cast [nomod] 6343"
local SUN = "/cast [nomod] 7386"
local SSL = "/cast [nomod] 23922"
local REV = "/cast [nomod] 6572"
local NOTE_WAR_AOE = "Protection Warrior AoE for WoW: Forever, for packs. Thunder Clap, Shield Slam, Revenge, Shield Block, Sunder Armor, Cleave with spare rage, Demoralizing Shout and Battle Shout. Keys: Shift = Victory Rush, Ctrl = Shield Bash (1-10: Hamstring), Alt = Concussion Blow. One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself."
local WARRIOR_AOE = Flat("RoninForever_Warrior_AoE", 73, 1, {
    { "Level 1-10", {
        { TGT, WMS, TC, "/cast [nomod] 78" },
        { TGT, WMS, "/castsequence [nomod] reset=combat 6673, null", "/cast [nomod] 78" },
        { TGT, WMS, "/cast [nomod] 78" },
    } },
    { "Level 10-40", {
        W(BRF, TC, SUN),
        W("/cast [combat,nomod] 2565", REV, SUN),
        W(REV, TC, SUN),
        { STANCE, WM, DEMO, SUN },
        W("/cast [nomod] 845", SUN),
        { STANCE, WM, BSH, SUN },
        { STANCE, WM, WREF, SUN },
    } },
    { "Level 40-60", {
        W(BRF, TC, SUN),
        W("/cast [combat,nomod] 2565", REV, SUN),
        W(REV, TC, SUN),
        W(SSL, REV, SUN),
        { STANCE, WM, DEMO, SSL, SUN },
        W("/cast [nomod] 845", SUN),
        { STANCE, WM, BSH, SUN },
        { STANCE, WM, WREF, SUN },
    } },
}, NOTE_WAR_AOE)

local SWIPE = "/cast [nomod] 779"
-- Maul (next swing, off the global cooldown) never beside Swipe: it takes the rage first.
local MAUL = "/cast [nomod] 6807"
local NOTE_DRU_AOE = "Bear AoE for WoW: Forever, for packs (tanks, and Feral Cat druids who fight packs in Bear Form). The Bear steps start once you have Bear Form (druid class quest at level 10). Swipe from level 16 (Maul until then), Maul at the start, Primal Bite, Lacerate on your target, Demoralizing Roar, Faerie Fire. Keys: Shift = Healing Touch (Frenzied Regeneration from 40), Ctrl = Bash, Alt = Swipe. One version for every level, All levels (auto): GSE switches to the 1-10, 10-40 and 40-60 steps by itself."
local DRUID_AOE = Flat("RoninForever_Druid_AoE", 103, 1, {
    { "Level 1-10", {
        { TGT, DM1, "/castsequence [nomod] reset=target 8921, 5176, 5176, 5176", "/cast [nomod] 5176" },
        { TGT, DM1, "/cast [nomod] 5176" },
    } },
    { "Level 10-40", {
        -- 29 Dec 2026, his own Bear at level 23: Maul (15 rage, off the global cooldown) beside Swipe (20) ate the rage, Swipe came once in two minutes.
        -- Now Maul only opens the fight. Before level 16 every Swipe here is Maul (Ronin.WAIT in ui/Auto.lua).
        B10("/cast [nomod] 407995", SWIPE),
        { BEAR, DM, ROAR, SWIPE },   -- V5.3: no Wrath line here (German length)
        B10(SWIPE, "/cast [nomod] 1328617"),
        B10("/cast [nomod] 1328617", SWIPE),
        { BEAR, DM, FAERIE, SWIPE, CWR },
        { TGT, BEAR, DM, ENR, BREF, MAUL },
    } },
    { "Level 40-60", {
        D("/cast [nomod] 407995", SWIPE),   -- 26 Dec 2026, guide: Swipe before Maul; Maul in every step left no rage for Swipe
        { DIRE, DM4, ROAR, SWIPE },
        D(SWIPE, "/cast [nomod] 1328617"),
        D(SWIPE),
        { DIRE, DM4, FAERIE, SWIPE },
        { TGT, DIRE, DM4, ENR, BREF, MAUL },
    } },
}, NOTE_DRU_AOE)

Ronin.ForeverSequences = {
    RoninForever_Paladin = PALADIN,
    RoninForever_Warrior = WARRIOR,
    RoninForever_Druid   = DRUID,
    RoninForever_Paladin_AoE = PALADIN_AOE,
    RoninForever_Paladin_Shock = SHOCKPROT,
    RoninForever_Paladin_Shock_AoE = SHOCKPROT_AOE,
    RoninForever_Warrior_AoE = WARRIOR_AOE,
    RoninForever_Druid_AoE   = DRUID_AOE,
}
