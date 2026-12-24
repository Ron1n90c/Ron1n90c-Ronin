-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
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
    if e.spell == "Shadowstrike" then conds[#conds + 1] = "bonusbar:1" end   -- 5.6 (two player reports): only in Stealth / Shadow Dance, no lost press outside
    if e.flags:find("p", 1, true) then conds[#conds + 1] = "@player" end
    if #conds == 0 then return "/cast " .. e.spell end
    return "/cast [" .. table.concat(conds, ",") .. "]" .. e.spell
end
-- 5.5: the keys by specialization, written by tools/retail_keys.py: all choices, the same without Ctrl, only the
-- last Alt spell (every build has it), without Ctrl. A version uses ONE Alt spell in all its steps; Ctrl is left out of a step that is full.
Ronin.KEYLINES = {
    [102] = { "/cast [mod:shift,@player]Regrowth;[mod:ctrl]Solar Beam;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@player]Regrowth;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@player]Regrowth;[mod:ctrl]Solar Beam;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@player]Regrowth;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@player]Regrowth" },
    [103] = { "/cast [mod:shift,@player]Regrowth;[mod:ctrl]Skull Bash;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@player]Regrowth;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@player]Regrowth;[mod:ctrl]Skull Bash;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@player]Regrowth;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@player]Regrowth" },
    [104] = { "/cast [mod:shift]Frenzied Regeneration;[mod:ctrl]Skull Bash;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift]Frenzied Regeneration;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift]Frenzied Regeneration;[mod:ctrl]Skull Bash;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift]Frenzied Regeneration;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift]Frenzied Regeneration" },
    [105] = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Regrowth;[mod:ctrl,@mouseover,help][mod:ctrl,@player]Nature's Cure;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Regrowth;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Regrowth;[mod:ctrl,@mouseover,help][mod:ctrl,@player]Nature's Cure;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Regrowth;[mod:alt,@cursor]Ursol's Vortex", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Regrowth" },
    [1480] = { "/cast [mod:shift][mod:ctrl]Disrupt;[mod:alt,@cursor]Sigil of Misery", "/cast [mod:shift]Disrupt;[mod:alt,@cursor]Sigil of Misery", "/cast [mod:shift][mod:ctrl]Disrupt;[mod:alt,@cursor]Sigil of Misery", "/cast [mod:shift]Disrupt;[mod:alt,@cursor]Sigil of Misery", "/cast [mod:shift]Disrupt" },
    [250] = { "/cast [mod:shift]Death Strike;[mod:ctrl]Mind Freeze;[mod:alt,known:221562]Asphyxiate;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike;[mod:alt,known:221562]Asphyxiate;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike;[mod:ctrl]Mind Freeze;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike" },
    [251] = { "/cast [mod:shift]Death Strike;[mod:ctrl]Mind Freeze;[mod:alt,known:221562]Asphyxiate;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike;[mod:alt,known:221562]Asphyxiate;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike;[mod:ctrl]Mind Freeze;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike" },
    [252] = { "/cast [mod:shift]Death Strike;[mod:ctrl]Mind Freeze;[mod:alt,known:221562]Asphyxiate;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike;[mod:alt,known:221562]Asphyxiate;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike;[mod:ctrl]Mind Freeze;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike;[mod:alt]Death Grip", "/cast [mod:shift]Death Strike" },
    [253] = { "/cast [mod:shift]Exhilaration;[mod:ctrl]Counter Shot;[mod:alt,known:19577]Intimidation;[mod:alt,@cursor]Freezing Trap", "/cast [mod:shift]Exhilaration;[mod:alt,known:19577]Intimidation;[mod:alt,@cursor]Freezing Trap", "/cast [mod:shift]Exhilaration;[mod:ctrl]Counter Shot;[mod:alt,@cursor]Freezing Trap", "/cast [mod:shift]Exhilaration;[mod:alt,@cursor]Freezing Trap", "/cast [mod:shift]Exhilaration" },
    [254] = { "/cast [mod:shift]Exhilaration;[mod:ctrl]Counter Shot;[mod:alt,@cursor]Binding Shot", "/cast [mod:shift]Exhilaration;[mod:alt,@cursor]Binding Shot", "/cast [mod:shift]Exhilaration;[mod:ctrl]Counter Shot;[mod:alt,@cursor]Binding Shot", "/cast [mod:shift]Exhilaration;[mod:alt,@cursor]Binding Shot", "/cast [mod:shift]Exhilaration" },
    [255] = { "/cast [mod:shift]Exhilaration;[mod:ctrl]Muzzle;[mod:alt,known:19577]Intimidation;[mod:alt,@cursor]Freezing Trap", "/cast [mod:shift]Exhilaration;[mod:alt,known:19577]Intimidation;[mod:alt,@cursor]Freezing Trap", "/cast [mod:shift]Exhilaration;[mod:ctrl]Muzzle;[mod:alt,@cursor]Freezing Trap", "/cast [mod:shift]Exhilaration;[mod:alt,@cursor]Freezing Trap", "/cast [mod:shift]Exhilaration" },
    [259] = { "/cast [mod:shift]Crimson Vial;[mod:ctrl]Kick;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial;[mod:ctrl]Kick;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial" },
    [260] = { "/cast [mod:shift]Crimson Vial;[mod:ctrl]Kick;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial;[mod:ctrl]Kick;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial" },
    [261] = { "/cast [mod:shift]Crimson Vial;[mod:ctrl]Kick;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial;[mod:ctrl]Kick;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial;[mod:alt]Kidney Shot", "/cast [mod:shift]Crimson Vial" },
    [262] = { "/cast [mod:shift,@player]Healing Surge;[mod:ctrl]Wind Shear;[mod:alt,@cursor]Capacitor Totem", "/cast [mod:shift,@player]Healing Surge;[mod:alt,@cursor]Capacitor Totem", "/cast [mod:shift,@player]Healing Surge;[mod:ctrl]Wind Shear;[mod:alt,@cursor]Capacitor Totem", "/cast [mod:shift,@player]Healing Surge;[mod:alt,@cursor]Capacitor Totem", "/cast [mod:shift,@player]Healing Surge" },
    [263] = { "/cast [mod:shift,@player]Healing Surge;[mod:ctrl]Wind Shear;[mod:alt,@cursor]Capacitor Totem", "/cast [mod:shift,@player]Healing Surge;[mod:alt,@cursor]Capacitor Totem", "/cast [mod:shift,@player]Healing Surge;[mod:ctrl]Wind Shear;[mod:alt,@cursor]Capacitor Totem", "/cast [mod:shift,@player]Healing Surge;[mod:alt,@cursor]Capacitor Totem", "/cast [mod:shift,@player]Healing Surge" },
    [264] = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Healing Wave;[mod:ctrl]Wind Shear;[mod:alt,known:192058,@cursor]Capacitor Totem;[mod:alt,@cursor]Earthbind Totem", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Healing Wave;[mod:alt,known:192058,@cursor]Capacitor Totem;[mod:alt,@cursor]Earthbind Totem", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Healing Wave;[mod:ctrl]Wind Shear;[mod:alt,@cursor]Earthbind Totem", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Healing Wave;[mod:alt,@cursor]Earthbind Totem", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Healing Wave" },
    [265] = { "/cast [mod:shift]Drain Life;[mod:ctrl]Command Demon;[mod:alt]Mortal Coil", "/cast [mod:shift]Drain Life;[mod:alt]Mortal Coil", "/cast [mod:shift]Drain Life;[mod:ctrl]Command Demon;[mod:alt]Mortal Coil", "/cast [mod:shift]Drain Life;[mod:alt]Mortal Coil", "/cast [mod:shift]Drain Life" },
    [266] = { "/cast [mod:shift]Drain Life;[mod:ctrl]Command Demon;[mod:alt,@cursor]Shadowfury", "/cast [mod:shift]Drain Life;[mod:alt,@cursor]Shadowfury", "/cast [mod:shift]Drain Life;[mod:ctrl]Command Demon;[mod:alt,@cursor]Shadowfury", "/cast [mod:shift]Drain Life;[mod:alt,@cursor]Shadowfury", "/cast [mod:shift]Drain Life" },
    [267] = { "/cast [mod:shift]Drain Life;[mod:ctrl]Command Demon;[mod:alt]Mortal Coil", "/cast [mod:shift]Drain Life;[mod:alt]Mortal Coil", "/cast [mod:shift]Drain Life;[mod:ctrl]Command Demon;[mod:alt]Mortal Coil", "/cast [mod:shift]Drain Life;[mod:alt]Mortal Coil", "/cast [mod:shift]Drain Life" },
    [268] = { "/cast [mod:shift,@player]Vivify;[mod:ctrl]Spear Hand Strike;[mod:alt]Leg Sweep", "/cast [mod:shift,@player]Vivify;[mod:alt]Leg Sweep", "/cast [mod:shift,@player]Vivify;[mod:ctrl]Spear Hand Strike;[mod:alt]Leg Sweep", "/cast [mod:shift,@player]Vivify;[mod:alt]Leg Sweep", "/cast [mod:shift,@player]Vivify" },
    [269] = { "/cast [mod:shift,@player]Vivify;[mod:ctrl]Spear Hand Strike;[mod:alt]Leg Sweep", "/cast [mod:shift,@player]Vivify;[mod:alt]Leg Sweep", "/cast [mod:shift,@player]Vivify;[mod:ctrl]Spear Hand Strike;[mod:alt]Leg Sweep", "/cast [mod:shift,@player]Vivify;[mod:alt]Leg Sweep", "/cast [mod:shift,@player]Vivify" },
    [270] = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Vivify;[mod:ctrl,@mouseover,help][mod:ctrl,@player]Detox;[mod:alt]Leg Sweep", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Vivify;[mod:alt]Leg Sweep", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Vivify;[mod:ctrl,@mouseover,help][mod:ctrl,@player]Detox;[mod:alt]Leg Sweep", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Vivify;[mod:alt]Leg Sweep", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Vivify" },
    [577] = { "/cast [mod:shift][mod:ctrl]Disrupt;[mod:alt]Chaos Nova", "/cast [mod:shift]Disrupt;[mod:alt]Chaos Nova", "/cast [mod:shift][mod:ctrl]Disrupt;[mod:alt]Chaos Nova", "/cast [mod:shift]Disrupt;[mod:alt]Chaos Nova", "/cast [mod:shift]Disrupt" },
    [581] = { "/cast [mod:shift]Soul Cleave;[mod:ctrl]Disrupt;[mod:alt,known:179057]Chaos Nova;[mod:alt,@cursor]Sigil of Misery", "/cast [mod:shift]Soul Cleave;[mod:alt,known:179057]Chaos Nova;[mod:alt,@cursor]Sigil of Misery", "/cast [mod:shift]Soul Cleave;[mod:ctrl]Disrupt;[mod:alt,@cursor]Sigil of Misery", "/cast [mod:shift]Soul Cleave;[mod:alt,@cursor]Sigil of Misery", "/cast [mod:shift]Soul Cleave" },
    [62] = { "/cast [mod:shift,@player]Prismatic Barrier;[mod:ctrl]Counterspell;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Prismatic Barrier;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Prismatic Barrier;[mod:ctrl]Counterspell;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Prismatic Barrier;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Prismatic Barrier" },
    [63] = { "/cast [mod:shift,@player]Blazing Barrier;[mod:ctrl]Counterspell;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Blazing Barrier;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Blazing Barrier;[mod:ctrl]Counterspell;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Blazing Barrier;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Blazing Barrier" },
    [64] = { "/cast [mod:shift,@player]Ice Barrier;[mod:ctrl]Counterspell;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Ice Barrier;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Ice Barrier;[mod:ctrl]Counterspell;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Ice Barrier;[mod:alt]Frost Nova", "/cast [mod:shift,@player]Ice Barrier" },
    [65] = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Flash of Light;[mod:ctrl,@mouseover,help][mod:ctrl,@player]Cleanse;[mod:alt]Hammer of Justice", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Flash of Light;[mod:alt]Hammer of Justice", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Flash of Light;[mod:ctrl,@mouseover,help][mod:ctrl,@player]Cleanse;[mod:alt]Hammer of Justice", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Flash of Light;[mod:alt]Hammer of Justice", "/cast [mod:shift,@mouseover,help][mod:shift,@player]Flash of Light" },
    [66] = { "/cast [mod:shift,@player]Word of Glory;[mod:ctrl]Rebuke;[mod:alt]Hammer of Justice", "/cast [mod:shift,@player]Word of Glory;[mod:alt]Hammer of Justice", "/cast [mod:shift,@player]Word of Glory;[mod:ctrl]Rebuke;[mod:alt]Hammer of Justice", "/cast [mod:shift,@player]Word of Glory;[mod:alt]Hammer of Justice", "/cast [mod:shift,@player]Word of Glory" },
    [70] = { "/cast [mod:shift,@player]Word of Glory;[mod:ctrl]Rebuke;[mod:alt]Hammer of Justice", "/cast [mod:shift,@player]Word of Glory;[mod:alt]Hammer of Justice", "/cast [mod:shift,@player]Word of Glory;[mod:ctrl]Rebuke;[mod:alt]Hammer of Justice", "/cast [mod:shift,@player]Word of Glory;[mod:alt]Hammer of Justice", "/cast [mod:shift,@player]Word of Glory" },
    [71] = { "/cast [mod:shift]Impending Victory;[mod:ctrl]Pummel;[mod:alt]Storm Bolt", "/cast [mod:shift]Impending Victory;[mod:alt]Storm Bolt", "/cast [mod:shift]Impending Victory;[mod:ctrl]Pummel;[mod:alt]Storm Bolt", "/cast [mod:shift]Impending Victory;[mod:alt]Storm Bolt", "/cast [mod:shift]Impending Victory" },
    [72] = { "/cast [mod:shift]Impending Victory;[mod:ctrl]Pummel;[mod:alt]Storm Bolt", "/cast [mod:shift]Impending Victory;[mod:alt]Storm Bolt", "/cast [mod:shift]Impending Victory;[mod:ctrl]Pummel;[mod:alt]Storm Bolt", "/cast [mod:shift]Impending Victory;[mod:alt]Storm Bolt", "/cast [mod:shift]Impending Victory" },
    [73] = { "/cast [mod:shift]Impending Victory;[mod:ctrl]Pummel;[mod:alt,known:46968]Shockwave;[mod:alt]Taunt", "/cast [mod:shift]Impending Victory;[mod:alt,known:46968]Shockwave;[mod:alt]Taunt", "/cast [mod:shift]Impending Victory;[mod:ctrl]Pummel;[mod:alt]Taunt", "/cast [mod:shift]Impending Victory;[mod:alt]Taunt", "/cast [mod:shift]Impending Victory" },
    ["RoninDPS_Fury_Thane"] = { "/cast [mod:shift]Impending Victory;[mod:ctrl]Pummel;[mod:alt]Shockwave", "/cast [mod:shift]Impending Victory;[mod:alt]Shockwave", "/cast [mod:shift]Impending Victory;[mod:ctrl]Pummel;[mod:alt]Shockwave", "/cast [mod:shift]Impending Victory;[mod:alt]Shockwave", "/cast [mod:shift]Impending Victory" },
    ["RoninDPS_Fury_Thane_AoE"] = { "/cast [mod:shift]Impending Victory;[mod:ctrl]Pummel;[mod:alt]Shockwave", "/cast [mod:shift]Impending Victory;[mod:alt]Shockwave", "/cast [mod:shift]Impending Victory;[mod:ctrl]Pummel;[mod:alt]Shockwave", "/cast [mod:shift]Impending Victory;[mod:alt]Shockwave", "/cast [mod:shift]Impending Victory" },
}
-- GSE writes one space after the conditions and after every ; : count the text as GSE does
function Ronin.GSELen(text)
    return #text + select(2, text:gsub("%][^%s%[]", "")) + select(2, text:gsub(";%S", ""))
end
-- steps = { { before = text, after = text }, ... }; returns the key line of every step
function Ronin.FitKeys(steps, specID, limit, letters, K)
    local out = {}
    K = K or Ronin.KEYLINES[specID]
    letters = letters or Ronin.GSELen
    local first = 1
    for _, s in ipairs(steps) do
        s.n = letters(s.before .. s.after)
        if s.n + letters(K[2]) > limit then first = 3 end
    end
    for i, s in ipairs(steps) do   -- Ctrl first, then Alt is left out of a step that is full
        out[i] = (s.n + letters(K[first]) <= limit) and K[first] or (s.n + letters(K[first + 1]) <= limit) and K[first + 1] or K[5]
    end
    return out
end
-- 5.6.1 (a player: "Shift, Ctrl and Alt vary through the whole macro"): a step too long for all three keys gets shorter first. Nothing that
-- plays is lost: the form line stays in at least two steps and wherever it has room, the spell a DoT chain counts is in the chain already,
-- and one /stopmacro [channeling] behind the keys does the work of [nochanneling] on every line.
function Ronin.MakeRoom(steps, specID, limit, keepfill, letters, K)   -- letters, K: the client's language (Ronin.FitLocale)
    local full = (K or Ronin.KEYLINES[specID])[1]
    letters = letters or Ronin.GSELen
    local function long(s) return letters(s.before .. full .. s.after) > limit end
    -- the target line of a full step moves to the steps with room (more of them have it then, so the next enemy comes even faster)
    for _, s in ipairs(steps) do
        local T = s.before:match("/targetenemy[^\n]*\n")
        if T and long(s) then
            local to, has = {}, 0
            for _, x in ipairs(steps) do
                if x ~= s and x.before:find(T, 1, true) then has = has + 1
                elseif x ~= s and not long({ before = T .. x.before, after = x.after }) then to[#to + 1] = x end
            end
            if #to + has >= 2 then
                for _, x in ipairs(to) do x.before = T .. x.before end
                local a, b = s.before:find(T, 1, true); s.before = s.before:sub(1, a - 1) .. s.before:sub(b + 1)
            end
        end
    end
    for i, s in ipairs(steps) do
        local form = s.before:match("/cast %[noform%][^\n]*\n"); local more = 0
        for _, x in ipairs(steps) do if form and x ~= s and x.before:find(form, 1, true) then more = more + 1 end end
        if long(s) and more > 1 then s.before = s.before:gsub("/cast %[noform%][^\n]*\n", "") end
        if long(s) and not keepfill and specID ~= 105 then   -- Restoration builds without Sunfire need the filler behind the chain
            local count = s.after:match("reset=target/combat [^\n]*, ([^,\n]+)")
            local last = s.after:match("\n([^\n]*)$")
            if count and last and not s.after:find("noknown", 1, true) and last:gsub("%[[^%]]*%]", "") == "/cast " .. count then s.after = s.after:sub(1, #s.after - #last - 1) end
        end
        if long(s) then
            local n, all = 0, true
            for l in s.after:gmatch("[^\n]+") do
                if l:find("[%[,]nochanneling[%],]") then n = n + 1 elseif not l:find("nocombat", 1, true) then all = false end   -- a pet line outside combat needs no gate
            end
            if all and n > 1 then
                s.after = "\n/stopmacro [channeling]" .. s.after:gsub("%[nochanneling%]", ""):gsub(",nochanneling", ""):gsub("nochanneling,", "")
            end
        end
    end
end
function Ronin.KeyedLoop(loop, specID, trinkets, keepfill)   -- "@KEYS" = the place of the key line
    local steps = {}
    for i, a in ipairs(loop) do
        local x, y = a.macro:find("@KEYS", 1, true)
        steps[i] = { before = a.macro:sub(1, x - 1), after = a.macro:sub(y + 1) }
    end
    -- 5.5: both trinkets with the big cooldowns, in the step tools/retail_trinkets.py chose (DPS only)
    for slot = 14, 13, -1 do
        local t = trinkets and steps[trinkets[slot - 12]]
        if t then
            local c = t.after:find("nochanneling", 1, true) and "combat,nochanneling" or "combat"
            t.after = "\n/use [" .. c .. "]" .. slot .. t.after
        end
    end
    Ronin.MakeRoom(steps, specID, 250, keepfill)
    for i, l in ipairs(Ronin.FitKeys(steps, specID, 250)) do loop[i].macro = steps[i].before .. l .. steps[i].after end
    return { loop }
end
Ronin.TRINKET_STEP = {
    RoninDPS_Aff_Hellcaller = { ["Beginner"] = { 1, 7 }, ["Delve"] = { 1, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 1, 2 }, ["Raid"] = { 1, 2 } },
    RoninDPS_Aff_Hellcaller_AoE = { ["Beginner"] = { 1, 7 }, ["Delve"] = { 1, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 1, 2 }, ["Raid"] = { 1, 2 } },
    RoninDPS_Aff_SoulHarv_AoE = { ["Beginner"] = { 1, 7 }, ["Delve"] = { 1, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 1, 2 }, ["Raid"] = { 1, 2 } },
    RoninDPS_Aff_SoulHarvester = { ["Beginner"] = { 1, 7 }, ["Delve"] = { 1, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 1, 2 }, ["Raid"] = { 1, 2 } },
    RoninDPS_Arc_Spell_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Arc_Spellslinger = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Arc_Sun_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Arc_Sunfury = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Arms_Colossus = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Arms_Colossus_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Arms_Slayer = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Arms_Slayer_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_BM_DarkRanger = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_BM_DarkRanger_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_BM_PackLeader = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_BM_PackLeader_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Bal_Elune_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Bal_Keeper_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Balance_Elune = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Balance_Keeper = { ["Beginner"] = { 2, 2 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DH_Dev_Annih_AoE = { ["Beginner"] = { 5, 5 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DH_Dev_VScar_AoE = { ["Beginner"] = { 6, 6 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DH_Dev_VoidScar = { ["Beginner"] = { 3, 3 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DH_Devourer_Annih = { ["Beginner"] = { 3, 3 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DH_Hav_Aldr_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DH_Hav_Fel_AoE = { ["Beginner"] = { 4, 4 }, ["Delve"] = { 5, 5 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 4, 4 }, ["Raid"] = { 4, 4 } },
    RoninDPS_DH_Havoc_Aldrachi = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DH_Havoc_FelScarred = { ["Beginner"] = { 2, 2 }, ["Delve"] = { 3, 3 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 3, 3 }, ["Raid"] = { 3, 3 } },
    RoninDPS_DK_Frost_Dbr_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DK_Frost_Deathbr = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DK_Frost_Rider = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DK_Frost_Rider_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_DK_Unh_Rider_AoE = { ["Beginner"] = { 1, 1 }, ["Delve"] = { 1, 1 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 1, 1 }, ["Raid"] = { 1, 1 } },
    RoninDPS_DK_Unh_Sanlayn_AoE = { ["Beginner"] = { 1, 1 }, ["Delve"] = { 1, 1 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 1, 1 }, ["Raid"] = { 1, 1 } },
    RoninDPS_DK_Unholy_Rider = { ["Beginner"] = { 1, 1 }, ["Delve"] = { 1, 1 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 1, 1 }, ["Raid"] = { 1, 1 } },
    RoninDPS_DK_Unholy_Sanlayn = { ["Beginner"] = { 1, 1 }, ["Delve"] = { 1, 1 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 1, 1 }, ["Raid"] = { 1, 1 } },
    RoninDPS_Demo_Diab_AoE = { ["Beginner"] = { 5, 1 }, ["Delve"] = { 6, 1 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 5, 1 }, ["Raid"] = { 5, 1 } },
    RoninDPS_Demo_Diabolist = { ["Beginner"] = { 5, 5 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Demo_SoulH_AoE = { ["Beginner"] = { 5, 1 }, ["Delve"] = { 6, 1 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 5, 1 }, ["Raid"] = { 5, 1 } },
    RoninDPS_Demo_SoulHarvester = { ["Beginner"] = { 5, 5 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Destro_Diab_AoE = { ["Beginner"] = { 7, 1 }, ["Delve"] = { 2, 1 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 2, 1 }, ["Raid"] = { 2, 1 } },
    RoninDPS_Destro_Diabolist = { ["Beginner"] = { 7, 1 }, ["Delve"] = { 2, 1 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 1 }, ["Raid"] = { 2, 1 } },
    RoninDPS_Destro_Hell_AoE = { ["Beginner"] = { 7, 1 }, ["Delve"] = { 2, 1 }, ["Leveling"] = { 2, 2 }, ["Mythic+"] = { 2, 1 }, ["Raid"] = { 2, 1 } },
    RoninDPS_Destro_Hellcaller = { ["Beginner"] = { 7, 1 }, ["Delve"] = { 2, 1 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 1 }, ["Raid"] = { 2, 1 } },
    RoninDPS_Ele_Farseer = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Ele_Farseer_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Ele_Storm_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Ele_Stormbringer = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Enh_Storm_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Enh_Stormbringer = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Enh_Totemic = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Enh_Totemic_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Feral_Claw = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Feral_Claw_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Feral_Wild_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Feral_Wildstalker = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Fire_FF_AoE = { ["Beginner"] = { 3, 3 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Fire_Frostfire = { ["Beginner"] = { 3, 3 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Fire_Sun_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Fire_Sunfury = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Frost_FF_AoE = { ["Beginner"] = { 2, 2 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Frost_Frostfire = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Frost_Spell_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Frost_Spellslinger = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 2 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Fury_Slayer = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Fury_Slayer_AoE = { ["Beginner"] = { 4, 4 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Fury_Thane = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Fury_Thane_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_MM_DarkRanger = { ["Beginner"] = { 3, 3 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_MM_DarkRanger_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_MM_Sentinel = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_MM_Sentinel_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Monk_WW_Cond_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Monk_WW_Conduit = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Monk_WW_SPan_AoE = { ["Beginner"] = { 6, 6 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Monk_WW_ShadoPan = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 1, 1 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Pal_Ret_Herald_AoE = { ["Beginner"] = { 1, 1 }, ["Delve"] = { 1, 1 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 1, 1 }, ["Raid"] = { 1, 1 } },
    RoninDPS_Pal_Ret_Templar_AoE = { ["Beginner"] = { 1, 1 }, ["Delve"] = { 1, 1 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 1, 1 }, ["Raid"] = { 1, 1 } },
    RoninDPS_Paladin_Ret_Herald = { ["Beginner"] = { 1, 1 }, ["Delve"] = { 1, 1 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 1, 1 }, ["Raid"] = { 1, 1 } },
    RoninDPS_Paladin_Ret_Templar = { ["Beginner"] = { 1, 1 }, ["Delve"] = { 1, 1 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 1, 1 }, ["Raid"] = { 1, 1 } },
    RoninDPS_Rogue_Assa_FB_AoE = { ["Beginner"] = { 8, 8 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Rogue_Assa_Fateb = { ["Beginner"] = { 8, 8 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Rogue_Out_Trick_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Rogue_Out_Trickst = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Rogue_Sub_DS_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Rogue_Sub_Deathst = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Rogue_Sub_Trick_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_Rogue_Sub_Trickst = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 4, 4 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_SV_PackLeader = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_SV_PackLeader_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_SV_Sentinel = { ["Beginner"] = { 3, 3 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
    RoninDPS_SV_Sentinel_AoE = { ["Beginner"] = { 7, 7 }, ["Delve"] = { 2, 2 }, ["Leveling"] = { 3, 3 }, ["Mythic+"] = { 2, 2 }, ["Raid"] = { 2, 2 } },
}
local function BuildMacro(spec, tier, list, raid)
    local lines = {}
    if tier == 1 then
        lines[#lines + 1] = raid and "/targetenemy [noexists]" or "/targetenemy [noharm][dead]"
        if not spec.preall then for _, p in ipairs(spec.pre or {}) do lines[#lines + 1] = p end end
    end
    if spec.preall then for _, p in ipairs(spec.pre or {}) do lines[#lines + 1] = p end end
    lines[#lines + 1] = "@KEYS"   -- 5.5: the key line comes from tools/retail_keys.py, by specialization
    for _, e in ipairs(list) do lines[#lines + 1] = CastLine(e, spec.nomod, spec.gate) end
    return table.concat(lines, "\n")
end
local function BuildActions(spec, tiers, raid, tstep, keepfill)
    local loop = { Type = "Loop", StepFunction = "Priority", Repeat = "1" }
    for i, list in ipairs(tiers) do
        loop[i] = { Type = "Action", type = "macro", macro = BuildMacro(spec, i, list, raid) }
    end
    return Ronin.KeyedLoop(loop, Ronin.KEYSPEC, tstep, keepfill)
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
    Ronin.KEYSPEC = Ronin.KEYLINES[name] and name or specID
    local T = Ronin.TRINKET_STEP[name] or {}
    return {
        MetaData = {
            Name = name, Author = "Ronin", SpecID = specID, Default = 1,
            MythicPlus = 1, Heroic = 1, Dungeon = 1, Timewalking = 1, Mythic = 1,
            PVP = 1, Raid = 2, Scenario = 3, Notes = notes, Help = notes,
        },
        Versions = {
            [1] = { Label = "Mythic+",  Actions = BuildActions(spec, MplusOrder(list), false, T["Mythic+"]), InbuiltVariables = { Combat = true } },
            [2] = { Label = "Raid",     Actions = BuildActions(spec, RaidOrder(list), true, T["Raid"]), InbuiltVariables = { Combat = true } },
            [3] = { Label = "Delve",    Actions = BuildActions(spec, DelveOrder(list, def), false, T["Delve"]), InbuiltVariables = { Combat = true } },
            [4] = { Label = "Beginner", Actions = BuildActions(spec, BeginnerOrder(list, def), false, T["Beginner"]), InbuiltVariables = { Combat = true } },
            [5] = { Label = "Leveling", Actions = BuildActions(spec, lvl, false, T["Leveling"], true), InbuiltVariables = { Combat = true } },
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
local D_PAL = { S("Divine Protection", "c") }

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
    { S("Soul Reaper"), S("Necrotic Coil"), S("Death Coil") },
    { S("Scourge Strike"), S("Festering Strike"), S("Death Coil") },
    { R("/castsequence reset=5 Festering Strike, Scourge Strike, Scourge Strike"), S("Death Coil"), S("Festering Strike") },
    { S("Death Coil"), S("Scourge Strike"), S("Festering Strike") },
    { S("Army of the Dead", "c"), S("Scourge Strike") },
}, { S("Anti-Magic Shell", "c"), S("Death Coil") }, "Unholy DK, Rider of the Apocalypse. Raid and Delve: Rider of the Apocalypse (Army of the Dead, Summon Gargoyle, Dark Transformation). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Death Strike, Ctrl = Mind Freeze, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Outbreak"), S("Putrefy"), S("Festering Strike"), S("Death Coil") },
    { S("Dark Transformation", "c"), S("Scourge Strike"), S("Death Coil") },
    { S("Soul Reaper"), S("Death and Decay", "p"), S("Festering Strike"), S("Death Coil") },
})

Retail.RoninDPS_DK_Unh_Rider_AoE = DPS("RoninDPS_DK_Unh_Rider_AoE", 252, C_DKU, {
    { S("Putrefy"), S("Outbreak"), S("Dark Transformation", "c"), S("Epidemic") },
    { S("Death and Decay", "p"), S("Soul Reaper"), S("Epidemic") },
    { S("Epidemic"), S("Scourge Strike"), S("Festering Strike") },
    { R("/castsequence reset=5 Festering Strike, Scourge Strike, Scourge Strike"), S("Epidemic"), S("Festering Strike") },
    { S("Scourge Strike"), S("Festering Strike"), S("Epidemic") },
    { S("Army of the Dead", "c"), S("Epidemic") },
}, { S("Anti-Magic Shell", "c"), S("Epidemic") }, "Unholy DK, Rider of the Apocalypse. Raid and Delve: Rider of the Apocalypse (Army of the Dead, Summon Gargoyle, Dark Transformation). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DK_Unholy_Rider (Talents button in /ronin). Keys: Shift = Death Strike, Ctrl = Mind Freeze, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Outbreak"), S("Death and Decay", "p"), S("Epidemic") },
    { S("Dark Transformation", "c"), S("Festering Strike"), S("Epidemic") },
    { S("Putrefy"), S("Scourge Strike"), S("Epidemic"), S("Death Coil") },
})

Retail.RoninDPS_DK_Unholy_Sanlayn = DPS("RoninDPS_DK_Unholy_Sanlayn", 252, C_DKU, {
    { S("Putrefy"), S("Outbreak"), S("Dark Transformation", "c"), S("Death Coil") },
    { S("Soul Reaper"), S("Necrotic Coil"), S("Death Coil") },
    { S("Vampiric Strike"), S("Scourge Strike"), S("Festering Strike") },
    { R("/castsequence reset=5 Festering Strike, Scourge Strike, Scourge Strike"), S("Death Coil"), S("Festering Strike") },
    { S("Vampiric Strike"), S("Death Coil"), S("Scourge Strike") },
    { S("Army of the Dead", "c"), S("Scourge Strike") },
}, { S("Anti-Magic Shell", "c"), S("Death Coil") }, "Unholy DK, San'layn. Mythic+: San'layn (Vampiric Strike, Essence of the Blood Queen, Dark Transformation windows). No Death and Decay on single target. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Death Strike, Ctrl = Mind Freeze, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Outbreak"), S("Putrefy"), S("Festering Strike"), S("Death Coil") },
    { S("Dark Transformation", "c"), S("Scourge Strike"), S("Death Coil") },
    { S("Soul Reaper"), S("Death and Decay", "p"), S("Festering Strike"), S("Death Coil") },
})

Retail.RoninDPS_DK_Unh_Sanlayn_AoE = DPS("RoninDPS_DK_Unh_Sanlayn_AoE", 252, C_DKU, {
    { S("Putrefy"), S("Outbreak"), S("Dark Transformation", "c"), S("Epidemic") },
    { S("Death and Decay", "p"), S("Soul Reaper"), S("Epidemic") },
    { S("Epidemic"), S("Vampiric Strike"), S("Scourge Strike") },
    { R("/castsequence reset=5 Festering Strike, Scourge Strike, Scourge Strike"), S("Epidemic"), S("Festering Strike") },
    { S("Vampiric Strike"), S("Scourge Strike"), S("Epidemic") },
    { S("Army of the Dead", "c"), S("Epidemic") },
}, { S("Anti-Magic Shell", "c"), S("Epidemic") }, "Unholy DK, San'layn. Mythic+: San'layn (Vampiric Strike, Essence of the Blood Queen, Dark Transformation windows). No Death and Decay on single target. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DK_Unholy_Sanlayn (Talents button in /ronin). Keys: Shift = Death Strike, Ctrl = Mind Freeze, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Outbreak"), S("Death and Decay", "p"), S("Epidemic") },
    { S("Dark Transformation", "c"), S("Festering Strike"), S("Epidemic") },
    { S("Putrefy"), S("Scourge Strike"), S("Epidemic"), S("Death Coil") },
})

Retail.RoninDPS_DK_Frost_Deathbr = DPS("RoninDPS_DK_Frost_Deathbr", 251, C_DK, {
    { S("Obliterate"), S("Frost Strike"), S("Howling Blast") },
    { S("Howling Blast"), S("Frost Strike"), S("Obliterate") },
    { S("Frost Strike"), S("Obliterate"), S("Howling Blast") },
    { R("/castsequence reset=5 Obliterate, Obliterate, Frost Strike"), S("Howling Blast"), S("Frost Strike") },
    { S("Reaper's Mark"), S("Empower Rune Weapon", "c"), S("Obliterate") },
    { S("Pillar of Frost", "c"), S("Breath of Sindragosa", "c"), S("Frostwyrm's Fury", "c"), S("Remorseless Winter", "c"), S("Frost Strike") },
}, { S("Anti-Magic Shell", "c"), S("Frost Strike") }, "Frost DK, Deathbringer. Raid and Mythic+: Deathbringer (Reaper's Mark before Pillar of Frost, Frostwyrm's Fury, Breath of Sindragosa). AoE uses Frostscythe and Glacial Advance. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Death Strike, Ctrl = Mind Freeze, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Anti-Magic Shell", "c"), S("Howling Blast") }, "Frost DK, Deathbringer. Raid and Mythic+: Deathbringer (Reaper's Mark before Pillar of Frost, Frostwyrm's Fury, Breath of Sindragosa). AoE uses Frostscythe and Glacial Advance. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DK_Frost_Deathbr (Talents button in /ronin). Keys: Shift = Death Strike, Ctrl = Mind Freeze, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Anti-Magic Shell", "c"), S("Frost Strike") }, "Frost DK, Rider of the Apocalypse. Delve: Rider of the Apocalypse (Breath of Sindragosa, Frostbane, Remorseless Winter). AoE uses Frostscythe and Glacial Advance. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Death Strike, Ctrl = Mind Freeze, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Anti-Magic Shell", "c"), S("Howling Blast") }, "Frost DK, Rider of the Apocalypse. Delve: Rider of the Apocalypse (Breath of Sindragosa, Frostbane, Remorseless Winter). AoE uses Frostscythe and Glacial Advance. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DK_Frost_Rider (Talents button in /ronin). Keys: Shift = Death Strike, Ctrl = Mind Freeze, Alt = Asphyxiate. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Blur", "c"), S("Demon's Bite") }, "Havoc DH, Aldrachi Reaver. Raid: Aldrachi Reaver single target (Essence Break, Reaver's Glaive, Cycle of Hatred). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift or Ctrl = Disrupt, Alt = Chaos Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Blur", "c"), S("Demon's Bite") }, "Havoc DH, Aldrachi Reaver. Raid: Aldrachi Reaver single target (Essence Break, Reaver's Glaive, Cycle of Hatred). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DH_Havoc_Aldrachi (Talents button in /ronin). Keys: Shift or Ctrl = Disrupt, Alt = Chaos Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Blur", "c"), S("Demon's Bite") }, "Havoc DH, Fel-Scarred. Mythic+ and Delve: Fel-Scarred AoE (Eye Beam, Immolation Aura, Demonsurge, A Fire Inside). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift or Ctrl = Disrupt, Alt = Chaos Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Blur", "c"), S("Demon's Bite") }, "Havoc DH, Fel-Scarred. Mythic+ and Delve: Fel-Scarred AoE (Eye Beam, Immolation Aura, Demonsurge, A Fire Inside). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DH_Havoc_FelScarred (Talents button in /ronin). Keys: Shift or Ctrl = Disrupt, Alt = Chaos Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Blur", "c"), S("Consume") }, "Devourer DH, Annihilator. Annihilator hero tree (Voidfall stacks, Void Meteors, 4-5 Collapsing Stars per Void Metamorphosis). Raid single target and Mythic+ AoE. Void Ray and Collapsing Star are long casts: stand still while they run, the macro will not interrupt them. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift or Ctrl = Disrupt, Alt = Sigil of Misery. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Blur", "c"), S("Consume") }, "Devourer DH, Annihilator. Annihilator hero tree (Voidfall stacks, Void Meteors, 4-5 Collapsing Stars per Void Metamorphosis). Raid single target and Mythic+ AoE. Void Ray and Collapsing Star are long casts: stand still while they run, the macro will not interrupt them. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DH_Devourer_Annih (Talents button in /ronin). Keys: Shift or Ctrl = Disrupt, Alt = Sigil of Misery. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Blur", "c"), S("Consume") }, "Devourer DH, Void-Scarred. Void-Scarred hero tree (Hungering Slash, Voidstep, Burning Blades; Voidblade and The Hunt become Pierce the Veil and Predator's Wake inside Void Metamorphosis). Melee build: easier to disrupt than Annihilator, so use it when you can stay on the boss. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift or Ctrl = Disrupt, Alt = Sigil of Misery. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Blur", "c"), S("Consume") }, "Devourer DH, Void-Scarred. Void-Scarred hero tree (Hungering Slash, Voidstep, Burning Blades; Voidblade and The Hunt become Pierce the Veil and Predator's Wake inside Void Metamorphosis). Melee build: easier to disrupt than Annihilator, so use it when you can stay on the boss. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_DH_Dev_VoidScar (Talents button in /ronin). Keys: Shift or Ctrl = Disrupt, Alt = Sigil of Misery. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Reap"), S("Void Ray"), S("Consume") },
    { S("Soul Immolation", "c"), S("Collapsing Star"), S("Consume") },
    { S("Void Metamorphosis", "c"), S("Void Ray"), S("Consume") },
})

Retail.RoninDPS_Ele_Farseer = DPS("RoninDPS_Ele_Farseer", 262, C_SHA, {
    { S("Lava Burst"), S("Elemental Blast"), S("Lightning Bolt") },
    { S("Ancestral Swiftness", "c"), R("/castsequence [nomod,noknown:470057] reset=target/combat Flame Shock, Lightning Bolt, Lightning Bolt, Lightning Bolt"), S("Lightning Bolt") },
    { S("Elemental Blast"), S("Earth Shock"), S("Lightning Bolt") },
    { S("Voltaic Blaze"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Earth Shock"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Stormkeeper", "c"), S("Ascendance", "c"), S("Fire Elemental", "c"), S("Lightning Bolt") },
}, { S("Astral Shift", "c"), S("Lightning Bolt") }, "Elemental Shaman, Farseer. Farseer hero tree (Ancestral Swiftness calls your Ancestors). Raid build: Flame Shock kept up, Lava Burst and Elemental Blast before Lightning Bolt. AoE: Earthquake at your cursor and Chain Lightning. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Healing Surge, Ctrl = Wind Shear, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,noknown:470057] reset=target/combat Flame Shock, Lava Burst, Lava Burst"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Elemental Blast"), S("Earth Shock"), S("Lightning Bolt") },
    { S("Voltaic Blaze"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Lightning Bolt") },
    { S("Ascendance", "c"), S("Lava Burst"), S("Lightning Bolt") },
})

Retail.RoninDPS_Ele_Farseer_AoE = DPS("RoninDPS_Ele_Farseer_AoE", 262, C_SHA, {
    { S("Voltaic Blaze"), R("/cast [nochanneling,@cursor]Earthquake"), S("Chain Lightning") },
    { S("Ancestral Swiftness", "c"), S("Lava Burst"), S("Chain Lightning") },
    { R("/castsequence [nomod,noknown:470057] reset=target/combat Flame Shock, Chain Lightning, Chain Lightning, Chain Lightning"), S("Lava Burst"), S("Chain Lightning") },
    { R("/cast [nochanneling,@cursor]Earthquake"), S("Lava Burst"), S("Chain Lightning") },
    { S("Elemental Blast"), S("Chain Lightning") },
    { S("Stormkeeper", "c"), S("Ascendance", "c"), S("Fire Elemental", "c"), S("Chain Lightning") },
}, { S("Astral Shift", "c"), S("Chain Lightning") }, "Elemental Shaman, Farseer. Farseer hero tree (Ancestral Swiftness calls your Ancestors). Raid build: Flame Shock kept up, Lava Burst and Elemental Blast before Lightning Bolt. AoE: Earthquake at your cursor and Chain Lightning. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Ele_Farseer (Talents button in /ronin). Keys: Shift = Healing Surge, Ctrl = Wind Shear, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,noknown:470057] reset=target/combat Flame Shock, Chain Lightning, Chain Lightning, Chain Lightning, Chain Lightning"), S("Chain Lightning") },
    { S("Earthquake", "p"), S("Chain Lightning") },
    { S("Voltaic Blaze"), S("Lava Burst"), S("Chain Lightning") },
    { S("Lava Burst"), S("Chain Lightning") },
    { S("Ascendance", "c"), S("Lava Burst"), S("Chain Lightning") },
})

Retail.RoninDPS_Ele_Stormbringer = DPS("RoninDPS_Ele_Stormbringer", 262, C_SHA, {
    { S("Lava Burst"), S("Elemental Blast"), S("Lightning Bolt") },
    { S("Voltaic Blaze"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Elemental Blast"), S("Earth Shock"), S("Lightning Bolt") },
    { R("/castsequence [nomod,noknown:470057] reset=target/combat Flame Shock, Lightning Bolt, Lightning Bolt, Lightning Bolt"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Earth Shock"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Stormkeeper", "c"), S("Ascendance", "c"), S("Fire Elemental", "c"), S("Lightning Bolt") },
}, { S("Astral Shift", "c"), S("Lightning Bolt") }, "Elemental Shaman, Stormbringer. Stormbringer hero tree (Tempest replaces Lightning Bolt when it is ready). Mythic+ build: Voltaic Blaze for Flame Shock. AoE: Earthquake at your cursor and Chain Lightning. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Healing Surge, Ctrl = Wind Shear, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,noknown:470057] reset=target/combat Flame Shock, Lava Burst, Lava Burst"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Elemental Blast"), S("Earth Shock"), S("Lightning Bolt") },
    { S("Voltaic Blaze"), S("Lava Burst"), S("Lightning Bolt") },
    { S("Lightning Bolt") },
    { S("Ascendance", "c"), S("Lava Burst"), S("Lightning Bolt") },
})

Retail.RoninDPS_Ele_Storm_AoE = DPS("RoninDPS_Ele_Storm_AoE", 262, C_SHA, {
    { S("Voltaic Blaze"), R("/cast [nochanneling,@cursor]Earthquake"), S("Chain Lightning") },
    { S("Lava Burst"), S("Voltaic Blaze"), S("Chain Lightning") },
    { R("/castsequence [nomod,noknown:470057] reset=target/combat Flame Shock, Chain Lightning, Chain Lightning, Chain Lightning"), S("Lava Burst"), S("Chain Lightning") },
    { R("/cast [nochanneling,@cursor]Earthquake"), S("Lava Burst"), S("Chain Lightning") },
    { S("Elemental Blast"), S("Chain Lightning") },
    { S("Stormkeeper", "c"), S("Ascendance", "c"), S("Fire Elemental", "c"), S("Chain Lightning") },
}, { S("Astral Shift", "c"), S("Chain Lightning") }, "Elemental Shaman, Stormbringer. Stormbringer hero tree (Tempest replaces Lightning Bolt when it is ready). Mythic+ build: Voltaic Blaze for Flame Shock. AoE: Earthquake at your cursor and Chain Lightning. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Ele_Stormbringer (Talents button in /ronin). Keys: Shift = Healing Surge, Ctrl = Wind Shear, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,noknown:470057] reset=target/combat Flame Shock, Chain Lightning, Chain Lightning, Chain Lightning, Chain Lightning"), S("Chain Lightning") },
    { S("Earthquake", "p"), S("Chain Lightning") },
    { S("Voltaic Blaze"), S("Lava Burst"), S("Chain Lightning") },
    { S("Lava Burst"), S("Chain Lightning") },
    { S("Ascendance", "c"), S("Lava Burst"), S("Chain Lightning") },
})

