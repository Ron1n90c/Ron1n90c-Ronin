-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- Ronin Retail V7.18.1 - Tank Priority Edition (tiered chains)
--
-- Each version is ONE Loop block with StepFunction = "Priority" and THREE
-- actions (tiers A, B, C). GSE clicks them A, AB, ABC (A x3, B x2, C x1 per
-- 6 key presses), so A is tried most often.
-- Inside a tier the macro lines are a priority chain: every /cast line is
-- tried in order and the first GCD spell that is ready wins.
-- EVERY tier ends with the spec FILLER, so a key press always casts something
-- as long as anything at all is castable (no dead presses).
-- Modifiers: Shift = interrupt, Alt = emergency heal. While a modifier is held
-- the rest of the macro is skipped (/stopmacro [mod]).
-- IMPORTANT: GSE limits every macro step to 255 characters AFTER compiling
-- (it inserts a space after every [conditional] and after every ';').
-- Keep every tier at 250 or less (see the length check in the build notes).
local _, Ronin = ...

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- S(spell, flags)
--   flags: "c" = only in combat, "p" = cast at @player (ground spells / self)
local function S(spell, flags)
    return { spell = spell, flags = flags or "" }
end

-- R(line): a literal macro line (used for /castsequence)
local function R(line)
    return { raw = line, spell = "", flags = "" }
end

