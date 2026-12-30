--[[
    What you have, and nothing else (29 December 2026, Ron1n: do not show a player what he does not have yet).
    Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
    WoW: Forever: a step, the Kata page, the Check and the Class Guide ask here. A spell you learn later is not there until you learn it, and then it comes by itself.
    Ronin.LEARN = { [first rank] = the level it can be learned }, Ronin.FORM = { [first rank] = "bear" or "cat" }, Ronin.TALENT = no trainer has it: made by late.py.
]]
local _, Ronin = ...
local S, mem, ready = {}, {}, nil
Ronin.Skill = S
local function Tag() return type(UnitClass) == "function" and select(2, UnitClass("player")) or "?" end
local function Level() return type(UnitLevel) == "function" and tonumber(UnitLevel("player")) or 60 end
local function Seen() local p = Ronin.Play.DB(); if type(p.seen) ~= "table" then p.seen = {} end; local w = Ronin.Play.Who(); if type(p.seen[w]) ~= "table" then p.seen[w] = {} end; return p.seen[w] end
function S.Form() return Tag() == "DRUID" and Ronin.DruidForm and Ronin.DruidForm() or nil end
-- true: you have it. false: you do not. nil: the game does not say (a Bear spell while you are a Cat, and Ronin never saw you as a Bear)
function S.Has(id)
    id = tonumber(id); if not id or Ronin.Kit.IsRetail() then return true end
    if mem[id] ~= nil then if mem[id] == 0 then return nil end return mem[id] end
    local yes, form = Ronin.Known(id) and true or false, Ronin.FORM[id]
    if form then                                    -- the game hides Bear spells outside Bear Form and Cat spells outside Cat Form: what Ronin saw in the right form counts
        local seen = Seen()
        if yes then seen[id] = true elseif S.Form() == form then seen[id] = nil
        elseif seen[id] then yes = true
        elseif Level() >= (Ronin.LEARN[id] or 1) then yes = nil end
    end
    if yes == nil then mem[id] = 0 else mem[id] = yes end
    return yes
end
function S.Forget() mem = {}; ready = nil end
-- right after the login the game does not know your spells for a moment: then nothing is taken away
function S.Ready()
    if ready == nil then ready = false; for id in pairs(Ronin.LEARN) do if Ronin.Known(id) then ready = true break end end end
    return ready
end
-- surely not yours: the game says no, and your level says no. What Ronin plays is only this strict; what it shows follows the game alone.
local function Never(id) return S.Has(id) == false and Level() < (Ronin.LEARN[id] or 0) end
local function Not(id) return S.Has(id) == false end
-- your trainer has it for your level, and you did not learn it
function S.Waits(id) return S.Ready() and Not(id) and not Ronin.TALENT[id] and Ronin.LEARN[id] ~= nil and Level() >= Ronin.LEARN[id] end

local function Id(token) return tonumber((token:gsub("^[%s!]+", ""):gsub("%s+$", ""))) end
local SEAL = { [20154] = true, [1311649] = true, [20375] = true }      -- Righteousness, Fury, Command
-- A damage over time spell whose filler is a talent you did not take (Corruption, Wrack): alone in its row it would come with every press, over itself. So the row gets the filler
-- you do have: the next plain spell of the same step (30 Dec 2026: a Warlock from 40 on without Wrack or Incinerate never got a Shadow Bolt; 30 seconds +10 to +24 %).
local DOT = { [172] = 2, [980] = 1, [348] = 1 }
local function Filler(id, later)
    for l in (later or ""):gmatch("[^\n]+") do local c, n = l:match("^/cast%s+(%b[])%s*(%d+)%s*$"); n = tonumber(n); if n and c == "[nomod]" and n ~= id and S.Has(n) == true then return n end end