Retail.RoninDPS_Enh_Stormbringer = DPS("RoninDPS_Enh_Stormbringer", 263, C_SHA, {
    { S("Voltaic Blaze"), S("Crash Lightning"), S("Stormstrike") },
    { S("Stormstrike"), S("Lava Lash"), S("Crash Lightning") },
    { S("Lightning Bolt"), S("Stormstrike") },
    { S("Lava Lash"), S("Stormstrike"), S("Voltaic Blaze") },
    { S("Stormstrike"), S("Crash Lightning"), S("Lava Lash") },
    { S("Doom Winds", "c"), S("Ascendance", "c"), S("Stormstrike") },
}, { S("Astral Shift", "c"), S("Lava Lash") }, "Enhancement Shaman, Stormbringer. Stormbringer hero tree (Tempest). Stormstrike, Lava Lash and Crash Lightning on cooldown build Maelstrom Weapon; the spender (Lightning Bolt / Tempest, AoE: Chain Lightning) comes about every 7th press so the stacks can build up first. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Healing Surge, Ctrl = Wind Shear, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Astral Shift", "c"), S("Crash Lightning") }, "Enhancement Shaman, Stormbringer. Stormbringer hero tree (Tempest). Stormstrike, Lava Lash and Crash Lightning on cooldown build Maelstrom Weapon; the spender (Lightning Bolt / Tempest, AoE: Chain Lightning) comes about every 7th press so the stacks can build up first. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Enh_Stormbringer (Talents button in /ronin). Keys: Shift = Healing Surge, Ctrl = Wind Shear, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Astral Shift", "c"), S("Lava Lash") }, "Enhancement Shaman, Totemic. Totemic hero tree (Surging Totem at your feet, Primordial Storm). Lava Lash, Stormstrike and Crash Lightning on cooldown build Maelstrom Weapon; Primordial Storm / Lightning Bolt (AoE: Chain Lightning) come about every 7th press so the stacks can build up first. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Healing Surge, Ctrl = Wind Shear, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Astral Shift", "c"), S("Crash Lightning") }, "Enhancement Shaman, Totemic. Totemic hero tree (Surging Totem at your feet, Primordial Storm). Lava Lash, Stormstrike and Crash Lightning on cooldown build Maelstrom Weapon; Primordial Storm / Lightning Bolt (AoE: Chain Lightning) come about every 7th press so the stacks can build up first. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Enh_Totemic (Talents button in /ronin). Keys: Shift = Healing Surge, Ctrl = Wind Shear, Alt = Capacitor Totem. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Cobra Shot") }, "Beast Mastery Hunter, Pack Leader. Pack Leader hero tree (Howl of the Pack Leader beasts from Kill Command). Barbed Shot and Kill Command never sit on 2 charges, Cobra Shot fills. AoE: Wild Thrash keeps Beast Cleave up. Calls / revives your pet by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Ctrl = Counter Shot, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Cobra Shot") }, "Beast Mastery Hunter, Pack Leader. Pack Leader hero tree (Howl of the Pack Leader beasts from Kill Command). Barbed Shot and Kill Command never sit on 2 charges, Cobra Shot fills. AoE: Wild Thrash keeps Beast Cleave up. Calls / revives your pet by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_BM_PackLeader (Talents button in /ronin). Keys: Shift = Exhilaration, Ctrl = Counter Shot, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Cobra Shot") }, "Beast Mastery Hunter, Dark Ranger. Dark Ranger hero tree (Black Arrow, Withering Fire after Bestial Wrath, Wailing Arrow). AoE: Wild Thrash keeps Beast Cleave up. Calls / revives your pet by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Ctrl = Counter Shot, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Cobra Shot") }, "Beast Mastery Hunter, Dark Ranger. Dark Ranger hero tree (Black Arrow, Withering Fire after Bestial Wrath, Wailing Arrow). AoE: Wild Thrash keeps Beast Cleave up. Calls / revives your pet by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_BM_DarkRanger (Talents button in /ronin). Keys: Shift = Exhilaration, Ctrl = Counter Shot, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Steady Shot") }, "Marksmanship Hunter, Dark Ranger. Dark Ranger hero tree (Black Arrow, Wailing Arrow during Trueshot). Aimed Shot and Rapid Fire on cooldown, Arcane Shot (AoE: Multi-Shot for Trick Shots) spends Precise Shots, Steady Shot fills. Volley at your cursor. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Ctrl = Counter Shot, Alt = Binding Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Steady Shot") }, "Marksmanship Hunter, Dark Ranger. Dark Ranger hero tree (Black Arrow, Wailing Arrow during Trueshot). Aimed Shot and Rapid Fire on cooldown, Arcane Shot (AoE: Multi-Shot for Trick Shots) spends Precise Shots, Steady Shot fills. Volley at your cursor. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_MM_DarkRanger (Talents button in /ronin). Keys: Shift = Exhilaration, Ctrl = Counter Shot, Alt = Binding Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Steady Shot") }, "Marksmanship Hunter, Sentinel. Sentinel hero tree (Sentinel's Mark, Lunar Storm, Moonlight Chakram). Aimed Shot and Rapid Fire on cooldown, Arcane Shot (AoE: Multi-Shot for Trick Shots) spends Precise Shots, Steady Shot fills. Volley at your cursor. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Ctrl = Counter Shot, Alt = Binding Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Steady Shot") }, "Marksmanship Hunter, Sentinel. Sentinel hero tree (Sentinel's Mark, Lunar Storm, Moonlight Chakram). Aimed Shot and Rapid Fire on cooldown, Arcane Shot (AoE: Multi-Shot for Trick Shots) spends Precise Shots, Steady Shot fills. Volley at your cursor. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_MM_Sentinel (Talents button in /ronin). Keys: Shift = Exhilaration, Ctrl = Counter Shot, Alt = Binding Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Raptor Strike") }, "Survival Hunter, Pack Leader. Pack Leader hero tree. Melee: Kill Command builds Tip of the Spear, Raptor Strike (AoE: Raptor Swipe) spends it, Wildfire Bomb and Boomstick on cooldown, Takedown as the burst. Calls / revives your pet by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Ctrl = Muzzle, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Raptor Swipe") }, "Survival Hunter, Pack Leader. Pack Leader hero tree. Melee: Kill Command builds Tip of the Spear, Raptor Strike (AoE: Raptor Swipe) spends it, Wildfire Bomb and Boomstick on cooldown, Takedown as the burst. Calls / revives your pet by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_SV_PackLeader (Talents button in /ronin). Keys: Shift = Exhilaration, Ctrl = Muzzle, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Raptor Strike") }, "Survival Hunter, Sentinel. Sentinel hero tree (Sentinel's Mark, Moonlight Chakram). Melee: Kill Command builds Tip of the Spear, Raptor Strike (AoE: Raptor Swipe) spends it, Wildfire Bomb and Boomstick on cooldown, Takedown as the burst. Calls / revives your pet by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Exhilaration, Ctrl = Muzzle, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Survival of the Fittest", "c"), S("Raptor Swipe") }, "Survival Hunter, Sentinel. Sentinel hero tree (Sentinel's Mark, Moonlight Chakram). Melee: Kill Command builds Tip of the Spear, Raptor Strike (AoE: Raptor Swipe) spends it, Wildfire Bomb and Boomstick on cooldown, Takedown as the burst. Calls / revives your pet by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_SV_Sentinel (Talents button in /ronin). Keys: Shift = Exhilaration, Ctrl = Muzzle, Alt = Intimidation. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Kill Command"), S("Wildfire Bomb"), S("Raptor Swipe") },
    { S("Raptor Swipe"), S("Raptor Strike"), S("Kill Command") },
    { S("Takedown", "c"), S("Wildfire Bomb"), S("Raptor Swipe") },
})