local function CastLine(e, nomod, gate)
    if e.raw then return e.raw end
    -- flag "s": cast once per target, then two empty presses (no GCD wasted on a DoT that is up)
    if e.flags:find("s", 1, true) then
        return "/castsequence [nomod,nochanneling] reset=12/target " .. e.spell .. ", Null, Null"
    end
    local conds = {}
    if gate then conds[#conds + 1] = gate end
    if e.flags:find("c", 1, true) then conds[#conds + 1] = "combat" end
    if e.flags:find("p", 1, true) then conds[#conds + 1] = "@player" end
    if e.flags:find("t", 1, true) then conds[#conds + 1] = "@target" end
    if nomod then conds[#conds + 1] = "nomod" end
    if #conds == 0 then return "/cast " .. e.spell end
    return "/cast [" .. table.concat(conds, ",") .. "]" .. e.spell
end

-- @@KEYS_BEGIN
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
-- @@KEYS_END
local function BuildMacro(ctx, spec, tier, list)
    local lines = {}
    if tier == 1 then
        lines[#lines + 1] = ctx == "raid" and "/targetenemy [noexists]" or "/targetenemy [noharm][dead]"
        for _, p in ipairs(spec.pre or {}) do lines[#lines + 1] = p end
    end
    lines[#lines + 1] = "@KEYS"   -- 5.5: the key line comes from tools/retail_keys.py, by specialization
    if spec.stop ~= false then lines[#lines + 1] = spec.stop or "/stopmacro [mod]" end

    local hasFiller = false
    for _, e in ipairs(list) do
        lines[#lines + 1] = CastLine(e, spec.nomod, spec.gate)
        if e.spell == spec.filler then hasFiller = true end
    end
    -- the filler is always the last line of every tier
    if spec.filler and not hasFiller then
        lines[#lines + 1] = CastLine(S(spec.filler), spec.nomod, spec.gate)
    end
    return table.concat(lines, "\n")
end

local function BuildActions(ctx, spec, tiers)
    local loop = { Type = "Loop", StepFunction = "Priority", Repeat = "1" }
    for i, list in ipairs(tiers) do
        loop[i] = { Type = "Action", type = "macro", macro = BuildMacro(ctx, spec, i, list) }
    end
    return Ronin.KeyedLoop(loop, Ronin.KEYSPEC)
end

-- Mythic+: the step that holds the big cooldowns (2+ entries with the "c" flag) moves to step 2,
-- so it fires right at the pull. Specs without such a step stay as they are.
local function CdIndex(list)
    local best, bi = 1, nil
    for i, step in ipairs(list) do
        local n = 0
        for _, e in ipairs(step) do if e.flags and e.flags:find("c", 1, true) then n = n + 1 end end
        if n > best then best, bi = n, i end
    end
    return bi
end
local function MplusOrder(list)
    local o = {}
    for i, v in ipairs(list) do o[i] = v end
    local i = CdIndex(o)
    if i and i > 2 then local cd = table.remove(o, i); table.insert(o, 2, cd) end
    return o
end
-- Delve (solo): Mythic+ order plus the class defensives at step 4.
local function DelveOrder(list, def)
    local o = MplusOrder(list)
    if def then table.insert(o, 4, def) end
    return o
end

-- @@NOTES_BEGIN
local NOTES = {
    RoninPaladin_Lightsmith = "Protection Paladin, Lightsmith. Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Word of Glory, Ctrl = Rebuke, Alt = Hammer of Justice. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninPaladin_Templar = "Protection Paladin, Templar. Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Word of Glory, Ctrl = Rebuke, Alt = Hammer of Justice. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninBrewmaster_Harmony = "Brewmaster Monk, Master of Harmony. Purifying Brew, Celestial Brew and Black Ox Brew stay in your hands. Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Vivify, Ctrl = Spear Hand Strike, Alt = Leg Sweep. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninBrewmaster_ShadoPan = "Brewmaster Monk, Shado-Pan. Purifying Brew, Celestial Brew and Black Ox Brew stay in your hands. Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Vivify, Ctrl = Spear Hand Strike, Alt = Leg Sweep. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninDruid_Elune = "Guardian Druid, Elune's Chosen (Lunar Beam, Red Moon). Incarnation and Survival Instincts stay in your hands. Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Frenzied Regeneration, Ctrl = Skull Bash, Alt = Ursol's Vortex. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninDruid_Claw = "Guardian Druid, Druid of the Claw (Ravage). Incarnation and Survival Instincts stay in your hands. Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Frenzied Regeneration, Ctrl = Skull Bash, Alt = Ursol's Vortex. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninWarrior_Thane = "Protection Warrior, Mountain Thane (Thunder Blast). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Impending Victory, Ctrl = Pummel, Alt = Shockwave. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninWarrior_Colossus = "Protection Warrior, Colossus (Demolish). Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Impending Victory, Ctrl = Pummel, Alt = Shockwave. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninDH_Vengeance_Aldrachi = "Vengeance Demon Hunter, Aldrachi Reaver (Reaver's Glaive). Spirit Bomb before Soul Cleave, Fracture builds. Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Soul Cleave, Ctrl = Disrupt, Alt = Chaos Nova. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninDH_Vengeance_Annihil = "Vengeance Demon Hunter, Annihilator. Spirit Bomb before Soul Cleave, Fracture builds. Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Soul Cleave, Ctrl = Disrupt, Alt = Chaos Nova. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninDK_Blood_Deathbringer = "Blood Death Knight, Deathbringer (Reaper's Mark). Dancing Rune Weapon and Vampiric Blood stay in your hands. Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Death Strike, Ctrl = Mind Freeze, Alt = Asphyxiate. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
    RoninDK_Blood_Sanlayn = "Blood Death Knight, San'layn. Dancing Rune Weapon and Vampiric Blood stay in your hands. Talents: press Talents in /ronin (Mythic+, Delve, Raid, Leveling). Keys: Shift = Death Strike, Ctrl = Mind Freeze, Alt = Asphyxiate. Versions: Mythic (cooldowns right at the pull), Raid (keeps your target), Delve (solo: one defensive at step 4), Beginner (one defensive included), Leveling (basic spells, pick it by hand while you level).",
}
-- @@NOTES_END

-- Seq(name, specID, spec, mythic, raid [, delve])  -- each = { tierA, tierB, tierC }
local SPEC_OF = {}
local function Seq(name, specID, spec, mythic, raid, delve, allin, def)
    Ronin.KEYSPEC = specID; SPEC_OF[name] = specID
    local seq = {
        MetaData = {
            Name = name, Author = "Ronin", SpecID = specID, Default = 1,
            MythicPlus = 1, Heroic = 1, Dungeon = 1, Timewalking = 1, Mythic = 1,
            PVP = 1, Raid = 2, Scenario = 3, Notes = NOTES[name], Help = NOTES[name],
        },
        Versions = {
            [1] = { Label = "Mythic", Actions = BuildActions("group", spec, MplusOrder(mythic)), InbuiltVariables = { Combat = true } },
            [2] = { Label = "Raid",   Actions = BuildActions("raid",  spec, MplusOrder(raid)),   InbuiltVariables = { Combat = true } },
            [3] = { Label = "Delve",  Actions = BuildActions("group", spec, DelveOrder(delve or mythic, def)), InbuiltVariables = { Combat = true } },
        },
    }
    -- Optional 4th version, not mapped to any content type in MetaData: you
    -- simply pick it by hand in GSE.
    if allin then
        seq.Versions[4] = { Label = "Beginner", Actions = BuildActions("group", spec, allin), InbuiltVariables = { Combat = true } }
    end
    return seq
end

-- ---------------------------------------------------------------------------
-- Per-class setup. Shift = heal, Alt = CC (stun). Interrupts: put them on
-- their own key. Big defensives are NOT in the macros (they are yours).
-- ---------------------------------------------------------------------------

local PALADIN = { stop = false, util = {
    "/cast [mod:shift,@player]Word of Glory;[mod:alt]Hammer of Justice" } }
local BREWMASTER = { stop = false, util = {
    "/cast [mod:shift,@player]Vivify;[mod:alt]Leg Sweep" } }
local DRUID = { stop = false, pre = { "/cast [noform:1]Bear Form" }, util = {
    "/cast [mod:shift]Frenzied Regeneration;[mod:alt]Mighty Bash" } }
local WARRIOR = { stop = false, util = {
    "/cast [mod:shift]Impending Victory;[mod:alt]Shockwave" } }
-- DH: one /stopmacro line keeps Fel Devastation (a channel) from being interrupted (after the Shift / Alt line).
local DEMONHUNTER = { stop = "/stopmacro [channeling:Fel Devastation]", util = {
    "/cast [mod:shift]Soul Cleave;[mod:alt]Chaos Nova" } }
local DEATHKNIGHT = { stop = false, util = {
    "/cast [mod:shift]Death Strike;[mod:alt]Asphyxiate" } }

-- ---------------------------------------------------------------------------
-- Steps. Each class = a list of small steps (1-3 spells). Priority presses
-- step 1 most often and the LAST step least often. A spell you did not talent
-- is simply skipped. Every step must stay <= 250 characters once compiled.
-- ---------------------------------------------------------------------------

-- PALADIN (6 steps): Divine Toll / Avenger's Shield / Shield of the Righteous
-- first, Judgment + Hammer of Wrath for Holy Power, cooldowns last.
local PAL_LIGHTSMITH = {
    { S("Shield of the Righteous"), S("Avenger's Shield"), S("Hammer of Wrath"), S("Judgment"), S("Hammer of the Righteous"), S("Blessed Hammer") },   -- 255 letters: shorter here   -- 4.6.2: SotR also in steps 1 and 3 (realsim: up 89 -> 99%)
    { S("Shield of the Righteous"), S("Hammer of Wrath"), S("Judgment"), S("Hammer of the Righteous"), S("Blessed Hammer"), S("Consecration", "c") },
    { S("Shield of the Righteous"), S("Consecration", "c"), S("Hammer of Wrath"), S("Judgment"), S("Hammer of the Righteous"), S("Blessed Hammer") },
    { S("Sacred Weapon", "p"), S("Avenger's Shield"), S("Hammer of the Righteous"), S("Blessed Hammer"), S("Consecration", "c") },
    { S("Holy Bulwark", "p"), S("Shield of the Righteous"), S("Hammer of the Righteous"), S("Blessed Hammer"), S("Consecration", "c") },
    { S("Avenging Wrath", "c"), S("Divine Toll", "c"), S("Hammer of the Righteous"), S("Blessed Hammer"), S("Consecration", "c") },
}
local PAL_TEMPLAR = {
    { S("Hammer of Light"), S("Hammer of Wrath"), S("Judgment"), S("Blessed Hammer"), S("Hammer of the Righteous"), S("Consecration", "c") },
    { S("Shield of the Righteous"), S("Avenger's Shield"), S("Judgment"), S("Blessed Hammer"), S("Hammer of the Righteous"), S("Consecration", "c") },
    { S("Hammer of Light"), S("Hammer of Wrath"), S("Blessed Hammer"), S("Hammer of the Righteous"), S("Consecration", "c") },
    { S("Consecration", "c"), S("Avenger's Shield"), S("Blessed Hammer"), S("Hammer of the Righteous") },
    { S("Shield of the Righteous"), S("Hammer of Wrath"), S("Judgment"), S("Blessed Hammer"), S("Hammer of the Righteous"), S("Consecration", "c") },   -- 5.6.1: during Avenging Wrath the game refuses "Judgment", it is Hammer of Wrath then
    { S("Avenging Wrath", "c"), S("Divine Toll", "c"), S("Blessed Hammer"), S("Hammer of the Righteous"), S("Consecration", "c") },
}

-- BREWMASTER (6 steps, Method Midnight): Blackout Kick first, Chi Burst, Keg Smash, Breath of Fire,
-- Niuzao + Exploding Keg in the cooldown step, Tiger Palm as the filler everywhere.
-- Mythic / Raid: NO Purifying Brew / Celestial Brew (you press them).
-- BREWMASTER. 4.4.0: Tiger Palm (25 Energy) as the filler of every step ate the Energy Keg Smash (40) needs: in the
-- sim Keg Smash fell to under 1 cast a minute. Now Keg Smash leads most steps and Tiger Palm is only in steps 3, 5, 6,
-- so the Energy pools for Keg Smash (Blackout Kick / Breath of Fire / Chi Burst cover the other steps).
local BREW_HARMONY = {
    { S("Blackout Kick"), S("Keg Smash"), S("Breath of Fire") },   -- 4.6.2-beta4: order D (RoninRetailSim press model)
    { S("Blackout Kick"), S("Keg Smash"), S("Breath of Fire"), S("Chi Burst") },   -- 4.6.2-beta4: order D (RoninRetailSim press model)
    { S("Purifying Brew", "c"), S("Tiger Palm"), S("Keg Smash"), S("Breath of Fire") },   -- 4.6.2-beta4: order D (RoninRetailSim press model)
    { S("Tiger Palm"), S("Blackout Kick"), S("Keg Smash"), S("Breath of Fire"), S("Touch of Death") },   -- 4.6.2-beta4: order D (RoninRetailSim press model)
    { S("Celestial Infusion", "c"), S("Keg Smash"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Invoke Niuzao, the Black Ox", "c"), S("Exploding Keg", "cp"), S("Tiger Palm") },
}
local BREW_SHADOPAN = {
    { S("Blackout Kick"), S("Keg Smash"), S("Breath of Fire") },   -- 4.6.2-beta4: order C (RoninRetailSim press model)
    { S("Breath of Fire"), S("Blackout Kick"), S("Keg Smash"), S("Chi Burst") },   -- 4.5.1: Breath of Fire first here (no Energy, 15 s cooldown): behind Keg Smash + Blackout Kick it almost never fired (player report)
    { S("Purifying Brew", "c"), S("Keg Smash"), S("Breath of Fire"), S("Tiger Palm") },
    { S("Tiger Palm"), S("Touch of Death"), S("Keg Smash"), S("Breath of Fire"), S("Blackout Kick") },   -- 4.6.2-beta4: order B (RoninRetailSim press model)
    { S("Blackout Kick"), S("Keg Smash"), S("Tiger Palm") },
    { S("Invoke Niuzao, the Black Ox", "c"), S("Exploding Keg", "cp"), S("Tiger Palm") },
}
-- 4.3.0 talents-first: the Mythic+ builds have no Exploding Keg (Raid builds do), so the Mythic+ / Delve /
-- Beginner lists drop it (Blackout Kick + Breath of Fire take its place, so that step never goes dead).
-- Niuzao then is the only cooldown, so CdFirst() puts that step at 2 by hand.
local function NoKeg(list)
    local o = {}
    for i, st in ipairs(list) do
        local n = {}
        local had = false
        for _, e in ipairs(st) do
            if e.spell == "Exploding Keg" then had = true
            else
                if had and e.spell == "Tiger Palm" then n[#n + 1] = S("Blackout Kick"); n[#n + 1] = S("Breath of Fire") end
                n[#n + 1] = e
            end
        end
        o[i] = n
    end
    return o
end
local function CdFirst(list)
    local o = {}
    for i, v in ipairs(list) do o[i] = v end
    local cd = table.remove(o)
    table.insert(o, 2, cd)
    return o
end
local BREW_HARMONY_M = NoKeg(BREW_HARMONY)
local BREW_SHADOPAN_M = NoKeg(BREW_SHADOPAN)

-- GUARDIAN DRUID (6 steps): Mangle / Thrash / Ironfur, Raze + Maul as the
-- rage spenders, Swipe as the filler.
-- 7 steps. Moonfire is the once-per-target castsequence (flag "s") and sits FIRST in
-- steps 1, 2 and 7: after it has been cast on a target it is stuck on "Null",
-- so it costs no GCD, and it can no longer be starved by Mangle / Thrash.
-- 5.6.1: once per target is right here: Galactic Guardian puts Moonfire on the target about 8 times a minute
-- (simulated, every build). Casting it again by hand cost up to 10 % damage.
local DRU_ELUNE = {
    { S("Ironfur"), S("Moonfire", "s"), S("Mangle"), S("Thrash"), S("Moonfire") },   -- 4.6.2: Ironfur also in steps 1-2 (realsim: up 64 -> 85%)
    { S("Ironfur"), S("Moonfire", "s"), S("Thrash"), S("Mangle"), S("Moonfire") },
    { S("Ironfur"), S("Mangle"), S("Thrash"), S("Moonfire") },
    { S("Thrash"), S("Mangle"), S("Moonfire") },
    { S("Maul"), S("Mangle"), S("Moonfire") },
    { S("Berserk", "c"), S("Lunar Beam", "c"), S("Red Moon", "c"), S("Moonfire") },   -- 4.4.0: Berserk (Incarnation through the override) was missing   -- 4.4: Fury of Elune is a Balance talent, not in the Guardian tree
    { S("Moonfire", "s"), S("Thrash"), S("Moonfire") },
}
local DRU_CLAW = {
    { S("Ironfur"), S("Moonfire", "s"), S("Mangle"), S("Thrash"), S("Swipe") },   -- 4.6.2: Ironfur also in step 1 (realsim: up 51 -> 84%, -2.5% damage)
    { S("Moonfire", "s"), S("Thrash"), S("Mangle"), S("Swipe") },
    { S("Ironfur"), S("Mangle"), S("Thrash"), S("Swipe") },
    { S("Ravage"), S("Thrash"), S("Swipe") },
    { S("Maul"), S("Mangle"), S("Swipe") },
    { S("Berserk", "c"), S("Lunar Beam", "c"), S("Ravage"), S("Raze"), S("Red Moon"), S("Swipe") },
    { S("Moonfire", "s"), S("Swipe") },
}

-- PROTECTION WARRIOR (6 steps): Shield Slam / Revenge core, Shield Block and
-- Ignore Pain as the rage sinks, cooldowns last, Revenge is the filler.
-- Thunder Blast / Thunder Clap is in steps 1-4 so it never sits ready.
local WAR_COLOSSUS = {
    { S("Shield Block"), S("Shield Slam"), S("Thunder Clap") },   -- 4.7.0: one on-GCD spell leads each step (RoninRetailSim press model): Shield Block 78 -> 94%, Ignore Pain 71 -> 96%
    { S("Demolish"), S("Thunder Clap"), S("Shield Slam") },
    { S("Ignore Pain"), S("Revenge"), S("Shield Slam") },
    { S("Shield Charge"), S("Thunder Clap"), S("Revenge") },
    { S("Thunder Clap"), S("Execute"), S("Revenge") },
    { S("Avatar", "c"), S("Demoralizing Shout", "c"), S("Ravager", "cp"), S("Thunder Clap"), S("Revenge") },
}
local WAR_THANE = {
    { S("Shield Block"), S("Shield Slam"), S("Thunder Blast"), S("Thunder Clap") },   -- 4.7.0: one on-GCD spell leads each step (RoninRetailSim press model): damage +5%, Ignore Pain 37 -> 80%
    { S("Thunder Blast"), S("Thunder Clap"), S("Shield Slam") },
    { S("Ignore Pain"), S("Revenge"), S("Shield Slam") },
    { S("Shield Charge"), S("Thunder Clap"), S("Revenge") },
    { S("Thunder Blast"), S("Thunder Clap"), S("Execute"), S("Revenge") },
    { S("Avatar", "c"), S("Demoralizing Shout", "c"), S("Ravager", "cp"), S("Thunder Clap"), S("Revenge") },
}

-- SAN'LAYN (RoninDK_Blood_Sanlayn): Marrowrend -> Heart Strike x2 as a castsequence (Bone Shield
-- refresh, then spend the runes) and Blood Boil -> Death Strike, plus Raise Dead on its own.
-- Dancing Rune Weapon and Vampiric Blood stay in your hands (big cooldowns).
-- 4.3.0 talents-first: Consumption is not in the top Mythic+ / Raid builds, so it is gone.
-- "Heart  Strike" has two spaces on purpose (so GSE cannot rewrite it as
-- Vampiric Strike). All castsequences reset after 4 s so they can never get stuck.
local DK_SANLAYN_AIO = {
    { S("Death Strike"), R("/castsequence reset=4 Marrowrend, Heart  Strike, Heart  Strike"), S("Blood Boil") },
    { R("/castsequence reset=4 Blood Boil, Death Strike"), S("Heart Strike") },
    { S("Death and Decay", "p"), S("Heart Strike"), S("Blood Boil") },
    { S("Dancing Rune Weapon", "c"), S("Raise Dead"), S("Heart Strike"), S("Blood Boil") },   -- 4.4.0: Dancing Rune Weapon was missing
    { R("/castsequence reset=4 Heart  Strike, Heart  Strike, Blood Boil"), S("Death Strike") },
    { S("Marrowrend"), S("Heart Strike"), S("Blood Boil") },
}
-- 4.6.2 (Ron1n combat logs 10 Dec 2026): Mythic+, Delve and Beginner keep Bone Shield up (Marrowrend before DnD); Raid keeps the old list.
local DK_SANLAYN_AIO_BS = {
    { S("Death Strike"), R("/castsequence reset=4 Marrowrend, Heart  Strike, Heart  Strike"), S("Blood Boil") },
    { R("/castsequence reset=4 Blood Boil, Death Strike"), S("Heart Strike") },
    { S("Death and Decay", "p"), S("Marrowrend"), S("Heart Strike"), S("Blood Boil") },   -- 4.6.2-beta2: DnD (a cooldown) first, then Marrowrend before Heart Strike: in game a spell that fails for RESOURCES ends the press (beta1 never cast DnD)
    { S("Dancing Rune Weapon", "c"), S("Raise Dead"), S("Heart Strike"), S("Blood Boil") },   -- 4.4.0: Dancing Rune Weapon was missing
    { R("/castsequence reset=4 Heart  Strike, Heart  Strike, Blood Boil"), S("Death Strike") },
    { S("Marrowrend"), S("Heart Strike"), S("Blood Boil") },
}

-- DEATHBRINGER in the same castsequence style (Reaper's Mark instead of Raise
-- Dead's slot priority; plain "Heart Strike" because Deathbringer has no
-- Vampiric Strike override).
local DK_DEATHBRINGER_CS = {
    { S("Death Strike"), R("/castsequence reset=4 Marrowrend, Heart Strike, Heart Strike"), S("Blood Boil") },
    { R("/castsequence reset=4 Blood Boil, Death Strike"), S("Heart Strike") },
    { S("Death and Decay", "p"), S("Heart Strike"), S("Blood Boil") },
    { S("Reaper's Mark"), S("Heart Strike"), S("Blood Boil") },
    { R("/castsequence reset=4 Heart Strike, Heart Strike, Blood Boil"), S("Death Strike") },
    { S("Dancing Rune Weapon", "c"), S("Raise Dead"), S("Marrowrend"), S("Heart Strike") },
}
local DK_DEATHBRINGER_CS_BS = {
    { S("Death Strike"), R("/castsequence reset=4 Marrowrend, Heart Strike, Heart Strike"), S("Blood Boil") },
    { R("/castsequence reset=4 Blood Boil, Death Strike"), S("Heart Strike") },
    { S("Death and Decay", "p"), S("Marrowrend"), S("Heart Strike"), S("Blood Boil") },   -- 4.6.2-beta2: DnD (a cooldown) first, then Marrowrend before Heart Strike: in game a spell that fails for RESOURCES ends the press (beta1 never cast DnD)
    { S("Reaper's Mark"), S("Heart Strike"), S("Blood Boil") },
    { R("/castsequence reset=4 Heart Strike, Heart Strike, Blood Boil"), S("Death Strike") },
    { S("Dancing Rune Weapon", "c"), S("Raise Dead"), S("Marrowrend"), S("Heart Strike") },
}

-- VENGEANCE (Method Midnight + Blizzard assistant priority as plain ladders, no castsequences: they
-- stalled on Spirit Bomb / Fracture charges). Order in every step: cooldown > Spirit Bomb > FRACTURE >
-- Soul Cleave (4.4.0: Soul Cleave before Fracture spent every 35 Fury, so in game Fracture
-- almost never fired; Fracture first only uses its 2 charges, Soul Cleave takes every other GCD).
-- Spirit Bomb (40 Fury + Soul Fragments) ALWAYS before Soul Cleave (30 Fury, eats 2 fragments), or it never fires.
-- Midnight: Fracture overrides Demon's Bite for Vengeance (Shear is gone). /cast Demon's Bite after Fracture casts
-- Fracture through the override when /cast Fracture does not resolve. Spirit Bomb has a 25 s cooldown, Soul Cleave 35 Fury.
-- Fiery Brand + Fel Devastation + Soul Carver together in the cooldown step (Brand first).
-- Fel Devastation is protected by the /stopmacro [channeling:Fel Devastation] line.
local DH_CS_ALDRACHI = {
    { S("Demon Spikes", "c"), S("Reaver's Glaive"), S("Soul Cleave"), S("Spirit Bomb"), S("Fracture"), S("Throw Glaive") },   -- 4.6.2-beta4: order B (RoninRetailSim press model)
    { S("Sigil of Spite", "p"), S("Soul Carver"), S("Spirit Bomb"), S("Fracture"), S("Demon's Bite"), S("Soul Cleave"), S("Throw Glaive") },
    { S("Fracture"), S("Spirit Bomb"), S("Immolation Aura"), S("Soul Cleave"), S("Sigil of Flame", "p"), S("Demon's Bite") },   -- 4.6.2-beta4: order C (RoninRetailSim press model)
    { S("Immolation Aura"), S("Sigil of Flame", "p"), S("Felblade"), S("Fracture"), S("Demon's Bite"), S("Soul Cleave"), S("Throw Glaive") },   -- 4.4.3: Sigil of Flame waited (rotation review)
    { S("Demon Spikes", "c"), S("Fracture"), S("Soul Cleave"), S("Throw Glaive"), S("Demon's Bite"), S("Felblade"), S("Spirit Bomb") },   -- 4.6.2-beta4: order C (RoninRetailSim press model)
    { S("Metamorphosis", "c"), S("Fiery Brand", "c"), S("Fel Devastation", "c"), S("Soul Carver", "c"), S("Felblade"), S("Fracture") },   -- 4.6.1: Meta in (255 letters: Throw Glaive out here)
}
local DH_CS_ANNIHILATOR = {
    { S("Demon Spikes", "c"), S("Soul Cleave"), S("Immolation Aura"), S("Spirit Bomb"), S("Fracture"), S("Throw Glaive") },   -- 4.6.2-beta4: order B (RoninRetailSim press model)
    { S("Soul Carver"), S("Sigil of Spite", "p"), S("Spirit Bomb"), S("Fracture"), S("Demon's Bite"), S("Soul Cleave"), S("Felblade"), S("Throw Glaive") },
    { S("Sigil of Flame", "p"), S("Spirit Bomb"), S("Soul Cleave"), S("Fracture"), S("Demon's Bite"), S("Felblade"), S("Throw Glaive") },
    { S("Fracture"), S("Throw Glaive"), S("Felblade"), S("Spirit Bomb"), S("Demon's Bite"), S("Soul Cleave"), S("Immolation Aura") },   -- 4.6.2-beta4: order C (RoninRetailSim press model)
    { S("Demon Spikes", "c"), S("Spirit Bomb"), S("Soul Cleave"), S("Fracture"), S("Demon's Bite"), S("Felblade"), S("Throw Glaive") },
    { S("Metamorphosis", "c"), S("Fiery Brand", "c"), S("Fel Devastation", "c"), S("Felblade"), S("Throw Glaive"), S("Fracture") },
}
-- 4.3.0 talents-first: Soul Carver is in the Raid builds only (top Mythic+ players skip it).
local function Without(list, spell)
    local o = {}
    for i, st in ipairs(list) do
        local n = {}
        for _, e in ipairs(st) do if e.spell ~= spell then n[#n + 1] = e end end
        o[i] = n
    end
    return o
end
local DH_CS_ALDRACHI_M = Without(DH_CS_ALDRACHI, "Soul Carver")
local DH_CS_ANNIHILATOR_M = Without(DH_CS_ANNIHILATOR, "Soul Carver")

-- "Beginner" version (4th, pick it by hand) for every class: the same steps plus ONE
-- extra step (3rd) with ONE defensive (off-GCD defensives would all fire together), so a new player can just press and go.
local function Beginner(list, def)
    local o = {}
    for i, v in ipairs(list) do o[i] = v end
    table.insert(o, 3, def)
    return o
end
local DEF_PAL  = { S("Ardent Defender", "c"), S("Hammer of Wrath"), S("Judgment"), S("Hammer of the Righteous"), S("Blessed Hammer") }
local DEF_DRU  = { S("Barkskin", "c"), S("Mangle"), S("Thrash"), S("Swipe") }
local DEF_WAR  = { S("Shield Wall", "c"), S("Shield Slam"), S("Thunder Clap"), S("Revenge") }
local DEF_DH   = { S("Fiery Brand", "c"), S("Fracture"), S("Demon's Bite"), S("Soul Cleave"), S("Throw Glaive") }      -- Leveling only
local DEF_DH_ALD = { S("Metamorphosis", "c"), S("Spirit Bomb"), S("Fracture"), S("Demon's Bite"), S("Soul Cleave") }
local DEF_DH_ANN = { S("Demon Spikes", "c"), S("Spirit Bomb"), S("Fracture"), S("Demon's Bite"), S("Soul Cleave") }
local DEF_BREW = { S("Celestial Brew", "c"), S("Celestial Infusion", "c"), S("Blackout Kick"), S("Breath of Fire"), S("Tiger Palm") }
local DEF_DK   = { S("Vampiric Blood", "c"), S("Heart Strike"), S("Blood Boil") }

Ronin.RetailSequences = {
    RoninPaladin_Lightsmith     = Seq("RoninPaladin_Lightsmith",     66,  PALADIN,     PAL_LIGHTSMITH,  PAL_LIGHTSMITH,  nil, Beginner(PAL_LIGHTSMITH, DEF_PAL), DEF_PAL),
    RoninPaladin_Templar        = Seq("RoninPaladin_Templar",        66,  PALADIN,     PAL_TEMPLAR,     PAL_TEMPLAR,     nil, Beginner(PAL_TEMPLAR, DEF_PAL), DEF_PAL),
    RoninBrewmaster_Harmony     = Seq("RoninBrewmaster_Harmony",     268, BREWMASTER,  CdFirst(BREW_HARMONY_M),  BREW_HARMONY,  CdFirst(BREW_HARMONY_M),  Beginner(BREW_HARMONY_M, DEF_BREW), DEF_BREW),
    RoninBrewmaster_ShadoPan    = Seq("RoninBrewmaster_ShadoPan",    268, BREWMASTER,  CdFirst(BREW_SHADOPAN_M), BREW_SHADOPAN, CdFirst(BREW_SHADOPAN_M), Beginner(BREW_SHADOPAN_M, DEF_BREW), DEF_BREW),
    RoninDruid_Elune            = Seq("RoninDruid_Elune",            104, DRUID,       DRU_ELUNE,       DRU_ELUNE,       nil, Beginner(DRU_ELUNE, DEF_DRU), DEF_DRU),
    RoninDruid_Claw             = Seq("RoninDruid_Claw",             104, DRUID,       DRU_CLAW,        DRU_CLAW,        nil, Beginner(DRU_CLAW, DEF_DRU), DEF_DRU),
    RoninWarrior_Thane          = Seq("RoninWarrior_Thane",          73,  WARRIOR,     WAR_THANE,       WAR_THANE,       nil, Beginner(WAR_THANE, DEF_WAR), DEF_WAR),
    RoninWarrior_Colossus       = Seq("RoninWarrior_Colossus",       73,  WARRIOR,     WAR_COLOSSUS,    WAR_COLOSSUS,    nil, Beginner(WAR_COLOSSUS, DEF_WAR), DEF_WAR),
    RoninDH_Vengeance_Aldrachi    = Seq("RoninDH_Vengeance_Aldrachi",    581, DEMONHUNTER, DH_CS_ALDRACHI_M,    DH_CS_ALDRACHI,    nil, Beginner(DH_CS_ALDRACHI_M, DEF_DH_ALD), DEF_DH_ALD),
    RoninDH_Vengeance_Annihil     = Seq("RoninDH_Vengeance_Annihil", 581, DEMONHUNTER, DH_CS_ANNIHILATOR_M, DH_CS_ANNIHILATOR, nil, Beginner(DH_CS_ANNIHILATOR_M, DEF_DH_ANN), DEF_DH_ANN),
    RoninDK_Blood_Deathbringer = Seq("RoninDK_Blood_Deathbringer", 250, DEATHKNIGHT, DK_DEATHBRINGER_CS_BS, DK_DEATHBRINGER_CS, nil, Beginner(DK_DEATHBRINGER_CS_BS, DEF_DK), DEF_DK),
    RoninDK_Blood_Sanlayn      = Seq("RoninDK_Blood_Sanlayn",       250, DEATHKNIGHT, DK_SANLAYN_AIO_BS, DK_SANLAYN_AIO, nil, Beginner(DK_SANLAYN_AIO_BS, DEF_DK), DEF_DK),
}

-- ---------------------------------------------------------------------------
-- "Leveling" version (5th, pick it by hand in GSE): only the basic spells every
-- spec learns on the way to the level cap, no hero talents needed. The big
-- defensives are in step 3 like the Beginner version, so a new tank can level
-- and quest with one button. Spells you have not learned yet are skipped.
-- ---------------------------------------------------------------------------
local LV_PAL = {
    { S("Avenger's Shield"), S("Judgment"), S("Shield of the Righteous"), S("Hammer of the Righteous"), S("Blessed Hammer"), S("Consecration", "c") },
    { S("Hammer of Wrath"), S("Judgment"), S("Hammer of the Righteous"), S("Blessed Hammer"), S("Crusader Strike"), S("Consecration", "c") },
    { S("Consecration", "c"), S("Hammer of Wrath"), S("Judgment"), S("Hammer of the Righteous"), S("Blessed Hammer") },
}
local LV_DRU = {
    { S("Mangle"), S("Thrash"), S("Moonfire") },
    { S("Ironfur"), S("Mangle"), S("Swipe") },
    { S("Maul"), S("Thrash"), S("Swipe") },
}
local LV_WAR = {
    { S("Shield Slam"), S("Thunder Clap"), S("Revenge"), S("Devastate"), S("Shield Charge") },
    { S("Shield Block"), S("Thunder Clap"), S("Revenge"), S("Devastate"), S("Shield Charge") },
    { S("Execute"), S("Shield Charge"), S("Thunder Clap"), S("Devastate"), S("Revenge") },
}
local LV_BREW = {
    { S("Keg Smash"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Breath of Fire"), S("Blackout Kick"), S("Tiger Palm") },
    { S("Chi Burst"), S("Spinning Crane Kick"), S("Tiger Palm") },
}
local LV_DH = {
    { S("Spirit Bomb"), S("Fracture"), S("Demon's Bite"), S("Soul Cleave"), S("Felblade"), S("Throw Glaive") },   -- 4.6.1: Felblade + Throw Glaive end every step (no dead presses)
    { S("Immolation Aura"), S("Sigil of Flame", "p"), S("Fracture"), S("Demon's Bite"), S("Soul Cleave"), S("Throw Glaive") },
    { S("Fel Devastation"), S("Spirit Bomb"), S("Fracture"), S("Demon's Bite"), S("Soul Cleave"), S("Throw Glaive") },
    { S("Fel Devastation", "c"), S("Felblade"), S("Fracture"), S("Demon's Bite"), S("Soul Cleave"), S("Throw Glaive") },
}
local LV_DK = {
    { S("Marrowrend"), S("Heart Strike"), S("Blood Boil") },
    { S("Death Strike"), S("Heart Strike"), S("Blood Boil") },
    { S("Death and Decay", "p"), S("Blood Boil"), S("Heart Strike") },
}
local LEVELING = {
    RoninPaladin_Lightsmith = { PALADIN, LV_PAL, DEF_PAL },  RoninPaladin_Templar = { PALADIN, LV_PAL, DEF_PAL },
    RoninBrewmaster_Harmony = { BREWMASTER, LV_BREW, nil },  RoninBrewmaster_ShadoPan = { BREWMASTER, LV_BREW, nil },
    RoninDruid_Elune = { DRUID, LV_DRU, DEF_DRU },           RoninDruid_Claw = { DRUID, LV_DRU, DEF_DRU },
    RoninWarrior_Thane = { WARRIOR, LV_WAR, DEF_WAR },       RoninWarrior_Colossus = { WARRIOR, LV_WAR, DEF_WAR },
    RoninDH_Vengeance_Aldrachi = { DEMONHUNTER, LV_DH, DEF_DH }, RoninDH_Vengeance_Annihil = { DEMONHUNTER, LV_DH, DEF_DH },
    RoninDK_Blood_Deathbringer = { DEATHKNIGHT, LV_DK, DEF_DK }, RoninDK_Blood_Sanlayn = { DEATHKNIGHT, LV_DK, DEF_DK },
}
local BREW_DEF = DEF_BREW
for name, x in pairs(LEVELING) do
    local list = x[3] and Beginner(x[2], x[3]) or Beginner(x[2], BREW_DEF)
    Ronin.KEYSPEC = SPEC_OF[name]
    Ronin.RetailSequences[name].Versions[5] = { Label = "Leveling", Actions = BuildActions("group", x[1], list), InbuiltVariables = { Combat = true } }
end