end
local function Row(body, later)                      -- "reset=target/30 1822, 1082, 1079" without the spells you do not have: a row stands still at them
    local head, list = body:match("^(%s*%b[]%s*reset=%S+%s+)(.*)$")
    if not head then head, list = body:match("^(%s*%b[]%s*)(.*)$") end
    if not head then head, list = body:match("^(%s*reset=%S+%s+)(.*)$") end
    if not head then head, list = "", body end
    local keep, spells, gone = {}, 0, false
    for raw in list:gmatch("[^,]+") do
        local t = raw:gsub("^%s+", ""):gsub("%s+$", ""); local id = Id(t)
        if id and Not(id) then gone = true else keep[#keep + 1] = t; if t:lower() ~= "null" then spells = spells + 1 end end
    end
    if spells == 0 then return nil end
    if gone and #keep == 1 and SEAL[Id(keep[1])] then keep[2] = "null" end      -- Paladin 1 to 5: a seal and nothing after it would come with every press and drink your mana. Once in a fight is enough.
    if gone and #keep == 1 and DOT[Id(keep[1])] then local n = Filler(Id(keep[1]), later); for _ = 1, n and DOT[Id(keep[1])] or 0 do keep[#keep + 1] = tostring(n) end; if n then return head .. table.concat(keep, ", "), true end end
    return gone and head .. table.concat(keep, ", ") or body
end
local function Mod(c) return c:find("[%[,]mod:") ~= nil end
-- one step for you: returns the text, and whether a plain press still plays something. show = for the eyes
function S.Strip(text, show)
    if Ronin.Kit.IsRetail() or not S.Ready() then return text, true end
    local no, out, plays = show and Not or Never, {}, false
    for raw, at in (text .. "\n"):gmatch("(.-)\n()") do
        local line = raw; local cmd, body = line:match("^/(%a+)%s+(.*)$")
        if cmd == "castsequence" then
            local b, filled = Row(body, text:sub(at)); if filled then no = Not end      -- the talent he does not have is not named again behind it: German names need the room
            line = b and "/castsequence " .. b or ""; if b and not Mod(b) then plays = true end
        elseif cmd == "cast" then
            local part, bad, free = {}, {}, true
            for c in (body .. ";"):gmatch("([^;]*);") do part[#part + 1] = c; local id = Id((c:gsub("%b[]", ""))); bad[#part] = id ~= nil and no(id) end
            -- a part goes only when no other part would jump in for it: at the end, or when all behind it hang on Shift, Ctrl or Alt
            for i = #part, 1, -1 do
                if bad[i] and (free or show) then table.remove(part, i); table.remove(bad, i) elseif not Mod(part[i]) then free = false end
            end
            line = #part > 0 and "/cast " .. table.concat(part, ";"):gsub("^%s+", "") or ""
            for i, c in ipairs(part) do if not bad[i] and not Mod(c) and not c:find("noform", 1, true) and not c:find("nostance", 1, true) and not c:find("nopet", 1, true) then plays = true end end
        end
        if line ~= "" then out[#out + 1] = line end
    end
    return table.concat(out, "\n"), plays
end
-- a whole round for you: steps that would do nothing for you are not in it
-- Ronin.ROUND (rows.lua, written by sim/rows.py): the same steps, in the order that is best with exactly these spells. The mark is worked out from the steps themselves:
-- one letter different, and the order of the macro is played as before. An entry can bring a step of its own for a spell the macro did not have (Slam from 20).
function S.Mark(texts) local h = 7; for _, t in ipairs(texts) do for i = 1, #t do h = (h * 31 + t:byte(i)) % 2147483647 end h = (h * 31 + 10) % 2147483647 end return h end
local function Round(key, list, text)               -- list = the steps that stay, text[step] = how it reads for you
    local r = key and Ronin.ROUND and Ronin.ROUND[key]; if not r then return list end
    local steps, words, seen, new = {}, {}, {}, {}
    for _, t in ipairs(list) do local x = text[t]; if not seen[x] then seen[x] = true; steps[#steps + 1] = t; words[#words + 1] = x end end
    local o; for _, e in ipairs(r[S.Mark(words)] or {}) do if not o and (not e[1] or S.Has(e[1]) == true) then o = e[2]; for _, t in ipairs(e[3] or {}) do steps[#steps + 1] = t; text[t] = t end end end
    if not o then return list end
    for i = 1, #o do local t = steps[o:byte(i) - 64]; if not t then return list end new[i] = t end
    return new
end
function S.Row(order, show, key)
    if Ronin.Kit.IsRetail() then return order end
    local list, text, out, eyes = {}, {}, {}, {}
    for _, t in ipairs(order) do
        if text[t] == nil then local x, plays = S.Strip(t); text[t] = plays and x or false end
        if text[t] then list[#list + 1] = t end
    end
    if #list == 0 and not show then return order end
    for _, t in ipairs(Round(key, list, text)) do
        if not show then out[#out + 1] = text[t]
        else if eyes[t] == nil then local x, plays = S.Strip(t, true); eyes[t] = plays and x or false end; if eyes[t] then out[#out + 1] = eyes[t] end end
    end
    return out
end
-- the same spells as before? Then nothing has to be worked out again.
local ids
function S.Sign()
    if not ids then ids = {}; for id in pairs(Ronin.LEARN) do ids[#ids + 1] = id end; table.sort(ids) end
    local t = { tostring(Level()) }
    for _, id in ipairs(ids) do local h = S.Has(id); t[#t + 1] = h and "1" or h == nil and "?" or "0" end
    return table.concat(t)
end
-- the spells of a macro on your level, first rank numbers, in the order they come
function S.Spells(key)
    local out, seen = {}, {}
    for _, t in ipairs(Ronin.Play.Raw(key)) do local list = {}; Ronin.MacroSpells(t, list, {}); for _, x in ipairs(list) do local id = tonumber(x); if id and not seen[id] then seen[id] = true; out[#out + 1] = id end end end
    return out
end
-- does one of these macros have a spell that comes with a later level?
function S.More(rows) if Ronin.Kit.IsRetail() or not S.Ready() then return false end; for _, r in ipairs(rows or {}) do if r.kind ~= "pvp" then for _, id in ipairs(S.Spells(r.key)) do if Never(id) then return true end end end end return false end