Retail.RoninDPS_Paladin_Ret_Herald = DPS("RoninDPS_Paladin_Ret_Herald", 70, C_PAL, {
    { S("Execution Sentence"), S("Wake of Ashes"), S("Divine Toll", "c"), S("Blade of Justice") },
    { S("Hammer of Wrath"), S("Blade of Justice"), S("Final Verdict") },
    { S("Final Verdict"), S("Judgment"), S("Blade of Justice") },
    { S("Hammer of Wrath"), S("Judgment"), S("Blade of Justice"), S("Final Verdict") },
    { S("Final Verdict"), S("Templar Strike"), S("Crusader Strike") },
    { S("Avenging Wrath", "c"), S("Wake of Ashes"), S("Execution Sentence"), S("Blade of Justice") },
}, { S("Divine Protection", "c"), S("Blade of Justice") }, "Retribution Paladin, Herald of the Sun. Raid and Mythic+: Herald of the Sun (Dawnlight, Execution Sentence, Divine Storm for AoE). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Word of Glory, Ctrl = Rebuke, Alt = Hammer of Justice. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Crusader Strike"), S("Judgment"), S("Hammer of Wrath") },
    { S("Blade of Justice"), S("Templar Strike"), S("Judgment") },
    { S("Final Verdict"), S("Wake of Ashes"), S("Avenging Wrath", "c"), S("Blade of Justice") },
})

