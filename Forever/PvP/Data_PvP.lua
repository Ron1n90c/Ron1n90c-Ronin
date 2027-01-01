-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- WoW: FOREVER, PvP (5.6, 24 Dec 2026): the first PvP macros of Ronin. ONE macro per damage spec, single target, all levels (auto).
-- Rules (knowledge/PVP_BOOK_FOREVER.md): the player picks the target (no /targetenemy); no area damage (it breaks Polymorph, Sap,
-- traps and roots of your team); no Insignia, no bubble, Vanish, Evasion or Shield Wall by itself; interrupts and stuns on Ctrl;
-- a slow on a timer for melee; instants in between, because both players run. /use 14 only (the lower trinket, from 40):
-- the Insignia belongs in the upper slot. Two ranges are enough: battlegrounds start at level 10.
local _, Ronin = ...

local function Flat(name, specID, notes, versions)
    local v = {}
    for i, x in ipairs(versions) do
        local loop = { Type = "Loop", StepFunction = "Priority", Repeat = "1" }
        for _, m in ipairs(x[2]) do loop[#loop + 1] = { Type = "Action", type = "macro", macro = table.concat(m, "\n") } end
        v[i] = { Label = x[1], Actions = { loop }, InbuiltVariables = { Combat = true } }
    end
    return { MetaData = { Name = name, Author = "Ronin", SpecID = specID, Default = 1, Notes = notes, Help = notes }, Versions = v }
end
local function RogueRing(ring, steps) local o = {}; for c in ring:gmatch(".") do o[#o + 1] = steps[c] end; return o end
local HEAD = " PvP for WoW: Forever, first version. For battlegrounds, duels and world PvP: single target, no area damage (it would break your team's Polymorph, Sap and roots). You choose the target. From level 10 to 60 in one macro (auto). "
local TAIL = " Insignia in the UPPER trinket slot: the macro never uses it, that press is yours. From 40 the macro uses the lower trinket. Please send a combat log of a battleground: ron1n.cc/tools."
local SA, TR = "/startattack [harm,nodead]", "/use [combat]14"
local LO, HI = "Level 10-40", "Level 40-60"

-- PALADIN: Hammer of Justice, then Judgement in the same press (off the global cooldown): Seal of Command judges a stunned target about twice as hard.
local PK = "/cast [mod:shift,@player]19750;[mod:ctrl]853;[mod:alt,@player]1044"
local PJ = "/cast 20271"
local PSR = "/castsequence reset=combat 20154, 679, 679, 679"
local PSC = "/castsequence reset=combat 20375, 679, 679, 679"
local PNOTE = "Keys: Shift = Flash of Light on you, Ctrl = Hammer of Justice and Judgement in one press (a stunned target takes the big Judgement of Command), Alt = Blessing of Freedom on you."
local RET = Flat("RoninFPVP_Paladin_Ret", 70, "Retribution Paladin." .. HEAD .. "Seal first, Judgement in every press, Holy Strike on cooldown, Hammer of Wrath below 20 %. Repentance, Divine Shield and Lay on Hands stay in your hands. " .. PNOTE .. TAIL, {
    { LO, { { PK, PJ, PSR }, { SA, PK, PJ } } },
    { HI, { { PK, PJ, PSC }, { SA, PK, PJ, TR }, { SA, PK, PJ, "/cast [nomod]24275" } } },
})
local SHO = Flat("RoninFPVP_Paladin_Shock", 70, "Shockadin Paladin." .. HEAD .. "Holy Shock (20 yards, instant) and Judgement on cooldown, Holy Strike, Hammer of Wrath below 20 %. Strong while both of you run. Divine Shield and Lay on Hands stay in your hands. " .. PNOTE .. TAIL, {
    { LO, { { PK, PJ, PSR }, { SA, PK, PJ, "/cast [nomod]1311606" } } },
    { HI, { { PK, PJ, PSR }, { SA, PK, PJ, TR, "/cast [nomod]20216", "/cast [nomod]1311606" }, { SA, PK, PJ, "/cast [nomod]24275" } } },
})

-- WARRIOR
local WK = "/cast [mod:shift]402927;[mod:ctrl]1715;[mod:alt]5246"
local WF = "/cast [mod:shift]402927;[mod:ctrl]6552;[mod:alt]20252"
local WB, WS = "/cast [nostance:1]2457", "/cast [nostance:3]2458"
local CHA = "/cast [nocombat,nomod]100"
local HAM = "/cast [nomod]1715"   -- its own GSE Repeat step: a castsequence with a timer never starts again while you press
local HS, MS, BT = "/cast [nomod]78", "/cast [nomod]12294", "/cast [nomod]23881"
local ARM = Flat("RoninFPVP_Warrior_Arms", 71, "Arms Warrior." .. HEAD .. "Charge opens the fight, Hamstring stays on the target, Mortal Strike on cooldown (half healing for 10 seconds), Rend, Overpower after a dodge, Execute below 20 %. Retaliation, Shield Wall and Recklessness stay in your hands. Keys: Shift = Victory Rush, Ctrl = Hamstring at once, Alt = Intimidating Shout." .. TAIL, {
    { LO, {
        { WB, WK, CHA, HS },
        { WB, SA, WK, HAM },
        { WB, SA, WK, "/castsequence [nomod] reset=target/18 772, null", HS },
        { WB, SA, WK, HS, "/cast [combat,nomod]2687" },
        { WB, SA, WK, "/cast [nomod]7384", HS },
        { WB, SA, WK, "/cast [nomod]5308", HS },
    } },
    { HI, {
        { WB, WK, CHA, MS },
        { WB, SA, WK, HAM },
        { WB, SA, WK, "/castsequence [nomod] reset=target/18 772, null", MS },
        { WB, SA, WK, "/cast [nomod]1310222", MS },
        { WB, SA, WK, TR, MS, "/cast [combat,nomod]2687", HS },
        { WB, SA, WK, "/cast [nomod]7384", HS },
        { WB, SA, WK, "/cast [nomod]5308", HS },
    } },
})
local FUR = Flat("RoninFPVP_Warrior_Fury", 72, "Fury Warrior." .. HEAD .. "Hamstring stays on the target, Bloodthirst on cooldown (it also makes you faster), Execute below 20 %, Death Wish when it is ready. No Whirlwind on purpose: it breaks control. Levels 10-40 fight in Battle Stance. Keys: Shift = Victory Rush, Ctrl = Pummel (10-40: Hamstring), Alt = Intercept (10-40: Intimidating Shout)." .. TAIL, {
    { LO, {
        { WB, WK, CHA, HS },
        { WB, SA, WK, HAM },
        { WB, SA, WK, "/castsequence [nomod] reset=target/18 772, null", HS },
        { WB, SA, WK, HS, "/cast [combat,nomod]2687" },
        { WB, SA, WK, "/cast [nomod]7384", HS },
        { WB, SA, WK, "/cast [nomod]5308", HS },
    } },
    { HI, {
        { WS, SA, WF, BT },
        { WS, SA, WF, HAM },
        { WS, SA, WF, TR, BT, "/cast [combat,nomod]2687", HS },
        { WS, SA, WF, "/cast [combat,nomod]12328", BT },
        { WS, SA, WF, "/cast [nomod]5308", HS },
    } },
})

-- DRUID: the Cat rotation players love stays as it is; new: Pounce from Prowl, Barkskin, no target change.
local CAT = "/cast [noform][form:1]!768"
local CK = "/cast [mod:shift,@player]5185;[mod:ctrl]1238122;[mod:alt]22812"
local CK1 = "/cast [mod:shift,@player]5185;[mod:ctrl]1238122;[mod:alt]16810"
local CLW = "/cast [form,nomod]1082;[nomod]5176"
local POU = "/cast [stealth,nomod]9005"
local FCAT = Flat("RoninFPVP_Druid_Cat", 103, "Feral Cat." .. HEAD .. "Pounce opens from Prowl (from behind), then Claw, Rake, Rip and Ferocious Bite, Faerie Fire keeps the target out of stealth. Change your shape yourself to get out of roots and slows, then press on: the macro goes back to Cat. Keys: Shift = Healing Touch, Ctrl = Feral Charge, Alt = Barkskin (10-40: Nature's Grasp)." .. TAIL, {
    { LO, {
        { CAT, CK1, "/castsequence [noform,nomod] reset=target 8921, 5176, 5176, 5176", CLW },
        { CAT, CK1, "/castsequence [form,nomod] reset=target 1082, 1082, 1328618", CLW },
        { CAT, CK1, "/castsequence [form,nomod] reset=target/30 1822, 1082, 1079", CLW },
        { CAT, CK1, "/cast [form,nomod]1322605", CLW },
        { CAT, CK1, "/castsequence [form,nomod] reset=target/30 770, null", CLW },
    } },
    { HI, {
        { CAT, CK, POU, TR, "/cast [nomod]1082" },
        { CAT, CK, POU, "/castsequence [nomod] reset=target 1082, 1082, 1328618", "/cast [nomod]1082" },
        { CAT, CK, POU, "/castsequence [nomod] reset=target/30 1822, 1082, 1079", "/cast [nomod]1082" },
        { CAT, CK, POU, "/cast [nomod]1322605", "/cast [nomod]1082" },
        { CAT, CK, "/castsequence [nomod] reset=target/30 770, null", "/cast [nomod]1082" },
    } },
})
local BK = "/cast [mod:shift,@player]8936;[mod:ctrl]339;[mod:alt]22812"
local BK1 = "/cast [mod:shift,@player]8936;[mod:ctrl]339;[mod:alt]16810"
local MF, IS, FF = "/castsequence [nomod] reset=target/12 8921, null", "/castsequence [nomod] reset=target/12 5570, null", "/castsequence [nomod] reset=target/40 770, null"
local WR = "/cast [nomod]5176"
local MOO = "/cast [noform,nomod]24858"
local BAL = Flat("RoninFPVP_Druid_Balance", 102, "Balance Druid." .. HEAD .. "Moonfire and Insect Swarm stay on the target, Faerie Fire keeps it out of stealth, Wrath and Starfire when you stand, one plain Moonfire step for when you run. Keys: Shift = Regrowth on you, Ctrl = Entangling Roots, Alt = Barkskin (10-40: Nature's Grasp)." .. TAIL, {
    { LO, {
        { BK1, MF, WR }, { BK1, IS, WR }, { BK1, WR }, { BK1, "/castsequence [nomod] reset=8 5176, 2912", WR }, { BK1, "/cast [nomod]8921" }, { BK1, FF, WR },
    } },
    { HI, {
        { MOO, BK, MF, WR }, { MOO, BK, IS, WR }, { MOO, BK, TR, WR }, { MOO, BK, "/castsequence [nomod] reset=8 5176, 2912", WR }, { MOO, BK, "/cast [nomod]8921" }, { MOO, BK, FF, WR },
    } },
})

-- SHAMAN
local SK1 = "/cast [mod:shift,@player]331;[mod:ctrl]8042;[mod:alt]2484"
local SK = "/cast [mod:shift,@player]8004;[mod:ctrl]8042;[mod:alt]2484"
local SS, FRS, LB = "/cast [nomod]17364", "/cast [nomod]8056", "/cast [nomod]403"
local ENH = Flat("RoninFPVP_Shaman_Enh", 263, "Enhancement Shaman." .. HEAD .. "Stormstrike on cooldown, Frost Shock keeps the target slow, Rage of the Farseer when it is ready. Put Windfury Weapon and Lightning Shield on yourself. Lightning Bolt at five Maelstrom stacks, Purge and Ghost Wolf stay in your hands. Keys: Shift = Lesser Healing Wave (10-40: Healing Wave), Ctrl = Earth Shock (interrupt; all shocks share one cooldown), Alt = Earthbind Totem." .. TAIL, {
    { LO, { { SA, SK1, SS, FRS, "/cast [nomod]8042" }, { SA, SK1, "/castsequence [nomod] reset=target/12 8050, null", FRS } } },
    { HI, { { SA, SK, FRS }, { SA, SK, TR, SS, FRS }, { SA, SK, "/cast [combat,nomod]425336", SS, FRS } } },
})
local ELE = Flat("RoninFPVP_Shaman_Ele", 262, "Elemental Shaman." .. HEAD .. "Flame Shock, then Lightning Bolt, Frost Shock when you run or they come close, Lightning Mastery when it is ready. No Chain Lightning on purpose: it jumps to controlled targets. Purge, Grounding Totem and Tremor Totem stay in your hands. Keys: Shift = Lesser Healing Wave (10-40: Healing Wave), Ctrl = Earth Shock (interrupt), Alt = Earthbind Totem." .. TAIL, {
    { LO, { { SK1, "/castsequence [nomod] reset=target/12 8050, null", LB }, { SK1, LB }, { SK1, "/cast [nomod]8056", LB } } },
    { HI, { { SK, "/castsequence [nomod] reset=target/12 8050, null", LB }, { SK, "/cast [combat,nomod]16166", TR, LB }, { SK, LB }, { SK, "/cast [nomod]8056", LB } } },
})

-- HUNTER: no Multi-Shot, no Volley. Sniper Shot is a 4 second cast: yours.
local HK = "/cast [mod:shift]136;[mod:ctrl]5116;[mod:alt]1499"
local HA, HSS, HMK = "/cast [nomod]!75", "/castsequence [nomod] reset=target/15 1978, null", "/castsequence [nomod] reset=target/120 1130, null"
local ARC, AIM, RAP = "/cast [nomod]3044", "/cast [nomod]19434", "/cast [nomod]2973"
local CLIP, CLR = "/cast [nomod]2974", "/castsequence [nomod] reset=target/9 2974, 2973"
local HP = "/cast [@pet,dead,nocombat]982;[nopet,nocombat]883"
local HN = "Wing Clip and Raptor Strike when somebody stands next to you. Scatter Shot, Feign Death and Deterrence stay in your hands. Do not send Serpent Sting on a target you want to trap: use Alt first. Keys: Shift = Mend Pet, Ctrl = Concussive Shot, Alt = Freezing Trap."
local HBM = Flat("RoninFPVP_Hunter_BM", 253, "Beast Mastery Hunter." .. HEAD .. "Pet on the target, Hunter's Mark, Serpent Sting, Arcane Shot and Summon Hawk while you run, Aimed Shot when you stand, Intimidation and Bestial Wrath when ready. " .. HN .. TAIL, {
    { LO, { { HK, "/petattack [harm,nodead]", HSS, ARC }, { HK, HA, HMK, "/cast [nomod]1293241", ARC }, { HK, HP, HA, ARC }, { HK, HA, AIM, ARC }, { HK, "/petattack [harm,nodead]", "/cast [combat,nomod]19577", ARC }, { HK, CLR, RAP } } },
    { HI, { { HK, "/petattack [harm,nodead]", HSS, ARC }, { HK, HA, HMK, "/cast [nomod]1293241", ARC }, { HK, HP, HA, ARC }, { HK, HA, AIM, ARC }, { HK, TR, "/cast [combat,nomod]19574", "/cast [combat,nomod]3045", ARC }, { HK, "/petattack [harm,nodead]", "/cast [combat,nomod]19577", ARC }, { HK, CLR, RAP } } },
})
local HMM = Flat("RoninFPVP_Hunter_MM", 254, "Marksmanship Hunter." .. HEAD .. "Hunter's Mark, Serpent Sting and Arcane Shot while you run, Aimed Shot when you stand. Sniper Shot (4 second cast) is yours: press it from far when nobody is on you. " .. HN .. TAIL, {
    { LO, { { HK, HA, HSS, ARC }, { HK, HA, HMK, ARC }, { HK, HA, AIM, ARC }, { HK, HA, ARC }, { HK, CLR, RAP } } },
    { HI, { { HK, HA, HSS, ARC }, { HK, HA, HMK, ARC }, { HK, HA, AIM, ARC }, { HK, TR, "/cast [combat,nomod]3045", AIM }, { HK, HA, ARC }, { HK, CLR, RAP } } },
})
local HSV = Flat("RoninFPVP_Hunter_Surv", 255, "Survival Hunter (melee)." .. HEAD .. "Wing Clip stays on the target, Raptor Strike, Strider Kick (gap closer), Mongoose Bite after a dodge, Counterattack after a parry (root), Arcane Shot when nobody is in reach. The traps are yours: they share one cooldown with Alt. " .. "Keys: Shift = Mend Pet, Ctrl = Concussive Shot, Alt = Freezing Trap." .. TAIL, {
    { LO, { { SA, HK, CLIP }, { HK, HP, HSS, RAP }, { SA, HK, "/cast [nomod]1317257", RAP }, { SA, HK, RAP }, { HK, HMK, ARC }, { SA, HK, "/cast [nomod]19306", RAP }, { SA, HK, "/cast [nomod]1495", RAP } } },
    { HI, { { SA, HK, CLIP }, { HK, HP, HSS, RAP }, { SA, HK, TR, "/cast [nomod]1317257", RAP }, { SA, HK, RAP }, { HK, HMK, ARC }, { SA, HK, "/cast [nomod]19306", RAP }, { SA, HK, "/cast [nomod]1495", RAP } } },
})

-- PRIEST: Shadow Word: Death is not in the steps: when it does not kill, it takes 30 % of YOUR health.
local CH = "/stopmacro [channeling,nomod]"
local XK = "/cast [mod:shift,@player]17;[mod:ctrl]8122;[mod:alt]527"
local MFL, MBL = "/cast [nomod]15407", "/cast [nomod]8092"
local SHA = Flat("RoninFPVP_Priest_Shadow", 258, "Shadow Priest." .. HEAD .. "Shadow Word: Pain, Devouring Plague and Vampiric Embrace on the target, Mind Blast on cooldown, Mind Flay slows and fills. The macro waits while Mind Flay channels. Shadow Word: Death is not in it: when it does not kill, it takes 30 % of your own health. Silence stays in your hands. Keys: Shift = Power Word: Shield on you, Ctrl = Psychic Scream, Alt = Dispel Magic on the enemy." .. TAIL, {
    { LO, { { CH, XK, "/castsequence [nomod] reset=target/18 589, null", MFL, "/cast [nomod]585" }, { CH, XK, MBL, "/cast [nomod]585" }, { CH, XK, "/castsequence [nomod] reset=target/24 2944, null", MFL, "/cast [nomod]585" }, { CH, XK, MFL, "/cast [nomod]585" } } },
    { HI, { { CH, XK, "/castsequence [nomod] reset=target/18 589, null", MFL }, { CH, XK, TR, MBL }, { CH, XK, "/castsequence [nomod] reset=target/24 2944, null", MFL }, { CH, XK, "/castsequence [nomod] reset=target/30 15286, null", MBL }, { CH, XK, MFL } } },
})

-- WARLOCK: Curse of Exhaustion and Bane of Agony have separate places in Forever: both stay on the target.
local LK1 = "/cast [mod:shift]689;[mod:ctrl]5782;[mod:alt]1714"
local LK = "/cast [mod:shift]689;[mod:ctrl]5782;[mod:alt]6789"
local COR, AGO, SIP = "/castsequence [nomod] reset=target/18 172, null", "/castsequence [nomod] reset=target/24 980, null", "/castsequence [nomod] reset=target/30 18265, null"
local EXH, IMM = "/castsequence [nomod] reset=target/12 18223, null", "/castsequence [nomod] reset=target/15 348, null"
local SB, WRK, PA = "/cast [nomod]686", "/cast [nomod]1316697", "/petattack [harm,nodead]"
local LN = "Life Tap, Howl of Terror and your demon's spells stay in your hands. Summon your demon before the fight. DoTs break Fear early: fear first, then press the macro. Keys: Shift = Drain Life, Ctrl = Fear, Alt = Death Coil from 42 (10-40: Curse of Tongues, slows casters)."
local AFF = Flat("RoninFPVP_Warlock_Aff", 265, "Affliction Warlock." .. HEAD .. "Bane of Agony, Siphon Life, Corruption and Curse of Exhaustion (slow) on the target, most of it while you run, then Wrack (Shadow Bolt before 40). " .. LN .. TAIL, {
    { LO, { { CH, LK1, PA, AGO, SB }, { CH, LK1, COR, SB }, { CH, LK1, SIP, SB }, { CH, LK1, EXH, SB }, { CH, LK1, SB } } },
    { HI, { { CH, LK, PA, AGO, WRK, SB }, { CH, LK, COR, WRK, SB }, { CH, LK, SIP, WRK, SB }, { CH, LK, EXH, WRK, SB }, { CH, LK, TR, WRK, SB } } },
})
local DEM = Flat("RoninFPVP_Warlock_Demo", 266, "Demonology Warlock." .. HEAD .. "Your demon on the target, Bane of Agony, Corruption and Immolate, then Shadow Bolt, Searing Pain in between. Soul Link is refreshed out of combat. " .. LN .. TAIL, {
    { LO, { { LK1, PA, AGO, SB }, { LK1, COR, SB }, { LK1, "/cast [nomod]5676", SB }, { LK1, IMM, SB }, { LK1, "/castsequence [nomod] reset=combat 19028, null", SB }, { LK1, SB } } },
    { HI, { { LK, PA, AGO, SB }, { LK, COR, SB }, { LK, "/cast [nomod]5676", SB }, { LK, IMM, SB }, { LK, "/castsequence [nomod] reset=combat 19028, null", TR, SB }, { LK, SB } } },
})
local DES = Flat("RoninFPVP_Warlock_Destro", 267, "Destruction Warlock." .. HEAD .. "Immolate, then Conflagrate and Shadowburn while you run, Bane of Agony, Incinerate (Shadow Bolt before 40) when you stand, Searing Pain when somebody hits you. " .. LN .. TAIL, {
    { LO, { { LK1, PA, IMM, SB }, { LK1, "/cast [nomod]1293817", "/cast [nomod]17877", SB }, { LK1, "/cast [nomod]17877", SB }, { LK1, AGO, SB }, { LK1, "/cast [nomod]5676", SB }, { LK1, SB } } },
    { HI, { { LK, PA, IMM, "/cast [nomod]412758" }, { LK, "/cast [nomod]1293817", SB }, { LK, "/cast [nomod]17877", SB }, { LK, AGO, "/cast [nomod]412758", SB }, { LK, TR, "/cast [nomod]412758", SB }, { LK, "/cast [nomod]5676" } } },
})

-- MAGE
local MK = "/cast [mod:shift]1463;[mod:ctrl]2139;[mod:alt]122"
local MKB = "/cast [mod:shift]11426;[mod:ctrl]2139;[mod:alt]122"
local FB, FIR, IL = "/cast [nomod]116", "/cast [nomod]2136", "/cast [nomod]1312002"
local MN = "Polymorph, Blink and Ice Block stay in your hands. "
local FRO = Flat("RoninFPVP_Mage_Frost", 64, "Frost Mage." .. HEAD .. "Frostbolt slows the target, Ice Lance is instant and hits a frozen target three times harder: press Alt (Frost Nova), then the macro. Fire Blast when they are close. " .. MN .. "Keys: Shift = Ice Barrier (10-40: Mana Shield), Ctrl = Counterspell, Alt = Frost Nova." .. TAIL, {
    { LO, { { MK, IL, FB }, { MK, FB }, { MK, FIR, FB } } },
    { HI, { { MKB, IL, FB }, { MKB, FB }, { MKB, TR, FB }, { MKB, FIR, FB } } },
})
local FIM = Flat("RoninFPVP_Mage_Fire", 63, "Fire Mage." .. HEAD .. "Fire Blast on cooldown (three hits make Pyroblast a 1.5 second cast), Scorch and Frostfire Bolt (Fireball before 40), Combustion when it is ready. " .. MN .. "Keys: Shift = Mana Shield, Ctrl = Counterspell, Alt = Frost Nova." .. TAIL, {
    { LO, { { MK, FIR, "/cast [nomod]133" }, { MK, "/cast [nomod]2948", "/cast [nomod]133" }, { MK, "/cast [nomod]133" } } },
    { HI, { { MK, "/castsequence [nomod] reset=30 2136, 2136, 2136, 11366", "/cast [nomod]2948" }, { MK, "/cast [nomod]2948" }, { MK, "/cast [combat,nomod]11129", TR, "/cast [nomod]401502", "/cast [nomod]133" }, { MK, "/cast [nomod]401502", "/cast [nomod]133" } } },
})
local ARN = Flat("RoninFPVP_Mage_Arcane", 62, "Arcane Mage." .. HEAD .. "Two Arcane Blasts, then Arcane Missiles, Fire Blast on cooldown for when you run, Arcane Wrath, Arcane Power when it is ready. The macro waits while the Missiles fly. " .. MN .. "Keys: Shift = Mana Shield, Ctrl = Counterspell, Alt = Frost Nova." .. TAIL, {
    { LO, { { CH, MK, FIR, "/cast [nomod]400574", FB }, { CH, MK, "/cast [nomod]400574", FB }, { CH, MK, "/castsequence [nomod] reset=target/6 400574, 400574, 5143", FB } } },
    { HI, { { CH, MK, FIR, "/cast [nomod]400574" }, { CH, MK, "/castsequence [nomod] reset=target/6 400574, 400574, 5143", "/cast [nomod]400574" }, { CH, MK, "/cast [nomod]1326079", "/cast [nomod]400574" }, { CH, MK, "/cast [combat,nomod]12042", TR, "/cast [nomod]400574" } } },
})

-- ROGUE: Cheap Shot opens from Stealth by itself, Kidney Shot is the first finisher.
local RK = "/cast [mod:shift]1776;[mod:ctrl]1766;[mod:alt]5277"
local CS = "/cast [stealth,nomod]1833"
local SI, SHN = "/cast [nomod]1752", "/cast [nomod]1329283"
local C1 = "/castsequence [nomod] reset=target 1752, 1752, 1752, 2098"
local C2 = "/castsequence [nomod] reset=target 1752, 408, 1752, 1752, 1752, 2098"
local CM = "/castsequence [nomod] reset=target 399956, 408, 399956, 399956, 2098"
local CHE = "/castsequence [nomod] reset=target 16511, 408, 16511, 16511, 1943, 16511, 16511, 1316709"
local HE, MU = "/cast [nomod]16511", "/cast [nomod]399956"
local RN = "Sap, Blind, Vanish, Sprint and the poisons (Crippling and Wound Poison) stay in your hands. The chain starts again on a new target. Keys: Shift = Gouge (from the front), Ctrl = Kick, Alt = Evasion."
local RLO = { LO, { { RK, CS, C1, SI }, { RK, CS, SHN, SI }, { RK, CS, C1, SI } } }
local RCO = Flat("RoninFPVP_Rogue_Combat", 260, "Combat Rogue." .. HEAD .. "Cheap Shot opens from Stealth, then Sinister Strike, Kidney Shot, Eviscerate, Shank on cooldown, Riposte after a parry (disarm), Adrenaline Rush when it is ready. No Blade Flurry on purpose: it hits a second target. " .. RN .. TAIL, {
    { LO, { { RK, CS, C1, SI }, { RK, CS, SHN, SI }, { RK, "/cast [nomod]14251", C1, SI } } },
    { HI, { { RK, CS, C2, SI }, { RK, CS, SHN, SI }, { TR, "/cast [nomod]14251", C2, SI }, { "/cast [combat,nomod]13750", C2, SI } } },
})
local RAS = Flat("RoninFPVP_Rogue_Assassin", 259, "Assassination Rogue." .. HEAD .. "Cheap Shot opens from Stealth, then Mutilate (dagger in both hands), Kidney Shot, Eviscerate, Shank on cooldown. Cold Blood is yours. " .. RN .. TAIL, {
    RLO,
    { HI, { { RK, CS, CM, MU }, { RK, CS, SHN, MU }, { RK, TR, CM, MU } } },
})
local RSU = Flat("RoninFPVP_Rogue_Subtlety", 261, "Subtlety Rogue." .. HEAD .. "Cheap Shot opens from Stealth (press Premeditation first), then Hemorrhage, Kidney Shot, Rupture and Death Mark: Hemorrhage makes your bleeds much stronger. Ghostly Strike opens 7 seconds in which Garrote works without Stealth, and the macro puts Garrote on right then (Dirty Deeds lets it hit from the front). Shank on cooldown, Riposte after a parry if your talents have it. " .. RN .. TAIL, {
    { LO, { { RK, CS, C1, SI }, { RK, CS, SHN, SI }, { RK, CS, "/cast [nomod]14278", SI } } },
    -- 26 Dec 2026 (a player: Garrote belongs into the 7 s after Ghostly Strike; our Class Book said it too, the macro did not have it): a ring of 18 steps, played in
    -- this order (rust/rogue_ring.py: H chain, S Shank, G Ghostly Strike, g Garrote). Outside the window a Garrote press does nothing and saves energy.
    { HI, RogueRing("HgSgHgGgSSgHSgggGHR", { R = { RK, CS, "/cast [nomod]14251", HE }, H = { RK, CS, CHE, HE }, S = { RK, CS, SHN, HE }, G = { RK, CS, TR, "/cast [nomod]14278", HE }, g = { RK, CS, "/cast [nomod]703", HE } }) },
})

Ronin.ForeverPvPSequences = {
    RoninFPVP_Paladin_Ret = RET, RoninFPVP_Paladin_Shock = SHO, RoninFPVP_Warrior_Arms = ARM, RoninFPVP_Warrior_Fury = FUR,
    RoninFPVP_Druid_Cat = FCAT, RoninFPVP_Druid_Balance = BAL, RoninFPVP_Shaman_Enh = ENH, RoninFPVP_Shaman_Ele = ELE,
    RoninFPVP_Hunter_BM = HBM, RoninFPVP_Hunter_MM = HMM, RoninFPVP_Hunter_Surv = HSV, RoninFPVP_Priest_Shadow = SHA,
    RoninFPVP_Warlock_Aff = AFF, RoninFPVP_Warlock_Demo = DEM, RoninFPVP_Warlock_Destro = DES,
    RoninFPVP_Mage_Frost = FRO, RoninFPVP_Mage_Fire = FIM, RoninFPVP_Mage_Arcane = ARN,
    RoninFPVP_Rogue_Combat = RCO, RoninFPVP_Rogue_Assassin = RAS, RoninFPVP_Rogue_Subtlety = RSU,
}
