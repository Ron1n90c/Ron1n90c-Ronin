-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- Ronin Heal - Retail (Midnight). Written from scratch in the Ronin tank style:
-- Priority loop, small steps, every step <= 250 characters once compiled.
-- Heal target: the friend under your mouse, otherwise YOU. Shift = emergency heal, Alt = CC.
-- Emergency cooldowns (Revival, Tranquility, Life Cocoon, Ironbark, Lay on Hands, Spirit Link, Healing Tide) are NOT in the loop, use them by hand.
-- A spell you did not talent is simply skipped.
local _, Ronin = ...

local function S(spell, flags) return { spell = spell, flags = flags or "" } end
local function R(line) return { raw = line, spell = "", flags = "" } end
local function CastLine(e)
    if e.raw then return e.raw end
    if e.flags:find("s", 1, true) then
        return "/castsequence [nomod] reset=12/target " .. e.spell .. ", Null, Null"
    end
    local conds = {}
    if e.flags:find("c", 1, true) then conds[#conds + 1] = "combat" end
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
local function BuildMacro(spec, list, raid)
    local lines = {}
    for _, p in ipairs(spec.pre or {}) do
        if raid and p:find("^/targetenemy") then p = "/targetenemy [noexists]" end   -- Raid keeps your target
        lines[#lines + 1] = p
    end
    lines[#lines + 1] = "@KEYS"   -- 5.5: the key line comes from tools/retail_keys.py, by specialization
    for _, e in ipairs(list) do lines[#lines + 1] = CastLine(e) end
    return table.concat(lines, "\n")
end
local function BuildActions(spec, tiers, raid, keepfill)
    local loop = { Type = "Loop", StepFunction = "Priority", Repeat = "1" }
    for i, list in ipairs(tiers) do
        loop[i] = { Type = "Action", type = "macro", macro = BuildMacro(spec, list, raid) }
    end
    return Ronin.KeyedLoop(loop, Ronin.KEYSPEC, nil, keepfill)
end
local function Copy(t) local o = {} for i, v in ipairs(t) do o[i] = v end return o end
local function RaidOrder(list)
    local o = Copy(list)
    local cd = table.remove(o)
    table.insert(o, 2, cd)
    return o
end
local function MplusOrder(list) return RaidOrder(list) end
-- Raid: no big healing cooldowns in the loop, you press them for the damage moments.
local function RaidHeal(list)
    local o = Copy(list)
    table.remove(o)
    return o
end
local function DelveOrder(list, def)
    local o = MplusOrder(list)
    table.insert(o, 4, def)
    return o
end
local function BeginnerOrder(list, def)
    local o = Copy(list)
    table.insert(o, 3, def)
    return o
end
-- Damage macro of a healer: finds its own target, cooldowns early, Raid keeps your target, Delve/Beginner add ONE defensive.
local function Dmg(name, specID, spec, list, def, notes, lvl)
    Ronin.KEYSPEC = specID
    return {
        MetaData = {
            Name = name, Author = "Ronin", SpecID = specID, Default = 1,
            MythicPlus = 1, Heroic = 1, Dungeon = 1, Timewalking = 1, Mythic = 1,
            PVP = 1, Raid = 2, Scenario = 3, Notes = notes, Help = notes,
        },
        Versions = {
            [1] = { Label = "Mythic+",  Actions = BuildActions(spec, MplusOrder(list)), InbuiltVariables = { Combat = true } },
            [2] = { Label = "Raid",     Actions = BuildActions(spec, MplusOrder(list), true), InbuiltVariables = { Combat = true } },
            [3] = { Label = "Delve",    Actions = BuildActions(spec, DelveOrder(list, def)), InbuiltVariables = { Combat = true } },
        },
    }
end
local function Heal(name, specID, spec, list, def, notes, lvl)
    Ronin.KEYSPEC = specID
    return {
        MetaData = {
            Name = name, Author = "Ronin", SpecID = specID, Default = 1,
            MythicPlus = 1, Heroic = 1, Dungeon = 1, Timewalking = 1, Mythic = 1,
            PVP = 1, Raid = 2, Scenario = 3, Notes = notes, Help = notes,
        },
        Versions = {
            [1] = { Label = "Mythic+",  Actions = BuildActions(spec, MplusOrder(list)), InbuiltVariables = { Combat = true } },
            [2] = { Label = "Raid",     Actions = BuildActions(spec, RaidHeal(list)), InbuiltVariables = { Combat = true } },
            [3] = { Label = "Delve",    Actions = BuildActions(spec, DelveOrder(list, def)), InbuiltVariables = { Combat = true } },
        },
    }
end

local C_MW = { util = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Vivify;[mod:alt]Leg Sweep" }, pre = { "/stopmacro [channeling]" } }
local D_MW = { S("Fortifying Brew", "c") }

local C_MWC = { util = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Vivify;[mod:alt]Leg Sweep" }, pre = { "/stopmacro [channeling]" } }
local D_MWC = { S("Fortifying Brew", "c") }

local C_HP = { util = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Flash of Light;[mod:alt]Hammer of Justice" } }
local D_HP = { S("Divine Protection", "c") }

local C_RD = { util = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Regrowth;[mod:alt]Mighty Bash" } }
local D_RD = { S("Barkskin", "c") }

local C_RS = { util = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Healing Wave;[mod:alt]Capacitor Totem" } }
local D_RS = { S("Astral Shift", "c") }

local C_MWD = { util = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Vivify;[mod:alt]Leg Sweep" }, pre = { "/targetenemy [noharm][dead]" } }
local D_MWD = { S("Fortifying Brew", "c") }

local C_HPD = { util = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Flash of Light;[mod:alt]Hammer of Justice" }, pre = { "/targetenemy [noharm][dead]" } }
local D_HPD = { S("Divine Protection", "c") }

local C_RDD = { util = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Regrowth;[mod:alt]Mighty Bash" }, pre = { "/targetenemy [noharm][dead]" } }
local D_RDD = { S("Barkskin", "c") }

local C_RSD = { util = { "/cast [mod:shift,@mouseover,help][mod:shift,@player]Healing Wave;[mod:alt]Capacitor Totem" }, pre = { "/targetenemy [noharm][dead]" } }
local D_RSD = { S("Astral Shift", "c") }

local Retail = {}

Retail.RoninHeal_Mist_Conduit = Heal("RoninHeal_Mist_Conduit", 270, C_MWC, {
    { R("/cast [@mouseover,help][]Renewing Mist"), S("Thunder Focus Tea", "c"), S("Rising Sun Kick") },
    { S("Rising Sun Kick"), R("/cast [@mouseover,help][]Vivify"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Vivify"), R("/cast [@mouseover,help][]Sheilun's Gift"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), R("/cast [@mouseover,help][]Vivify") },
    { S("Rising Sun Kick"), S("Tiger Palm"), S("Blackout Kick") },
    { S("Rising Sun Kick"), R("/cast [@mouseover,help][]Sheilun's Gift"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), S("Rising Sun Kick"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Renewing Mist"), R("/cast [@mouseover,help][]Vivify") },
    { S("Tiger Palm"), S("Blackout Kick"), S("Rising Sun Kick") },
    { S("Celestial Conduit", "c"), S("Invoke Chi-Ji, the Red Crane", "c"), S("Mana Tea", "c"), S("Tiger Palm") },
}, { S("Fortifying Brew", "c"), S("Tiger Palm") }, "Mistweaver Monk, Conduit of the Celestials. Conduit of the Celestials hero tree (Celestial Conduit with the big cooldowns). Hover a frame and hold the key: Renewing Mist on cooldown on the friend under your mouse, Rising Sun Kick and Thunder Focus Tea on cooldown, Enveloping Mist and Vivify as the spot heals. Keep a hostile target for the damage spells. One macro for one friend and for the whole group: point the mouse at the friend who needs it. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Vivify, Ctrl = Detox, Alt = Leg Sweep. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Renewing Mist"), S("Rising Sun Kick"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Vivify"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), S("Tiger Palm") },
})

Retail.RoninHeal_Mist_Cond_AoE = Heal("RoninHeal_Mist_Cond_AoE", 270, C_MWC, {
    { R("/cast [@mouseover,help][]Renewing Mist"), S("Thunder Focus Tea", "c"), S("Rising Sun Kick") },
    { S("Rising Sun Kick"), R("/cast [@mouseover,help][]Vivify"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Vivify"), R("/cast [@mouseover,help][]Sheilun's Gift"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), R("/cast [@mouseover,help][]Vivify") },
    { S("Rising Sun Kick"), S("Tiger Palm"), S("Blackout Kick") },
    { S("Rising Sun Kick"), R("/cast [@mouseover,help][]Sheilun's Gift"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), S("Rising Sun Kick"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Renewing Mist"), R("/cast [@mouseover,help][]Vivify") },
    { S("Tiger Palm"), S("Blackout Kick"), S("Rising Sun Kick") },
    { S("Celestial Conduit", "c"), S("Invoke Chi-Ji, the Red Crane", "c"), S("Mana Tea", "c"), S("Tiger Palm") },
}, { S("Fortifying Brew", "c"), S("Tiger Palm") }, "Mistweaver Monk, Conduit of the Celestials. Conduit of the Celestials hero tree (Celestial Conduit with the big cooldowns). Hover a frame and hold the key: Renewing Mist on cooldown on the friend under your mouse, Rising Sun Kick and Thunder Focus Tea on cooldown, Enveloping Mist and Vivify as the spot heals. Keep a hostile target for the damage spells. The old AoE name: it is the same macro as RoninHeal_Mist_Conduit now, so your button keeps working. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Vivify, Ctrl = Detox, Alt = Leg Sweep. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Renewing Mist"), S("Rising Sun Kick"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Vivify"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), S("Tiger Palm") },
})

Retail.RoninHeal_Mist_Harmony = Heal("RoninHeal_Mist_Harmony", 270, C_MW, {
    { R("/cast [@mouseover,help][]Renewing Mist"), S("Thunder Focus Tea", "c"), S("Rising Sun Kick") },
    { S("Rising Sun Kick"), R("/cast [@mouseover,help][]Vivify"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Vivify"), R("/cast [@mouseover,help][]Sheilun's Gift"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), R("/cast [@mouseover,help][]Vivify") },
    { S("Rising Sun Kick"), S("Tiger Palm"), S("Blackout Kick") },
    { S("Rising Sun Kick"), R("/cast [@mouseover,help][]Sheilun's Gift"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), S("Rising Sun Kick"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Renewing Mist"), R("/cast [@mouseover,help][]Vivify") },
    { S("Tiger Palm"), S("Blackout Kick"), S("Rising Sun Kick") },
    { S("Invoke Chi-Ji, the Red Crane", "c"), S("Invoke Yu'lon, the Jade Serpent", "c"), S("Mana Tea", "c"), S("Tiger Palm") },
}, { S("Fortifying Brew", "c"), S("Tiger Palm") }, "Mistweaver Monk, Master of Harmony. Master of Harmony hero tree (Thunder Focus Tea gives Harmonic Surge charges, spent by Tiger Palm and Vivify). Hover a frame and hold the key: Renewing Mist on cooldown on the friend under your mouse, Rising Sun Kick and Thunder Focus Tea on cooldown, Vivify as the spot heal. Keep a hostile target for the damage spells. One macro for one friend and for the whole group: point the mouse at the friend who needs it. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Vivify, Ctrl = Detox, Alt = Leg Sweep. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Renewing Mist"), S("Rising Sun Kick"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Vivify"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), S("Tiger Palm") },
})

Retail.RoninHeal_Mist_Harm_AoE = Heal("RoninHeal_Mist_Harm_AoE", 270, C_MW, {
    { R("/cast [@mouseover,help][]Renewing Mist"), S("Thunder Focus Tea", "c"), S("Rising Sun Kick") },
    { S("Rising Sun Kick"), R("/cast [@mouseover,help][]Vivify"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Vivify"), R("/cast [@mouseover,help][]Sheilun's Gift"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), R("/cast [@mouseover,help][]Vivify") },
    { S("Rising Sun Kick"), S("Tiger Palm"), S("Blackout Kick") },
    { S("Rising Sun Kick"), R("/cast [@mouseover,help][]Sheilun's Gift"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), S("Rising Sun Kick"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Renewing Mist"), R("/cast [@mouseover,help][]Vivify") },
    { S("Tiger Palm"), S("Blackout Kick"), S("Rising Sun Kick") },
    { S("Invoke Chi-Ji, the Red Crane", "c"), S("Invoke Yu'lon, the Jade Serpent", "c"), S("Mana Tea", "c"), S("Tiger Palm") },
}, { S("Fortifying Brew", "c"), S("Tiger Palm") }, "Mistweaver Monk, Master of Harmony. Master of Harmony hero tree (Thunder Focus Tea gives Harmonic Surge charges, spent by Tiger Palm and Vivify). Hover a frame and hold the key: Renewing Mist on cooldown on the friend under your mouse, Rising Sun Kick and Thunder Focus Tea on cooldown, Vivify as the spot heal. Keep a hostile target for the damage spells. The old AoE name: it is the same macro as RoninHeal_Mist_Harmony now, so your button keeps working. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Vivify, Ctrl = Detox, Alt = Leg Sweep. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Renewing Mist"), S("Rising Sun Kick"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Vivify"), S("Blackout Kick") },
    { R("/cast [@mouseover,help][]Enveloping Mist"), S("Tiger Palm") },
})

Retail.RoninHeal_Holy_Herald = Heal("RoninHeal_Holy_Herald", 65, C_HP, {
    { R("/cast [@mouseover,help][]Holy Shock"), R("/cast [@mouseover,help][]Eternal Flame"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Divine Toll", "c"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Holy Shock"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Eternal Flame"), R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Flash of Light"), R("/cast [@mouseover,help][]Holy Light") },
    { R("/cast [@mouseover,help][]Holy Shock"), S("Light of Dawn"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Divine Toll", "c"), S("Judgment"), S("Light of Dawn"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Light of Dawn"), R("/cast [@mouseover,help][]Eternal Flame"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Avenging Wrath", "c"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
}, { S("Divine Protection", "c"), R("/cast [@mouseover,help][]Flash of Light") }, "Holy Paladin, Herald of the Sun. Herald of the Sun hero tree (Dawnlight, Eternal Flame, Sun's Avatar with Avenging Wrath). Hover a frame and hold the key: Holy Shock on cooldown, Holy Shock and Judgment build Holy Power, Eternal Flame is the main spender (AoE macro: Light of Dawn), Divine Toll high up, Flash of Light spends Infusion of Light. One macro for one friend and for the whole group: point the mouse at the friend who needs it. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Flash of Light, Ctrl = Cleanse, Alt = Hammer of Justice. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Holy Shock"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Eternal Flame"), R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Judgment"), R("/cast [@mouseover,help][]Flash of Light"), R("/cast [@mouseover,help][]Holy Light") },
})

Retail.RoninHeal_Holy_Herald_AoE = Heal("RoninHeal_Holy_Herald_AoE", 65, C_HP, {
    { R("/cast [@mouseover,help][]Holy Shock"), R("/cast [@mouseover,help][]Eternal Flame"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Divine Toll", "c"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Holy Shock"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Eternal Flame"), R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Flash of Light"), R("/cast [@mouseover,help][]Holy Light") },
    { R("/cast [@mouseover,help][]Holy Shock"), S("Light of Dawn"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Divine Toll", "c"), S("Judgment"), S("Light of Dawn"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Light of Dawn"), R("/cast [@mouseover,help][]Eternal Flame"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Avenging Wrath", "c"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
}, { S("Divine Protection", "c"), R("/cast [@mouseover,help][]Flash of Light") }, "Holy Paladin, Herald of the Sun. Herald of the Sun hero tree (Dawnlight, Eternal Flame, Sun's Avatar with Avenging Wrath). Hover a frame and hold the key: Holy Shock on cooldown, Holy Shock and Judgment build Holy Power, Eternal Flame is the main spender (AoE macro: Light of Dawn), Divine Toll high up, Flash of Light spends Infusion of Light. The old AoE name: it is the same macro as RoninHeal_Holy_Herald now, so your button keeps working. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Flash of Light, Ctrl = Cleanse, Alt = Hammer of Justice. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Holy Shock"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Eternal Flame"), R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Judgment"), R("/cast [@mouseover,help][]Flash of Light"), R("/cast [@mouseover,help][]Holy Light") },
})

Retail.RoninHeal_Holy_Lightsmith = Heal("RoninHeal_Holy_Lightsmith", 65, C_HP, {
    { R("/cast [@mouseover,help][]Holy Shock"), R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Divine Toll", "c"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Holy Shock"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Flash of Light"), R("/cast [@mouseover,help][]Holy Light") },
    { R("/cast [@mouseover,help][]Holy Shock"), S("Light of Dawn"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Divine Toll", "c"), S("Judgment"), S("Light of Dawn"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Light of Dawn"), R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Avenging Wrath", "c"), S("Holy Armaments"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
}, { S("Divine Protection", "c"), R("/cast [@mouseover,help][]Flash of Light") }, "Holy Paladin, Lightsmith. Lightsmith hero tree (Holy Armaments, Hammer and Anvil from Judgment, Blessing of the Forge). Hover a frame and hold the key: Holy Shock and Judgment build Holy Power, Word of Glory is the main spender (AoE macro: Light of Dawn), Divine Toll high up, Holy Armaments with Avenging Wrath. One macro for one friend and for the whole group: point the mouse at the friend who needs it. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Flash of Light, Ctrl = Cleanse, Alt = Hammer of Justice. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Holy Shock"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Eternal Flame"), R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Judgment"), R("/cast [@mouseover,help][]Flash of Light"), R("/cast [@mouseover,help][]Holy Light") },
})

Retail.RoninHeal_Holy_Light_AoE = Heal("RoninHeal_Holy_Light_AoE", 65, C_HP, {
    { R("/cast [@mouseover,help][]Holy Shock"), R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Divine Toll", "c"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Holy Shock"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Flash of Light"), R("/cast [@mouseover,help][]Holy Light") },
    { R("/cast [@mouseover,help][]Holy Shock"), S("Light of Dawn"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Divine Toll", "c"), S("Judgment"), S("Light of Dawn"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Light of Dawn"), R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Avenging Wrath", "c"), S("Holy Armaments"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
}, { S("Divine Protection", "c"), R("/cast [@mouseover,help][]Flash of Light") }, "Holy Paladin, Lightsmith. Lightsmith hero tree (Holy Armaments, Hammer and Anvil from Judgment, Blessing of the Forge). Hover a frame and hold the key: Holy Shock and Judgment build Holy Power, Word of Glory is the main spender (AoE macro: Light of Dawn), Divine Toll high up, Holy Armaments with Avenging Wrath. The old AoE name: it is the same macro as RoninHeal_Holy_Lightsmith now, so your button keeps working. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Flash of Light, Ctrl = Cleanse, Alt = Hammer of Justice. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Holy Shock"), S("Judgment"), R("/cast [@mouseover,help][]Flash of Light") },
    { R("/cast [@mouseover,help][]Eternal Flame"), R("/cast [@mouseover,help][]Word of Glory"), R("/cast [@mouseover,help][]Flash of Light") },
    { S("Judgment"), R("/cast [@mouseover,help][]Flash of Light"), R("/cast [@mouseover,help][]Holy Light") },
})

Retail.RoninHeal_Resto_Keeper = Heal("RoninHeal_Resto_Keeper", 105, C_RD, {
    { R("/cast [@mouseover,help][]Swiftmend"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/castsequence [@mouseover,help][] reset=combat Lifebloom, Swiftmend") },
    { R("/cast [@mouseover,help][]Rejuvenation"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Regrowth"), R("/cast [@mouseover,help][]Rejuvenation") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Swiftmend") },
    { R("/cast [@player]Efflorescence"), R("/cast [@mouseover,help][]Wild Growth") },
    { S("Nature's Swiftness", "c"), S("Convoke the Spirits", "c"), R("/cast [@mouseover,help][]Regrowth") },
}, { S("Barkskin", "c"), R("/cast [@mouseover,help][]Regrowth") }, "Restoration Druid, Keeper of the Grove. Keeper of the Grove hero tree (Sylvan Beckoning empowers your next Swiftmend, strong healing with little cat-weaving). Hover a frame and hold the key: Lifebloom again after every Swiftmend, Rejuvenation on the friend under your mouse, Swiftmend and Wild Growth on cooldown, Regrowth as the spot heal. One macro for one friend and for the whole group: point the mouse at the friend who needs it. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Regrowth, Ctrl = Nature's Cure, Alt = Ursol's Vortex. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/castsequence [@mouseover,help][] reset=combat Lifebloom, Regrowth, Regrowth, Regrowth, Regrowth, Regrowth, Regrowth"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Rejuvenation"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Swiftmend"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Wrath, Wrath"), S("Wrath") },
})

Retail.RoninHeal_Resto_Keeper_AoE = Heal("RoninHeal_Resto_Keeper_AoE", 105, C_RD, {
    { R("/cast [@mouseover,help][]Swiftmend"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/castsequence [@mouseover,help][] reset=combat Lifebloom, Swiftmend") },
    { R("/cast [@mouseover,help][]Rejuvenation"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Regrowth"), R("/cast [@mouseover,help][]Rejuvenation") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Swiftmend") },
    { R("/cast [@player]Efflorescence"), R("/cast [@mouseover,help][]Wild Growth") },
    { S("Nature's Swiftness", "c"), S("Convoke the Spirits", "c"), R("/cast [@mouseover,help][]Regrowth") },
}, { S("Barkskin", "c"), R("/cast [@mouseover,help][]Regrowth") }, "Restoration Druid, Keeper of the Grove. Keeper of the Grove hero tree (Sylvan Beckoning empowers your next Swiftmend, strong healing with little cat-weaving). Hover a frame and hold the key: Lifebloom again after every Swiftmend, Rejuvenation on the friend under your mouse, Swiftmend and Wild Growth on cooldown, Regrowth as the spot heal. The old AoE name: it is the same macro as RoninHeal_Resto_Keeper now, so your button keeps working. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Regrowth, Ctrl = Nature's Cure, Alt = Ursol's Vortex. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/castsequence [@mouseover,help][] reset=combat Lifebloom, Regrowth, Regrowth, Regrowth, Regrowth, Regrowth, Regrowth"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Rejuvenation"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Swiftmend"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Wrath, Wrath"), S("Wrath") },
})

Retail.RoninHeal_Resto_Wildstalk = Heal("RoninHeal_Resto_Wildstalk", 105, C_RD, {
    { R("/cast [@mouseover,help][]Swiftmend"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/castsequence [@mouseover,help][] reset=combat Lifebloom, Swiftmend") },
    { R("/cast [@mouseover,help][]Rejuvenation"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Wrath, Wrath"), S("Wrath") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Swiftmend") },
    { R("/cast [@player]Efflorescence"), R("/cast [@mouseover,help][]Wild Growth") },
    { S("Nature's Swiftness", "c"), S("Convoke the Spirits", "c"), R("/cast [@mouseover,help][]Regrowth") },
}, { S("Barkskin", "c"), R("/cast [@mouseover,help][]Regrowth") }, "Restoration Druid, Wildstalker. Wildstalker hero tree (Symbiotic Bloom, Vigorous Creepers, Bursting Growth from Rejuvenation). Hover a frame and hold the key: Lifebloom again after every Swiftmend, Rejuvenation on the friend under your mouse, Swiftmend and Wild Growth on cooldown. One macro for one friend and for the whole group: point the mouse at the friend who needs it. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Regrowth, Ctrl = Nature's Cure, Alt = Ursol's Vortex. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/castsequence [@mouseover,help][] reset=combat Lifebloom, Regrowth, Regrowth, Regrowth, Regrowth, Regrowth, Regrowth"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Rejuvenation"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Swiftmend"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Wrath, Wrath"), S("Wrath") },
})

Retail.RoninHeal_Resto_Wild_AoE = Heal("RoninHeal_Resto_Wild_AoE", 105, C_RD, {
    { R("/cast [@mouseover,help][]Swiftmend"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/castsequence [@mouseover,help][] reset=combat Lifebloom, Swiftmend") },
    { R("/cast [@mouseover,help][]Rejuvenation"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Wrath, Wrath"), S("Wrath") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Swiftmend") },
    { R("/cast [@player]Efflorescence"), R("/cast [@mouseover,help][]Wild Growth") },
    { S("Nature's Swiftness", "c"), S("Convoke the Spirits", "c"), R("/cast [@mouseover,help][]Regrowth") },
}, { S("Barkskin", "c"), R("/cast [@mouseover,help][]Regrowth") }, "Restoration Druid, Wildstalker. Wildstalker hero tree (Symbiotic Bloom, Vigorous Creepers, Bursting Growth from Rejuvenation). Hover a frame and hold the key: Lifebloom again after every Swiftmend, Rejuvenation on the friend under your mouse, Swiftmend and Wild Growth on cooldown. The old AoE name: it is the same macro as RoninHeal_Resto_Wildstalk now, so your button keeps working. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Regrowth, Ctrl = Nature's Cure, Alt = Ursol's Vortex. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/castsequence [@mouseover,help][] reset=combat Lifebloom, Regrowth, Regrowth, Regrowth, Regrowth, Regrowth, Regrowth"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Rejuvenation"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/cast [@mouseover,help][]Wild Growth"), R("/cast [@mouseover,help][]Swiftmend"), R("/cast [@mouseover,help][]Regrowth") },
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Wrath, Wrath"), S("Wrath") },
})

Retail.RoninHeal_RShaman_Farseer = Heal("RoninHeal_RShaman_Farseer", 264, C_RS, {
    { R("/cast [@mouseover,help][]Riptide"), S("Healing Stream Totem"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Unleash Life"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Healing Wave"), S("Lava Burst") },
    { S("Flame Shock", "s"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Riptide"), S("Healing Stream Totem"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@player]Healing Rain"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Unleash Life"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@player]Healing Rain"), R("/cast [@mouseover,help][]Healing Wave") },
    { S("Ancestral Swiftness", "c"), R("/cast [@mouseover,help][]Healing Wave") },
}, { S("Astral Shift", "c"), R("/cast [@mouseover,help][]Healing Wave") }, "Restoration Shaman, Farseer. Farseer hero tree (Ancestral Swiftness calls your Ancestors). Hover a frame and hold the key: Riptide on cooldown on the friend under your mouse, Healing Stream Totem and Unleash Life on cooldown, Healing Wave for one friend, Chain Heal and Healing Rain at your feet for many. One macro for one friend and for the whole group: point the mouse at the friend who needs it. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Healing Wave, Ctrl = Wind Shear, Alt = Capacitor Totem. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { S("Healing Stream Totem"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/castsequence [nomod] reset=target/combat Flame Shock, Lava Burst, Lava Burst"), R("/cast [@mouseover,help][]Healing Wave") },
})

Retail.RoninHeal_RSham_Far_AoE = Heal("RoninHeal_RSham_Far_AoE", 264, C_RS, {
    { R("/cast [@mouseover,help][]Riptide"), S("Healing Stream Totem"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Unleash Life"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Healing Wave"), S("Lava Burst") },
    { S("Flame Shock", "s"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Riptide"), S("Healing Stream Totem"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@player]Healing Rain"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Unleash Life"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@player]Healing Rain"), R("/cast [@mouseover,help][]Healing Wave") },
    { S("Ancestral Swiftness", "c"), R("/cast [@mouseover,help][]Healing Wave") },
}, { S("Astral Shift", "c"), R("/cast [@mouseover,help][]Healing Wave") }, "Restoration Shaman, Farseer. Farseer hero tree (Ancestral Swiftness calls your Ancestors). Hover a frame and hold the key: Riptide on cooldown on the friend under your mouse, Healing Stream Totem and Unleash Life on cooldown, Healing Wave for one friend, Chain Heal and Healing Rain at your feet for many. The old AoE name: it is the same macro as RoninHeal_RShaman_Farseer now, so your button keeps working. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Healing Wave, Ctrl = Wind Shear, Alt = Capacitor Totem. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { S("Healing Stream Totem"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/castsequence [nomod] reset=target/combat Flame Shock, Lava Burst, Lava Burst"), R("/cast [@mouseover,help][]Healing Wave") },
})

Retail.RoninHeal_RShaman_Totemic = Heal("RoninHeal_RShaman_Totemic", 264, C_RS, {
    { R("/cast [@player]Surging Totem"), R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { S("Healing Stream Totem"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/castsequence [nomod] reset=target/combat Flame Shock, Lava Burst, Lava Burst"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@player]Surging Totem"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Riptide"), S("Healing Stream Totem"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Chain Heal") },
    { S("Healing Stream Totem"), R("/cast [@mouseover,help][]Healing Wave") },
}, { S("Astral Shift", "c"), R("/cast [@mouseover,help][]Healing Wave") }, "Restoration Shaman, Totemic. Totemic hero tree (Surging Totem at your feet). Hover a frame and hold the key: Surging Totem and Riptide on cooldown, Healing Stream Totem, Healing Wave for one friend and Chain Heal for many. Earth Shield on the tank stays yours. One macro for one friend and for the whole group: point the mouse at the friend who needs it. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Healing Wave, Ctrl = Wind Shear, Alt = Capacitor Totem. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { S("Healing Stream Totem"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/castsequence [nomod] reset=target/combat Flame Shock, Lava Burst, Lava Burst"), R("/cast [@mouseover,help][]Healing Wave") },
})

Retail.RoninHeal_RSham_Tot_AoE = Heal("RoninHeal_RSham_Tot_AoE", 264, C_RS, {
    { R("/cast [@player]Surging Totem"), R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { S("Healing Stream Totem"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/castsequence [nomod] reset=target/combat Flame Shock, Lava Burst, Lava Burst"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/cast [@player]Surging Totem"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Riptide"), S("Healing Stream Totem"), R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Chain Heal") },
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Chain Heal") },
    { S("Healing Stream Totem"), R("/cast [@mouseover,help][]Healing Wave") },
}, { S("Astral Shift", "c"), R("/cast [@mouseover,help][]Healing Wave") }, "Restoration Shaman, Totemic. Totemic hero tree (Surging Totem at your feet). Hover a frame and hold the key: Surging Totem and Riptide on cooldown, Healing Stream Totem, Healing Wave for one friend and Chain Heal for many. Earth Shield on the tank stays yours. The old AoE name: it is the same macro as RoninHeal_RShaman_Totemic now, so your button keeps working. Talents: press Talents in /ronin (Mythic+, Delve, Raid). Heals go to the friend under your mouse, otherwise your friendly target, otherwise you (Auto Self Cast on). Keys: Shift = Healing Wave, Ctrl = Wind Shear, Alt = Capacitor Totem. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns right at the pull), Raid (big healing cooldowns left to you, for the damage moments), Delve (solo: cooldowns early + one defensive). Emergency cooldowns are never in the macro: use them by hand.", {
    { R("/cast [@mouseover,help][]Riptide"), R("/cast [@mouseover,help][]Healing Wave") },
    { S("Healing Stream Totem"), R("/cast [@mouseover,help][]Healing Wave") },
    { R("/castsequence [nomod] reset=target/combat Flame Shock, Lava Burst, Lava Burst"), R("/cast [@mouseover,help][]Healing Wave") },
})

Retail.RoninHeal_Mist_Damage = Dmg("RoninHeal_Mist_Damage", 270, C_MWD, {
    { S("Rising Sun Kick"), S("Rushing Wind Kick"), R("/castsequence reset=8 Tiger Palm, Tiger Palm, Tiger Palm, Blackout Kick"), S("Tiger Palm") },
    { S("Touch of Death"), R("/castsequence reset=8 Tiger Palm, Tiger Palm, Tiger Palm, Blackout Kick"), S("Tiger Palm") },
    { S("Rising Sun Kick"), R("/castsequence reset=8 Tiger Palm, Tiger Palm, Tiger Palm, Blackout Kick"), S("Tiger Palm") },
    { S("Spinning Crane Kick"), R("/castsequence reset=8 Tiger Palm, Tiger Palm, Tiger Palm, Blackout Kick"), S("Tiger Palm") },
    { R("/cast [@mouseover,help][]Renewing Mist"), S("Blackout Kick") },
    { S("Thunder Focus Tea", "c"), R("/castsequence reset=8 Tiger Palm, Tiger Palm, Tiger Palm, Blackout Kick"), S("Tiger Palm") },
}, { S("Fortifying Brew", "c"), S("Tiger Palm") }, "Mistweaver Monk, DAMAGE macro (Delves, solo, leveling, or when nobody needs healing). Rising Sun Kick / Rushing Wind Kick on cooldown, Tiger Palm three times then Blackout Kick (Teachings of the Monastery), Touch of Death when it lights up, Thunder Focus Tea whenever it is ready, Spinning Crane Kick now and then for packs, Renewing Mist kept rolling. Talents: your healing build (Talents button in /ronin). Keys: Shift = Vivify, Ctrl = Detox, Alt = Leg Sweep. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns at the pull), Raid (keeps your target), Delve (cooldowns early + one defensive).", {
    { S("Rising Sun Kick"), R("/castsequence reset=8 Tiger Palm, Tiger Palm, Tiger Palm, Blackout Kick"), S("Tiger Palm") },
    { S("Touch of Death"), R("/castsequence reset=8 Tiger Palm, Tiger Palm, Tiger Palm, Blackout Kick"), S("Tiger Palm") },
    { S("Spinning Crane Kick"), R("/castsequence reset=8 Tiger Palm, Tiger Palm, Tiger Palm, Blackout Kick"), S("Tiger Palm") },
})

Retail.RoninHeal_Holy_Damage = Dmg("RoninHeal_Holy_Damage", 65, C_HPD, {
    { S("Shield of the Righteous"), S("Holy Shock"), S("Judgment"), S("Crusader Strike") },
    { S("Judgment"), S("Holy Shock"), S("Crusader Strike"), S("Consecration") },
    { S("Holy Shock"), S("Judgment"), S("Consecration"), S("Crusader Strike") },
    { S("Shield of the Righteous"), S("Judgment"), S("Holy Shock"), S("Crusader Strike") },
    { S("Holy Shock"), S("Judgment"), S("Crusader Strike") },
    { S("Avenging Wrath", "c"), S("Divine Toll", "c"), S("Holy Shock"), S("Crusader Strike") },
}, { S("Divine Protection", "c"), S("Crusader Strike") }, "Holy Paladin, DAMAGE macro (Delves, solo, leveling, or when nobody needs healing). Holy Shock and Judgment on the enemy build Holy Power, Shield of the Righteous spends it, Consecration at your feet, Avenging Wrath with Divine Toll (Judgment turns into Hammer of Wrath, Crusader Strike comes back with Avenging Crusader). Talents: your healing build (Talents button in /ronin). Keys: Shift = Flash of Light, Ctrl = Cleanse, Alt = Hammer of Justice. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns at the pull), Raid (keeps your target), Delve (cooldowns early + one defensive).", {
    { S("Holy Shock"), S("Judgment"), S("Consecration"), S("Crusader Strike") },
    { S("Shield of the Righteous"), S("Judgment"), S("Holy Shock"), S("Crusader Strike") },
    { S("Holy Shock"), S("Judgment"), S("Crusader Strike") },
})

Retail.RoninHeal_Resto_Damage = Dmg("RoninHeal_Resto_Damage", 105, C_RDD, {
    { R("/castsequence [nomod] reset=target/combat Moonfire, Sunfire, Wrath, Wrath, Wrath, Wrath, Wrath, Wrath, Wrath"), S("Wrath") },
    { S("Wrath") },
    { R("/castsequence [nomod,noknown:93402] reset=target/combat Moonfire, Wrath, Wrath, Wrath, Wrath, Wrath, Wrath"), S("Wrath") },
    { S("Starsurge"), S("Wrath") },
    { S("Wrath") },
    { S("Convoke the Spirits", "c"), S("Heart of the Wild", "c"), S("Wrath") },
}, { S("Barkskin", "c"), S("Wrath") }, "Restoration Druid, DAMAGE macro (Delves, solo, leveling, or when nobody needs healing). Stays in caster form (your action bar does not change): Moonfire and Sunfire come back by themselves, Wrath as the filler, Starsurge when you have it, Convoke the Spirits and Heart of the Wild. Shift = Regrowth on the friend under your mouse (otherwise you), Alt = Mighty Bash. Talents: your healing build (Talents button in /ronin). Keys: Shift = Regrowth, Ctrl = Nature's Cure, Alt = Ursol's Vortex. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns at the pull), Raid (keeps your target), Delve (cooldowns early + one defensive).", {
    { R("/castsequence [nomod] reset=target/combat Moonfire, Wrath, Wrath, Wrath, Wrath, Wrath, Wrath"), S("Wrath") },
    { R("/castsequence [nomod] reset=target/combat Sunfire, Wrath, Wrath, Wrath, Wrath, Wrath, Wrath"), S("Wrath") },
    { S("Wrath") },
})

Retail.RoninHeal_RShaman_Damage = Dmg("RoninHeal_RShaman_Damage", 264, C_RSD, {
    { R("/castsequence [nomod] reset=target/combat Flame Shock, Lightning Bolt, Lightning Bolt, Lightning Bolt, Lightning Bolt"), S("Lightning Bolt") },
    { R("/cast [@cursor]Healing Rain"), S("Lava Burst"), S("Chain Lightning") },
    { S("Lava Burst"), S("Lightning Bolt") },
    { S("Chain Lightning") },
    { S("Lava Burst"), S("Lightning Bolt") },
    { S("Ancestral Swiftness", "c"), S("Lava Burst"), S("Lightning Bolt") },
}, { S("Astral Shift", "c"), S("Lightning Bolt") }, "Restoration Shaman, DAMAGE macro (Delves, solo, leveling, or when nobody needs healing). Flame Shock comes back by itself, Lava Burst on cooldown, Lightning Bolt to fill, Healing Rain at your cursor (with Acid Rain it hits the enemies) and Chain Lightning for packs. Talents: your healing build (Talents button in /ronin). Keys: Shift = Healing Wave, Ctrl = Wind Shear, Alt = Capacitor Totem. Shift and the dispel go to the friend under the mouse, otherwise you. Versions: Mythic+ (cooldowns at the pull), Raid (keeps your target), Delve (cooldowns early + one defensive).", {
    { R("/castsequence [nomod] reset=target/combat Flame Shock, Lightning Bolt, Lightning Bolt, Lightning Bolt, Lightning Bolt"), S("Lightning Bolt") },
    { R("/cast [@cursor]Healing Rain"), S("Chain Lightning") },
    { S("Lava Burst"), S("Lightning Bolt") },
})

-- the old AoE names: the same macro now, the window does not offer them any more
Ronin.HEAL_ONE = { RoninHeal_Mist_Cond_AoE = "RoninHeal_Mist_Conduit", RoninHeal_Mist_Harm_AoE = "RoninHeal_Mist_Harmony", RoninHeal_Holy_Herald_AoE = "RoninHeal_Holy_Herald", RoninHeal_Holy_Light_AoE = "RoninHeal_Holy_Lightsmith", RoninHeal_Resto_Keeper_AoE = "RoninHeal_Resto_Keeper", RoninHeal_Resto_Wild_AoE = "RoninHeal_Resto_Wildstalk", RoninHeal_RSham_Far_AoE = "RoninHeal_RShaman_Farseer", RoninHeal_RSham_Tot_AoE = "RoninHeal_RShaman_Totemic" }

Ronin.RetailHealSequences = Retail