Retail.RoninDPS_Pal_Ret_Herald_AoE = DPS("RoninDPS_Pal_Ret_Herald_AoE", 70, C_PAL, {
    { S("Execution Sentence"), S("Wake of Ashes"), S("Divine Toll", "c"), S("Blade of Justice") },
    { S("Hammer of Wrath"), S("Divine Storm"), S("Blade of Justice") },
    { S("Divine Storm"), S("Judgment"), S("Blade of Justice") },
    { S("Hammer of Wrath"), S("Judgment"), S("Blade of Justice"), S("Divine Storm") },
    { S("Divine Storm"), S("Templar Strike"), S("Crusader Strike") },
    { S("Avenging Wrath", "c"), S("Wake of Ashes"), S("Execution Sentence"), S("Blade of Justice") },
}, { S("Divine Protection", "c"), S("Blade of Justice") }, "Retribution Paladin, Herald of the Sun. Raid and Mythic+: Herald of the Sun (Dawnlight, Execution Sentence, Divine Storm for AoE). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Paladin_Ret_Herald (Talents button in /ronin). Keys: Shift = Word of Glory, Ctrl = Rebuke, Alt = Hammer of Justice. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Divine Storm"), S("Judgment"), S("Hammer of Wrath"), S("Blade of Justice") },
    { S("Blade of Justice"), S("Crusader Strike"), S("Judgment") },
    { S("Wake of Ashes"), S("Avenging Wrath", "c"), S("Divine Storm"), S("Blade of Justice") },
})

Retail.RoninDPS_Paladin_Ret_Templar = DPS("RoninDPS_Paladin_Ret_Templar", 70, C_PAL, {
    { S("Hammer of Light"), S("Wake of Ashes"), S("Divine Toll", "c"), S("Blade of Justice") },
    { S("Execution Sentence"), S("Hammer of Wrath"), S("Final Verdict"), S("Blade of Justice") },
    { S("Final Verdict"), S("Judgment"), S("Blade of Justice") },
    { S("Hammer of Wrath"), S("Judgment"), S("Blade of Justice"), S("Final Verdict") },
    { S("Final Verdict"), S("Templar Slash"), S("Templar Strike"), S("Blade of Justice") },
    { S("Avenging Wrath", "c"), S("Hammer of Light"), S("Wake of Ashes"), S("Blade of Justice") },
}, { S("Divine Protection", "c"), S("Blade of Justice") }, "Retribution Paladin, Templar. Delve: Templar (Hammer of Light, Templar Strikes, Final Verdict / Divine Storm). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Word of Glory, Ctrl = Rebuke, Alt = Hammer of Justice. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Crusader Strike"), S("Judgment"), S("Hammer of Wrath") },
    { S("Blade of Justice"), S("Templar Strike"), S("Judgment") },
    { S("Final Verdict"), S("Wake of Ashes"), S("Avenging Wrath", "c"), S("Blade of Justice") },
})

Retail.RoninDPS_Pal_Ret_Templar_AoE = DPS("RoninDPS_Pal_Ret_Templar_AoE", 70, C_PAL, {
    { S("Hammer of Light"), S("Wake of Ashes"), S("Divine Toll", "c"), S("Blade of Justice") },
    { S("Execution Sentence"), S("Hammer of Wrath"), S("Divine Storm"), S("Blade of Justice") },
    { S("Divine Storm"), S("Judgment"), S("Blade of Justice") },
    { S("Hammer of Wrath"), S("Judgment"), S("Blade of Justice"), S("Divine Storm") },
    { S("Divine Storm"), S("Templar Slash"), S("Templar Strike"), S("Blade of Justice") },
    { S("Avenging Wrath", "c"), S("Hammer of Light"), S("Wake of Ashes"), S("Blade of Justice") },
}, { S("Divine Protection", "c"), S("Blade of Justice") }, "Retribution Paladin, Templar. Delve: Templar (Hammer of Light, Templar Strikes, Final Verdict / Divine Storm). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Paladin_Ret_Templar (Talents button in /ronin). Keys: Shift = Word of Glory, Ctrl = Rebuke, Alt = Hammer of Justice. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Enraged Regeneration", "c"), S("Raging Blow") }, "Fury Warrior, Slayer. Raid: Slayer (Bladestorm, Whirlwind, Recklessness with Avatar). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Impending Victory, Ctrl = Pummel, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Enraged Regeneration", "c"), S("Whirlwind") }, "Fury Warrior, Slayer. Raid: Slayer (Bladestorm, Whirlwind, Recklessness with Avatar). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Fury_Slayer (Talents button in /ronin). Keys: Shift = Impending Victory, Ctrl = Pummel, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Rallying Cry", "c"), S("Raging Blow") }, "Fury Warrior, Mountain Thane. Mythic+ and Delve: Mountain Thane (Thunder Blast, Thunder Clap, Recklessness with Avatar). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Impending Victory, Ctrl = Pummel, Alt = Shockwave. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Rallying Cry", "c"), S("Whirlwind") }, "Fury Warrior, Mountain Thane. Mythic+ and Delve: Mountain Thane (Thunder Blast, Thunder Clap, Recklessness with Avatar). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Fury_Thane (Talents button in /ronin). Keys: Shift = Impending Victory, Ctrl = Pummel, Alt = Shockwave. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Die by the Sword", "c"), S("Slam") }, "Arms Warrior, Slayer. Raid single target and Mythic+/Delve: Slayer (Overpower, Reap the Storm, Sweeping Strikes, Bladestorm). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Impending Victory, Ctrl = Pummel, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Die by the Sword", "c"), S("Slam") }, "Arms Warrior, Slayer. Raid single target and Mythic+/Delve: Slayer (Overpower, Reap the Storm, Sweeping Strikes, Bladestorm). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Arms_Slayer (Talents button in /ronin). Keys: Shift = Impending Victory, Ctrl = Pummel, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Die by the Sword", "c"), S("Slam") }, "Arms Warrior, Colossus. Raid multi target: Colossus (Cleave, Demolish, Colossus Smash). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Impending Victory, Ctrl = Pummel, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Die by the Sword", "c"), S("Slam") }, "Arms Warrior, Colossus. Raid multi target: Colossus (Cleave, Demolish, Colossus Smash). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Arms_Colossus (Talents button in /ronin). Keys: Shift = Impending Victory, Ctrl = Pummel, Alt = Storm Bolt. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Whirlwind"), S("Mortal Strike"), S("Overpower") },
    { S("Sweeping Strikes", "c"), S("Cleave"), S("Slam") },
    { S("Avatar", "c"), S("Bladestorm", "c"), S("Thunder Clap"), S("Whirlwind"), S("Slam") },
})

Retail.RoninDPS_Monk_WW_Conduit = DPS("RoninDPS_Monk_WW_Conduit", 269, C_MONK, {
    { S("Whirling Dragon Punch"), S("Celestial Conduit", "c"), S("Tiger Palm") },
    { S("Fists of Fury"), S("Rising Sun Kick"), S("Rushing Wind Kick"), S("Strike of the Windlord") },
    { S("Rising Sun Kick"), S("Blackout Kick"), S("Tiger Palm") },
    { R("/castsequence [nochanneling] reset=3 Tiger Palm, Blackout Kick, Spinning Crane Kick"), S("Blackout Kick") },
    { S("Touch of Death", "c"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Invoke Xuen, the White Tiger", "c"), S("Zenith", "c"), S("Tiger Palm") },
}, { S("Touch of Karma", "c"), S("Tiger Palm") }, "Windwalker Monk, Conduit of the Celestials. Mythic+, Raid and Delve: Conduit of the Celestials (Celestial Conduit after Strike of the Windlord, Zenith with Invoke Xuen). Single target macro; packs: use the AoE macro (Spinning Crane Kick as the main spender). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Vivify, Ctrl = Spear Hand Strike, Alt = Leg Sweep. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Rising Sun Kick"), S("Tiger Palm"), S("Blackout Kick") },
    { S("Fists of Fury"), S("Strike of the Windlord"), S("Rising Sun Kick"), S("Tiger Palm") },
    { S("Touch of Death"), S("Whirling Dragon Punch"), S("Tiger Palm") },
})

Retail.RoninDPS_Monk_WW_Cond_AoE = DPS("RoninDPS_Monk_WW_Cond_AoE", 269, C_MONK, {
    { S("Fists of Fury"), S("Whirling Dragon Punch"), S("Strike of the Windlord"), S("Tiger Palm") },
    { S("Rushing Wind Kick"), S("Spinning Crane Kick") },
    { R("/castsequence [nochanneling] reset=3 Tiger Palm, Spinning Crane Kick"), S("Rising Sun Kick"), S("Tiger Palm") },
    { S("Rising Sun Kick"), S("Spinning Crane Kick"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Celestial Conduit"), S("Touch of Death"), S("Tiger Palm") },
    { S("Invoke Xuen, the White Tiger", "c"), S("Zenith", "c"), S("Tiger Palm") },
}, { S("Touch of Karma", "c"), S("Tiger Palm") }, "Windwalker Monk, Conduit of the Celestials. Mythic+, Raid and Delve: Conduit of the Celestials (Celestial Conduit after Strike of the Windlord, Zenith with Invoke Xuen). Single target macro; packs: use the AoE macro (Spinning Crane Kick as the main spender). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Monk_WW_Conduit (Talents button in /ronin). Keys: Shift = Vivify, Ctrl = Spear Hand Strike, Alt = Leg Sweep. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Fists of Fury"), S("Spinning Crane Kick"), S("Tiger Palm") },
    { S("Strike of the Windlord"), S("Rising Sun Kick"), S("Spinning Crane Kick"), S("Tiger Palm") },
    { S("Whirling Dragon Punch"), S("Touch of Death"), S("Spinning Crane Kick"), S("Tiger Palm") },
})

Retail.RoninDPS_Monk_WW_ShadoPan = DPS("RoninDPS_Monk_WW_ShadoPan", 269, C_MONK, {
    { S("Whirling Dragon Punch"), S("Strike of the Windlord"), S("Tiger Palm") },
    { S("Fists of Fury"), S("Rising Sun Kick"), S("Rushing Wind Kick") },
    { S("Rising Sun Kick"), S("Blackout Kick"), S("Tiger Palm") },
    { R("/castsequence [nochanneling] reset=3 Tiger Palm, Blackout Kick, Spinning Crane Kick"), S("Blackout Kick") },
    { S("Touch of Death", "c"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Zenith", "c"), S("Touch of Death", "c"), S("Tiger Palm") },
}, { S("Touch of Karma", "c"), S("Tiger Palm") }, "Windwalker Monk, Shado-Pan. Raid: Shado-Pan (Flurry Strikes, Zenith). Single target macro; packs: use the AoE macro (Whirling Dragon Punch and Strike of the Windlord first, Spinning Crane Kick as the main spender). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Vivify, Ctrl = Spear Hand Strike, Alt = Leg Sweep. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Rising Sun Kick"), S("Tiger Palm"), S("Blackout Kick") },
    { S("Fists of Fury"), S("Strike of the Windlord"), S("Rising Sun Kick"), S("Tiger Palm") },
    { S("Touch of Death"), S("Whirling Dragon Punch"), S("Tiger Palm") },
})

Retail.RoninDPS_Monk_WW_SPan_AoE = DPS("RoninDPS_Monk_WW_SPan_AoE", 269, C_MONK, {
    { S("Whirling Dragon Punch"), S("Strike of the Windlord"), S("Fists of Fury"), S("Tiger Palm") },
    { S("Rushing Wind Kick"), S("Spinning Crane Kick") },
    { R("/castsequence [nochanneling] reset=3 Tiger Palm, Spinning Crane Kick"), S("Rising Sun Kick"), S("Tiger Palm") },
    { S("Rising Sun Kick"), S("Spinning Crane Kick"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Touch of Death", "c"), S("Spinning Crane Kick"), S("Tiger Palm") },
    { S("Zenith", "c"), S("Spinning Crane Kick"), S("Tiger Palm") },
}, { S("Touch of Karma", "c"), S("Tiger Palm") }, "Windwalker Monk, Shado-Pan. Raid: Shado-Pan (Flurry Strikes, Zenith). Single target macro; packs: use the AoE macro (Whirling Dragon Punch and Strike of the Windlord first, Spinning Crane Kick as the main spender). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Monk_WW_ShadoPan (Talents button in /ronin). Keys: Shift = Vivify, Ctrl = Spear Hand Strike, Alt = Leg Sweep. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Fists of Fury"), S("Spinning Crane Kick"), S("Tiger Palm") },
    { S("Strike of the Windlord"), S("Rising Sun Kick"), S("Spinning Crane Kick"), S("Tiger Palm") },
    { S("Whirling Dragon Punch"), S("Touch of Death"), S("Spinning Crane Kick"), S("Tiger Palm") },
})

Retail.RoninDPS_Feral_Wildstalker = DPS("RoninDPS_Feral_Wildstalker", 103, C_FERAL, {
    { S("Tiger's Fury", "c"), R("/castsequence [nomod] reset=target/combat Rake, Shred, Shred, Shred") },
    { S("Feral Frenzy", "c"), S("Frantic Frenzy", "c"), S("Shred") },
    { R("/castsequence reset=6 Shred, Shred, Shred, Rip"), S("Ferocious Bite"), S("Shred") },
    { S("Ferocious Bite"), S("Shred") },
    { S("Chomp"), S("Shred") },
    { S("Incarnation: Avatar of Ashamane", "c"), S("Berserk", "c"), R("/cast [combat,known:391528]Convoke the Spirits"), S("Tiger's Fury", "c"), S("Shred") },
}, { S("Barkskin", "c"), S("Shred") }, "Feral Druid, Wildstalker. Raid: Wildstalker (Unseen Predator, Patient Custodian). Mythic+: Wildstalker AoE (Rampant Ferocity, Hunger for Battle). The macro shifts into Cat Form by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Regrowth, Ctrl = Skull Bash, Alt = Ursol's Vortex. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=target/combat Rake, Shred, Shred, Shred, Shred"), S("Shred") },
    { R("/castsequence reset=8 Shred, Shred, Shred, Rip, Shred, Shred, Shred, Ferocious Bite"), S("Shred") },
    { S("Tiger's Fury", "c"), S("Berserk", "c"), S("Shred") },
})

Retail.RoninDPS_Feral_Wild_AoE = DPS("RoninDPS_Feral_Wild_AoE", 103, C_FERAL, {
    { S("Tiger's Fury", "c"), S("Primal Wrath"), S("Swipe") },
    { R("/castsequence [nomod] reset=target/combat Rake, Swipe, Swipe"), S("Swipe") },
    { R("/castsequence reset=6 Swipe, Swipe, Primal Wrath"), S("Ferocious Bite"), S("Swipe") },
    { S("Ferocious Bite"), S("Swipe") },
    { S("Chomp"), S("Swipe") },
    { S("Incarnation: Avatar of Ashamane", "c"), S("Berserk", "c"), R("/cast [combat,known:391528]Convoke the Spirits"), S("Frantic Frenzy", "c"), S("Swipe") },
}, { S("Barkskin", "c"), S("Swipe") }, "Feral Druid, Wildstalker. Raid: Wildstalker (Unseen Predator, Patient Custodian). Mythic+: Wildstalker AoE (Rampant Ferocity, Hunger for Battle). The macro shifts into Cat Form by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Feral_Wildstalker (Talents button in /ronin). Keys: Shift = Regrowth, Ctrl = Skull Bash, Alt = Ursol's Vortex. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=target/combat Rake, Swipe, Swipe, Swipe, Swipe, Swipe"), S("Swipe") },
    { R("/castsequence reset=8 Swipe, Swipe, Swipe, Primal Wrath"), S("Swipe") },
    { S("Tiger's Fury", "c"), S("Berserk", "c"), S("Swipe") },
})

Retail.RoninDPS_Feral_Claw = DPS("RoninDPS_Feral_Claw", 103, C_FERAL, {
    { S("Tiger's Fury", "c"), R("/castsequence [nomod] reset=target/combat Rake, Shred, Shred, Shred, Shred") },
    { S("Feral Frenzy", "c"), S("Frantic Frenzy", "c"), S("Shred") },
    { R("/castsequence reset=6 Shred, Shred, Shred, Rip"), S("Ferocious Bite"), S("Shred") },
    { S("Ferocious Bite"), S("Shred") },
    { R("/castsequence [nomod] reset=target/combat Rake, Shred, Shred, Shred, Shred") },
    { S("Incarnation: Avatar of Ashamane", "c"), S("Berserk", "c"), R("/cast [combat,known:391528]Convoke the Spirits"), S("Tiger's Fury", "c"), S("Shred") },
}, { S("Barkskin", "c"), S("Shred") }, "Feral Druid, Druid of the Claw. Mythic+ and Raid: Druid of the Claw (Ravage replaces Ferocious Bite when it procs, Frantic Frenzy, Primal Wrath on packs). The macro shifts into Cat Form by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Regrowth, Ctrl = Skull Bash, Alt = Ursol's Vortex. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=target/combat Rake, Shred, Shred, Shred, Shred"), S("Shred") },
    { R("/castsequence reset=8 Shred, Shred, Shred, Rip, Shred, Shred, Shred, Ferocious Bite"), S("Shred") },
    { S("Tiger's Fury", "c"), S("Berserk", "c"), S("Shred") },
})

Retail.RoninDPS_Feral_Claw_AoE = DPS("RoninDPS_Feral_Claw_AoE", 103, C_FERAL, {
    { S("Tiger's Fury", "c"), S("Primal Wrath"), S("Swipe") },
    { R("/castsequence [nomod] reset=target/combat Rake, Swipe, Swipe"), S("Swipe") },
    { R("/castsequence reset=6 Swipe, Swipe, Primal Wrath"), S("Ferocious Bite"), S("Swipe") },
    { S("Ferocious Bite"), S("Swipe") },
    { S("Primal Wrath"), S("Swipe") },
    { S("Incarnation: Avatar of Ashamane", "c"), S("Berserk", "c"), R("/cast [combat,known:391528]Convoke the Spirits"), S("Frantic Frenzy", "c"), S("Swipe") },
}, { S("Barkskin", "c"), S("Swipe") }, "Feral Druid, Druid of the Claw. Mythic+ and Raid: Druid of the Claw (Ravage replaces Ferocious Bite when it procs, Frantic Frenzy, Primal Wrath on packs). The macro shifts into Cat Form by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Feral_Claw (Talents button in /ronin). Keys: Shift = Regrowth, Ctrl = Skull Bash, Alt = Ursol's Vortex. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=target/combat Rake, Swipe, Swipe, Swipe, Swipe, Swipe"), S("Swipe") },
    { R("/castsequence reset=8 Swipe, Swipe, Swipe, Primal Wrath"), S("Swipe") },
    { S("Tiger's Fury", "c"), S("Berserk", "c"), S("Swipe") },
})

Retail.RoninDPS_Balance_Keeper = DPS("RoninDPS_Balance_Keeper", 102, C_BAL, {
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Wrath, Wrath, Wrath, Wrath, Wrath, Wrath, Wrath"), S("Wrath") },
    { S("Force of Nature", "c"), S("Fury of Elune", "c"), S("Starsurge"), S("Wrath") },
    { S("Solar Eclipse"), S("Starsurge"), S("Wrath") },
    { S("Starsurge"), S("Wrath") },
    { S("Solar Eclipse"), S("Wrath") },
    { S("Celestial Alignment", "c"), R("/cast [combat,known:391528]Convoke the Spirits"), S("Wrath") },
}, { S("Barkskin", "c"), S("Wrath") }, "Balance Druid, Keeper of the Grove. Raid single target: Keeper of the Grove (Force of Nature, Fury of Elune, Starsurge). The macro shifts into Moonkin Form by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Regrowth, Ctrl = Solar Beam, Alt = Ursol's Vortex. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Wrath, Wrath, Wrath, Wrath, Wrath, Wrath"), S("Wrath") },
    { S("Solar Eclipse"), S("Lunar Eclipse"), S("Starsurge"), S("Wrath") },
    { S("Celestial Alignment", "c"), S("Starsurge"), S("Wrath") },
})

Retail.RoninDPS_Bal_Keeper_AoE = DPS("RoninDPS_Bal_Keeper_AoE", 102, C_BAL, {
    { R("/castsequence [nomod] reset=target/combat Sunfire, Starfall, Starfall, Starfall, Starfall"), S("Wrath") },
    { S("Force of Nature", "c"), S("Starfall"), S("Wrath") },
    { S("Solar Eclipse"), S("Starfall"), S("Wrath") },
    { R("/castsequence [nomod] reset=target/combat Moonfire, Starfall, Starfall"), S("Wrath") },
    { S("Starfall"), S("Wrath") },
    { S("Celestial Alignment", "c"), R("/cast [combat,known:391528]Convoke the Spirits"), S("Starfall"), S("Starfire") },
}, { S("Barkskin", "c"), S("Starfire") }, "Balance Druid, Keeper of the Grove. Raid single target: Keeper of the Grove (Force of Nature, Fury of Elune, Starsurge). The macro shifts into Moonkin Form by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Balance_Keeper (Talents button in /ronin). Keys: Shift = Regrowth, Ctrl = Solar Beam, Alt = Ursol's Vortex. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Starfire, Starfire, Starfire, Starfire, Starfire, Starfire"), S("Starfire") },
    { S("Solar Eclipse"), S("Lunar Eclipse"), S("Starfall"), S("Starfire") },
    { S("Celestial Alignment", "c"), S("Starfall"), S("Starfire") },
})

Retail.RoninDPS_Balance_Elune = DPS("RoninDPS_Balance_Elune", 102, C_BAL, {
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Starfire, Starfire, Starfire, Starfire, Starfire"), S("Starfire") },
    { S("Fury of Elune", "c"), S("Starsurge"), S("Starfire") },
    { S("Lunar Eclipse"), S("Starsurge"), S("Starfire") },
    { S("Starsurge"), S("Starfire") },
    { S("Lunar Eclipse"), S("Starfire") },
    { S("Incarnation: Chosen of Elune", "c"), R("/cast [combat,known:391528]Convoke the Spirits"), S("Starfire") },
}, { S("Barkskin", "c"), S("Wrath") }, "Balance Druid, Elune's Chosen. Mythic+ and Delve: Elune's Chosen (Lunar Calling, Ascendant Eclipses, Fury of Elune). The macro shifts into Moonkin Form by itself. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Regrowth, Ctrl = Solar Beam, Alt = Ursol's Vortex. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Wrath, Wrath, Wrath, Wrath, Wrath, Wrath"), S("Wrath") },
    { S("Solar Eclipse"), S("Lunar Eclipse"), S("Starsurge"), S("Wrath") },
    { S("Celestial Alignment", "c"), S("Starsurge"), S("Wrath") },
})

Retail.RoninDPS_Bal_Elune_AoE = DPS("RoninDPS_Bal_Elune_AoE", 102, C_BAL, {
    { R("/castsequence [nomod] reset=target/combat Sunfire, Starfall, Starfall, Starfall"), S("Starfire") },
    { S("Fury of Elune", "c"), S("Starfall"), S("Starfire") },
    { S("Lunar Eclipse"), S("Starfall"), S("Starfire") },
    { R("/castsequence [nomod] reset=target/combat Moonfire, Starfire, Starfire, Starfire"), S("Starfire") },
    { S("Starfall"), S("Starfire") },
    { S("Incarnation: Chosen of Elune", "c"), R("/cast [combat,known:391528]Convoke the Spirits"), S("Starfall"), S("Starfire") },
}, { S("Barkskin", "c"), S("Starfire") }, "Balance Druid, Elune's Chosen. Mythic+ and Delve: Elune's Chosen (Lunar Calling, Ascendant Eclipses, Fury of Elune). The macro shifts into Moonkin Form by itself. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Balance_Elune (Talents button in /ronin). Keys: Shift = Regrowth, Ctrl = Solar Beam, Alt = Ursol's Vortex. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Starfire, Starfire, Starfire, Starfire, Starfire, Starfire"), S("Starfire") },
    { S("Solar Eclipse"), S("Lunar Eclipse"), S("Starfall"), S("Starfire") },
    { S("Celestial Alignment", "c"), S("Starfall"), S("Starfire") },
})

Retail.RoninDPS_Rogue_Assa_Fateb = DPS("RoninDPS_Rogue_Assa_Fateb", 259, C_ROG, {
    { R("/castsequence [nomod] reset=target/combat Garrote, Mutilate, Mutilate, Mutilate, Mutilate, Mutilate, Mutilate"), S("Mutilate") },
    { S("Envenom"), S("Mutilate") },
    { R("/castsequence [nomod] reset=target/combat Rupture, Mutilate, Mutilate, Mutilate, Mutilate, Mutilate"), S("Mutilate") },
    { S("Kingsbane"), S("Envenom"), S("Mutilate") },
    { S("Shiv"), S("Mutilate") },
    { S("Envenom"), S("Mutilate") },
    { S("Deathmark", "c"), S("Thistle Tea", "c"), S("Kingsbane"), S("Envenom"), S("Mutilate") },
}, { S("Evasion", "c"), S("Mutilate") }, "Assassination Rogue, Fatebound. Garrote and Rupture kept up, Mutilate builds, Envenom as the finisher, Kingsbane and Shiv on cooldown, Deathmark and Thistle Tea as cooldowns. AoE: Fan of Knives builds, Crimson Tempest spreads the bleed. Stealth openers (Ambush, Vanish for Improved Garrote) and your poisons by hand. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Crimson Vial, Ctrl = Kick, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=target/combat Garrote, Mutilate, Mutilate, Mutilate, Mutilate"), S("Mutilate") },
    { S("Envenom"), S("Mutilate") },
    { R("/castsequence [nomod] reset=target/combat Rupture, Envenom, Envenom"), S("Mutilate") },
    { S("Deathmark", "c"), S("Envenom"), S("Mutilate") },
})

Retail.RoninDPS_Rogue_Assa_FB_AoE = DPS("RoninDPS_Rogue_Assa_FB_AoE", 259, C_ROG, {
    { R("/castsequence [nomod] reset=target/combat Garrote, Fan of Knives, Fan of Knives, Fan of Knives, Fan of Knives, Fan of Knives"), S("Fan of Knives") },
    { S("Crimson Tempest"), S("Fan of Knives") },
    { R("/castsequence [nomod] reset=target/combat Rupture, Envenom, Envenom"), S("Fan of Knives") },
    { S("Kingsbane"), S("Envenom"), S("Fan of Knives") },
    { S("Shiv"), S("Fan of Knives") },
    { R("/castsequence [nomod] reset=target/combat Rupture, Envenom, Envenom"), S("Fan of Knives") },
    { S("Deathmark", "c"), S("Thistle Tea", "c"), S("Kingsbane"), S("Crimson Tempest"), S("Fan of Knives") },
}, { S("Evasion", "c"), S("Fan of Knives") }, "Assassination Rogue, Fatebound. Garrote and Rupture kept up, Mutilate builds, Envenom as the finisher, Kingsbane and Shiv on cooldown, Deathmark and Thistle Tea as cooldowns. AoE: Fan of Knives builds, Crimson Tempest spreads the bleed. Stealth openers (Ambush, Vanish for Improved Garrote) and your poisons by hand. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Rogue_Assa_Fateb (Talents button in /ronin). Keys: Shift = Crimson Vial, Ctrl = Kick, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod] reset=target/combat Garrote, Fan of Knives, Fan of Knives, Fan of Knives, Fan of Knives"), S("Fan of Knives") },
    { S("Crimson Tempest"), S("Fan of Knives") },
    { R("/castsequence [nomod] reset=target/combat Rupture, Envenom"), S("Fan of Knives") },
    { S("Deathmark", "c"), S("Fan of Knives") },
})

Retail.RoninDPS_Rogue_Out_Trickst = DPS("RoninDPS_Rogue_Out_Trickst", 260, C_ROG, {
    { S("Roll the Bones"), S("Between the Eyes"), S("Dispatch"), S("Sinister Strike") },
    { S("Sinister Strike") },
    { S("Blade Rush"), S("Between the Eyes"), S("Dispatch"), S("Sinister Strike") },
    { S("Keep It Rolling"), S("Pistol Shot"), S("Sinister Strike") },
    { S("Dispatch"), S("Sinister Strike") },
    { S("Adrenaline Rush", "c"), S("Killing Spree", "c"), S("Preparation", "c"), S("Between the Eyes"), S("Sinister Strike") },
}, { S("Evasion", "c"), S("Sinister Strike") }, "Outlaw Rogue, Trickster. Roll the Bones and Keep It Rolling, Sinister Strike builds, Between the Eyes and Dispatch (Coup de Grace when it is charged) as finishers, Blade Rush, Pistol Shot on Opportunity, Adrenaline Rush with Killing Spree. AoE: Blade Flurry first. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Crimson Vial, Ctrl = Kick, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Evasion", "c"), S("Sinister Strike") }, "Outlaw Rogue, Trickster. Roll the Bones and Keep It Rolling, Sinister Strike builds, Between the Eyes and Dispatch (Coup de Grace when it is charged) as finishers, Blade Rush, Pistol Shot on Opportunity, Adrenaline Rush with Killing Spree. AoE: Blade Flurry first. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Rogue_Out_Trickst (Talents button in /ronin). Keys: Shift = Crimson Vial, Ctrl = Kick, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Evasion", "c"), S("Backstab") }, "Subtlety Rogue, Trickster. Shadow Dance and Shadow Blades as cooldowns, Shadowstrike in Shadow Dance, Backstab outside, Secret Technique, Eviscerate (Coup de Grace when it is charged) as the finisher. AoE: Shuriken Storm and Black Powder. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Crimson Vial, Ctrl = Kick, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Evasion", "c"), S("Shuriken Storm") }, "Subtlety Rogue, Trickster. Shadow Dance and Shadow Blades as cooldowns, Shadowstrike in Shadow Dance, Backstab outside, Secret Technique, Eviscerate (Coup de Grace when it is charged) as the finisher. AoE: Shuriken Storm and Black Powder. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Rogue_Sub_Trickst (Talents button in /ronin). Keys: Shift = Crimson Vial, Ctrl = Kick, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Evasion", "c"), S("Backstab") }, "Subtlety Rogue, Deathstalker. Deathstalker's Mark from your Stealth opener, Shadow Dance and Shadow Blades, Shadowstrike in Shadow Dance, Secret Technique, Eviscerate as the finisher. AoE: Shuriken Storm and Black Powder. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Crimson Vial, Ctrl = Kick, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Evasion", "c"), S("Shuriken Storm") }, "Subtlety Rogue, Deathstalker. Deathstalker's Mark from your Stealth opener, Shadow Dance and Shadow Blades, Shadowstrike in Shadow Dance, Secret Technique, Eviscerate as the finisher. AoE: Shuriken Storm and Black Powder. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Rogue_Sub_Deathst (Talents button in /ronin). Keys: Shift = Crimson Vial, Ctrl = Kick, Alt = Kidney Shot. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Shadowstrike"), S("Black Powder"), S("Shuriken Storm") },
    { S("Shuriken Storm") },
    { S("Secret Technique"), S("Black Powder"), S("Shuriken Storm") },
    { S("Shadow Dance", "c"), S("Shuriken Storm") },
})

Retail.RoninDPS_Aff_Hellcaller = DPS("RoninDPS_Aff_Hellcaller", 265, C_LOCKA, {
    { S("Haunt"), S("Summon Darkglare", "c"), S("Malevolence", "c"), S("Shadow Bolt") },
    { R("/castsequence [nomod,nochanneling] reset=target/combat Agony, Wither, Shadow Bolt, Shadow Bolt, Shadow Bolt"), S("Shadow Bolt") },
    { S("Unstable Affliction"), S("Malevolence", "c"), S("Malefic Grasp") },
    { S("Unstable Affliction"), S("Drain Soul"), S("Shadow Bolt") },
    { S("Drain Soul"), S("Shadow Bolt") },
    { R("/cast [nopet,nocombat]Summon Felhunter"), S("Summon Darkglare", "c"), S("Malevolence", "c"), S("Haunt"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Affliction Warlock, Hellcaller. Wither replaces Corruption, Malevolence with Summon Darkglare. Hellcaller hero tree; Raid single target Haunt, Unstable Affliction, Malefic Grasp; Mythic+ Seed of Corruption. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,nochanneling] reset=target/combat Agony, Shadow Bolt, Shadow Bolt, Shadow Bolt"), S("Shadow Bolt") },
    { R("/castsequence [nomod,nochanneling] reset=target/combat Wither, Shadow Bolt, Shadow Bolt"), R("/castsequence [nomod,nochanneling] reset=target/combat Corruption, Shadow Bolt, Shadow Bolt") },
    { S("Unstable Affliction"), S("Haunt"), S("Shadow Bolt") },
    { S("Summon Darkglare", "c"), S("Malefic Grasp"), S("Shadow Bolt") },
    { S("Drain Soul"), S("Shadow Bolt") },
})

Retail.RoninDPS_Aff_Hellcaller_AoE = DPS("RoninDPS_Aff_Hellcaller_AoE", 265, C_LOCKA, {
    { S("Haunt"), S("Summon Darkglare", "c"), S("Malevolence", "c"), S("Shadow Bolt") },
    { S("Seed of Corruption"), S("Malevolence", "c"), S("Unstable Affliction"), S("Shadow Bolt") },
    { R("/castsequence [nomod,nochanneling] reset=target/combat Agony, Wither, Shadow Bolt, Shadow Bolt"), S("Shadow Bolt") },
    { S("Seed of Corruption"), S("Unstable Affliction"), S("Shadow Bolt") },
    { S("Shadow Bolt"), S("Drain Soul") },
    { R("/cast [nopet,nocombat]Summon Felhunter"), S("Summon Darkglare", "c"), S("Malevolence", "c"), S("Haunt"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Affliction Warlock, Hellcaller. Wither replaces Corruption, Malevolence with Summon Darkglare. Hellcaller hero tree; Raid single target Haunt, Unstable Affliction, Malefic Grasp; Mythic+ Seed of Corruption. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Aff_Hellcaller (Talents button in /ronin). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,nochanneling] reset=target/combat Agony, Seed of Corruption, Seed of Corruption"), S("Shadow Bolt") },
    { R("/castsequence [nomod,nochanneling,noknown:445465] reset=12/target Corruption, Null, Null"), S("Seed of Corruption"), S("Shadow Bolt") },
    { S("Haunt"), S("Summon Darkglare", "c"), S("Seed of Corruption"), S("Shadow Bolt") },
    { S("Shadow Bolt"), S("Drain Soul") },
})

Retail.RoninDPS_Aff_SoulHarvester = DPS("RoninDPS_Aff_SoulHarvester", 265, C_LOCKA, {
    { S("Haunt"), S("Summon Darkglare", "c"), S("Dark Harvest", "c"), S("Shadow Bolt") },
    { R("/castsequence [nomod,nochanneling] reset=target/combat Agony, Corruption, Drain Soul, Drain Soul"), S("Shadow Bolt") },
    { S("Unstable Affliction"), S("Dark Harvest"), S("Shadow Bolt") },
    { S("Dark Harvest"), S("Unstable Affliction"), S("Drain Soul") },
    { S("Drain Soul"), S("Shadow Bolt") },
    { R("/cast [nopet,nocombat]Summon Felhunter"), S("Summon Darkglare", "c"), S("Dark Harvest", "c"), S("Haunt"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Affliction Warlock, Soul Harvester. Dark Harvest when you are out of shards. Soul Harvester hero tree; Raid single target Haunt, Unstable Affliction; Mythic+ Seed of Corruption. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,nochanneling] reset=target/combat Agony, Drain Soul, Drain Soul, Drain Soul"), S("Shadow Bolt") },
    { R("/castsequence [nomod,nochanneling] reset=target/combat Corruption, Drain Soul, Drain Soul, Drain Soul"), S("Shadow Bolt") },
    { S("Unstable Affliction"), S("Haunt"), S("Shadow Bolt") },
    { S("Summon Darkglare", "c"), S("Malefic Grasp"), S("Shadow Bolt") },
    { S("Drain Soul"), S("Shadow Bolt") },
})

Retail.RoninDPS_Aff_SoulHarv_AoE = DPS("RoninDPS_Aff_SoulHarv_AoE", 265, C_LOCKA, {
    { S("Haunt"), S("Summon Darkglare", "c"), S("Dark Harvest", "c"), S("Shadow Bolt") },
    { S("Seed of Corruption"), S("Dark Harvest"), S("Unstable Affliction"), S("Shadow Bolt") },
    { R("/castsequence [nomod,nochanneling] reset=target/combat Agony, Corruption, Drain Soul, Drain Soul"), S("Shadow Bolt") },
    { S("Seed of Corruption"), S("Unstable Affliction"), S("Shadow Bolt") },
    { S("Shadow Bolt"), S("Drain Soul") },
    { R("/cast [nopet,nocombat]Summon Felhunter"), S("Summon Darkglare", "c"), S("Dark Harvest", "c"), S("Haunt"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Affliction Warlock, Soul Harvester. Dark Harvest when you are out of shards. Soul Harvester hero tree; Raid single target Haunt, Unstable Affliction; Mythic+ Seed of Corruption. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Aff_SoulHarvester (Talents button in /ronin). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,nochanneling] reset=target/combat Agony, Seed of Corruption, Seed of Corruption"), S("Shadow Bolt") },
    { R("/castsequence [nomod,nochanneling,noknown:445465] reset=12/target Corruption, Null, Null"), S("Seed of Corruption"), S("Shadow Bolt") },
    { S("Haunt"), S("Summon Darkglare", "c"), S("Seed of Corruption"), S("Shadow Bolt") },
    { S("Shadow Bolt"), S("Drain Soul") },
})

Retail.RoninDPS_Demo_Diabolist = DPS("RoninDPS_Demo_Diabolist", 266, C_DEMO, {
    { S("Call Dreadstalkers"), S("Power Siphon"), S("Shadow Bolt") },
    { S("Hand of Gul'dan"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Demonbolt"), S("Hand of Gul'dan"), S("Shadow Bolt") },
    { S("Grimoire: Fel Ravager", "c"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Grimoire: Imp Lord", "c"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Summon Demonic Tyrant", "c"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Demonology Warlock, Diabolist. Shadow Bolt builds shards, Hand of Gul'dan at 3+, Demonbolt on Demonic Core. Diabolist hero tree, Summon Demonic Tyrant. The macro summons your Felguard. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Shadowfury. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
    { S("Implosion"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Demonology Warlock, Diabolist. Shadow Bolt builds shards, Hand of Gul'dan at 3+, Demonbolt on Demonic Core. Diabolist hero tree, Summon Demonic Tyrant. The macro summons your Felguard. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Demo_Diabolist (Talents button in /ronin). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Shadowfury. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
    { S("Summon Demonic Tyrant", "c"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Demonology Warlock, Soul Harvester. Dreadstalkers, Hand of Gul'dan and Demonbolt, Tyrant on cooldown. Soul Harvester hero tree. The macro summons your Felguard. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Shadowfury. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
    { S("Implosion"), S("Shadow Bolt") },
}, { S("Unending Resolve", "c"), S("Shadow Bolt") }, "Demonology Warlock, Soul Harvester. Dreadstalkers, Hand of Gul'dan and Demonbolt, Tyrant on cooldown. Soul Harvester hero tree. The macro summons your Felguard. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Demo_SoulHarvester (Talents button in /ronin). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Shadowfury. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Call Dreadstalkers"), S("Implosion"), S("Shadow Bolt") },
    { S("Hand of Gul'dan"), S("Implosion"), S("Demonbolt"), S("Shadow Bolt") },
    { S("Summon Demonic Tyrant", "c"), S("Shadow Bolt") },
})

Retail.RoninDPS_Destro_Hellcaller = DPS("RoninDPS_Destro_Hellcaller", 267, C_LOCKD, {
    { S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { R("/castsequence [nomod,nochanneling] reset=target/combat Wither, Incinerate, Incinerate, Incinerate, Incinerate"), S("Incinerate") },
    { S("Shadowburn"), S("Chaos Bolt"), S("Soul Fire"), S("Incinerate") },
    { S("Conflagrate"), S("Soul Fire"), S("Incinerate") },
    { S("Chaos Bolt"), S("Incinerate") },
    { R("/cast [nopet,nocombat]Summon Imp"), S("Summon Infernal", "c"), S("Malevolence", "c"), S("Soul Fire"), S("Incinerate") },
}, { S("Unending Resolve", "c"), S("Incinerate") }, "Destruction Warlock, Hellcaller. Wither, Malevolence on cooldown, Chaos Bolt and Soul Fire. Hellcaller hero tree, Summon Infernal; AoE: Rain of Fire (cast at your cursor), Cataclysm. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,nochanneling] reset=target/combat Wither, Incinerate, Incinerate, Incinerate"), R("/castsequence [nomod,nochanneling] reset=target/combat Immolate, Incinerate, Incinerate, Incinerate") },
    { S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { S("Soul Fire"), S("Chaos Bolt"), S("Incinerate") },
    { S("Summon Infernal", "c"), S("Conflagrate"), S("Incinerate") },
})

Retail.RoninDPS_Destro_Hell_AoE = DPS("RoninDPS_Destro_Hell_AoE", 267, C_LOCKD, {
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { R("/castsequence [nomod,nochanneling] reset=target/combat Wither, Incinerate, Incinerate, Incinerate"), S("Incinerate") },
    { S("Shadowburn"), S("Cataclysm"), S("Conflagrate"), S("Incinerate") },
    { S("Chaos Bolt"), S("Incinerate") },
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Incinerate") },
    { R("/cast [nopet,nocombat]Summon Imp"), S("Summon Infernal", "c"), S("Malevolence", "c"), S("Soul Fire"), S("Incinerate") },
}, { S("Unending Resolve", "c"), S("Incinerate") }, "Destruction Warlock, Hellcaller. Wither, Malevolence on cooldown, Chaos Bolt and Soul Fire. Hellcaller hero tree, Summon Infernal; AoE: Rain of Fire (cast at your cursor), Cataclysm. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Destro_Hellcaller (Talents button in /ronin). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,nochanneling] reset=target/combat Wither, Incinerate, Incinerate, Incinerate"), R("/castsequence [nomod,nochanneling] reset=target/combat Immolate, Incinerate, Incinerate, Incinerate") },
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Incinerate") },
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { S("Incinerate") },
})

Retail.RoninDPS_Destro_Diabolist = DPS("RoninDPS_Destro_Diabolist", 267, C_LOCKD, {
    { S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { R("/castsequence [nomod,nochanneling] reset=target/combat Immolate, Incinerate, Incinerate, Incinerate, Incinerate"), S("Incinerate") },
    { S("Shadowburn"), S("Chaos Bolt"), S("Soul Fire"), S("Incinerate") },
    { S("Conflagrate"), S("Soul Fire"), S("Incinerate") },
    { S("Chaos Bolt"), S("Incinerate") },
    { R("/cast [nopet,nocombat]Summon Imp"), S("Summon Infernal", "c"), S("Ruination"), S("Soul Fire"), S("Incinerate") },
}, { S("Unending Resolve", "c"), S("Incinerate") }, "Destruction Warlock, Diabolist. Immolate, Chaos Bolt for Demonic Art, Ruination with Infernal. Diabolist hero tree; AoE: Rain of Fire (cast at your cursor), Cataclysm. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,nochanneling] reset=target/combat Wither, Incinerate, Incinerate, Incinerate"), R("/castsequence [nomod,nochanneling] reset=target/combat Immolate, Incinerate, Incinerate, Incinerate") },
    { S("Chaos Bolt"), S("Conflagrate"), S("Incinerate") },
    { S("Soul Fire"), S("Chaos Bolt"), S("Incinerate") },
    { S("Summon Infernal", "c"), S("Conflagrate"), S("Incinerate") },
})

Retail.RoninDPS_Destro_Diab_AoE = DPS("RoninDPS_Destro_Diab_AoE", 267, C_LOCKD, {
    { S("Chaos Bolt"), R("/cast [nochanneling,@cursor]Rain of Fire"), S("Conflagrate"), S("Incinerate") },
    { R("/castsequence [nomod,nochanneling] reset=target/combat Immolate, Conflagrate, Conflagrate, Conflagrate"), S("Cataclysm"), S("Incinerate") },
    { S("Shadowburn"), S("Conflagrate"), S("Cataclysm"), S("Incinerate") },
    { S("Chaos Bolt"), S("Incinerate") },
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Incinerate") },
    { R("/cast [nopet,nocombat]Summon Imp"), S("Summon Infernal", "c"), S("Ruination"), S("Soul Fire"), S("Incinerate") },
}, { S("Unending Resolve", "c"), S("Incinerate") }, "Destruction Warlock, Diabolist. Immolate, Chaos Bolt for Demonic Art, Ruination with Infernal. Diabolist hero tree; AoE: Rain of Fire (cast at your cursor), Cataclysm. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Destro_Diabolist (Talents button in /ronin). Keys: Shift = Drain Life, Ctrl = Command Demon, Alt = Mortal Coil. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { R("/castsequence [nomod,nochanneling] reset=target/combat Wither, Incinerate, Incinerate, Incinerate"), R("/castsequence [nomod,nochanneling] reset=target/combat Immolate, Incinerate, Incinerate, Incinerate") },
    { R("/cast [nochanneling,@cursor]Rain of Fire"), S("Incinerate") },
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
}, { S("Mirror Image", "c"), S("Frostbolt") }, "Frost Mage, Spellslinger. Flurry on Brain Freeze, Ice Lance on Fingers of Frost, Glacial Spike, Ray of Frost. Spellslinger hero tree; AoE: Blizzard (cast at your cursor). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Ice Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Frostbolt") }, "Frost Mage, Spellslinger. Flurry on Brain Freeze, Ice Lance on Fingers of Frost, Glacial Spike, Ray of Frost. Spellslinger hero tree; AoE: Blizzard (cast at your cursor). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Frost_Spellslinger (Talents button in /ronin). Keys: Shift = Ice Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Frostfire Bolt"), S("Frostbolt") }, "Frost Mage, Frostfire. Glacial Spike then Comet Storm, Frostfire Bolt as filler. Frostfire hero tree. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Ice Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Frostfire Bolt"), S("Frostbolt") }, "Frost Mage, Frostfire. Glacial Spike then Comet Storm, Frostfire Bolt as filler. Frostfire hero tree. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Frost_Frostfire (Talents button in /ronin). Keys: Shift = Ice Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Fireball") }, "Fire Mage, Frostfire. Combustion with Meteor, Pyroblast on Hot Streak, Frostfire Bolt filler. Frostfire hero tree; AoE: Flamestrike on Hot Streak (cast at your cursor). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Blazing Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Fireball") }, "Fire Mage, Frostfire. Combustion with Meteor, Pyroblast on Hot Streak, Frostfire Bolt filler. Frostfire hero tree; AoE: Flamestrike on Hot Streak (cast at your cursor). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Fire_Frostfire (Talents button in /ronin). Keys: Shift = Blazing Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Fireball") }, "Fire Mage, Sunfury. Combustion summons an Arcane Phoenix, Meteor, Pyroblast on Hot Streak, Scorch kept in your build. Sunfury hero tree; AoE: Flamestrike on Hot Streak (cast at your cursor). Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Blazing Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Fireball") }, "Fire Mage, Sunfury. Combustion summons an Arcane Phoenix, Meteor, Pyroblast on Hot Streak, Scorch kept in your build. Sunfury hero tree; AoE: Flamestrike on Hot Streak (cast at your cursor). AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Fire_Sunfury (Talents button in /ronin). Keys: Shift = Blazing Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Arcane Blast") }, "Arcane Mage, Spellslinger. Touch of the Magi into Arcane Surge, Missiles on Clearcasting, Prismatic Bolt. Spellslinger hero tree. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Prismatic Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Arcane Blast") }, "Arcane Mage, Spellslinger. Touch of the Magi into Arcane Surge, Missiles on Clearcasting, Prismatic Bolt. Spellslinger hero tree. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Arc_Spellslinger (Talents button in /ronin). Keys: Shift = Prismatic Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Arcane Blast") }, "Arcane Mage, Sunfury. Touch of the Magi into Arcane Surge, Missiles on Clearcasting, Arcane Barrage at high Salvo. Sunfury hero tree. Single target macro, use the AoE macro for packs (3+ targets). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Prismatic Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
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
}, { S("Mirror Image", "c"), S("Arcane Blast") }, "Arcane Mage, Sunfury. Touch of the Magi into Arcane Surge, Missiles on Clearcasting, Arcane Barrage at high Salvo. Sunfury hero tree. AoE macro: use it on packs of 3+ targets (Mythic+ trash, Delve packs). Talents: the same build as RoninDPS_Arc_Sunfury (Talents button in /ronin). Keys: Shift = Prismatic Barrier, Ctrl = Counterspell, Alt = Frost Nova. Versions: Mythic+ (cooldowns right at the pull, auto next target), Raid (cooldowns early, keeps your target), Delve (solo: cooldowns early + one defensive), Beginner (one defensive included, cooldowns later), Leveling (basic spells, pick it by hand while you level to 90).", {
    { S("Arcane Orb"), S("Touch of the Magi", "c"), S("Arcane Blast") },
    { S("Arcane Missiles"), S("Arcane Blast") },
    { S("Arcane Blast") },
})

Ronin.RetailDPSSequences = Retail

-- ---------------------------------------------------------------------------
-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission.
