--[[
    Kata Builder: your own macros (29 December 2026).
    Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
    You build it yourself: a new Kata is empty, you click your own spells into its steps. Nothing of ours is in it (Ron1n, 29 December 2026).
    One click on a spell is the next press. A press can also be a row (castsequence) with its own reset.
    A Kata is { id, slot, name, class, spec, style, steps, opt }. A step is the text of one press with spell numbers, so it works in every language; opt holds what
    stands in every press: opt.shift, opt.ctrl, opt.alt = a spell for this key, opt.find = look for a target, opt.hit = start your attack.
]]
local _, Ronin = ...
local KT = { MAX = 3, STEPS = 40 }
Ronin.Katas = KT
local OKCMD = { cast = 1, castsequence = 1, use = 1, startattack = 1, stopattack = 1, targetenemy = 1, petattack = 1, petassist = 1, cancelform = 1, stopcasting = 1, stopmacro = 1, cancelaura = 1, petdefensive = 1, petfollow = 1 }

---------------------------------------------------------------- what may stand in a step: the fight and nothing else
function KT.Safe(text)
    if type(text) == "string" then text = text:gsub("^#e?%d%d?\n", "") end          -- how often a block comes, see KT.Often
    if type(text) ~= "string" or text == "" or #text > 600 or text:find("[%c|]") and text:gsub("\n", ""):find("[%c|]") then return false end
    for line in (text .. "\n"):gmatch("(.-)\n") do
        local cmd = line:match("^/(%a+)$") or line:match("^/(%a+)[%s%[]"); if not cmd or not OKCMD[cmd] then return false, line end
    end
    return true
end
-- 24 letters, and a letter of any language stays whole
local function Clean(name) name = tostring(name or ""):gsub("[%c|]", ""); local n, out = 0, {}; for c in name:gmatch("[%z\1-\127\194-\244][\128-\191]*") do n = n + 1; if n <= 24 then out[n] = c end end; name = table.concat(out):gsub("^%s+", ""):gsub("%s+$", ""); return name ~= "" and name or "My Kata" end
KT.Clean = Clean
local function Mine() local _, tag = UnitClass("player"); return tag, Ronin.Kit.IsRetail() and (tonumber((Ronin.Kit.PlayerSpec())) or 0) or 0 end
local function All() local p = Ronin.Play.DB(); if type(p.katas) ~= "table" then p.katas = {} end; return p.katas end
function KT.List()
    local tag, spec = Mine(); local out = {}
    for _, k in ipairs(All()) do if k.class == tag and k.spec == spec and k.world == (Ronin.Kit.IsRetail() and "retail" or "forever") then out[#out + 1] = k end end
    table.sort(out, function(a, b) return a.slot < b.slot end); return out
end
local function Put(k)
    local tag, spec = Mine(); local l, used = KT.List(), {}; if #l >= KT.MAX then return nil, "You have " .. KT.MAX .. " Katas for this spec. Delete one first." end
    for _, x in ipairs(l) do used[x.slot] = true end; local s = 1; while used[s] do s = s + 1 end
    local a, id = All(), 1; for _, x in ipairs(a) do id = math.max(id, (tonumber(x.id) or 0) + 1) end
    k.id, k.slot, k.class, k.spec, k.world = id, s, tag, spec, Ronin.Kit.IsRetail() and "retail" or "forever"; a[#a + 1] = k; Ronin.Play.Load(); return k
end
function KT.New(name) return Put({ name = Clean(name), style = "row", steps = { "" }, opt = {} }) end      -- empty: the player builds it
function KT.Delete(k) local l = Ronin.Kit.DB().log; if type(l) == "table" then l["MyKata" .. k.slot] = nil end; for i, x in ipairs(All()) do if x == k then table.remove(All(), i) break end end; local keys = Ronin.Play.Keys(); keys["k" .. k.id] = nil; Ronin.Play.Load() end
local MODS = { "shift", "ctrl", "alt" }
local function Up(m) return (m:gsub("^%l", string.upper)) end
local function Opt(k) if type(k.opt) ~= "table" then k.opt = {} end; return k.opt end
KT.Opt, KT.MODS, KT.Up = Opt, MODS, Up
local SHAPE = { [768] = true, [5487] = true, [9634] = true, [24858] = true, [71] = true, [2457] = true, [2458] = true, [15473] = true, [232698] = true }      -- pressing it again must not take you out of it

---------------------------------------------------------------- one step: a spell, or a row of spells that come one after the other (the game calls it castsequence)
-- { kind = "spell" | "row" | "raw" | "empty", ids = { number or "t13" }, where = "enemy" | "me" | "friend" | "cursor", target, fight = the row starts again, secs, once }
KT.WHERE = { "enemy", "me", "friend", "cursor" }
local WHERE = { enemy = "", me = "[@player] ", friend = "[@mouseover,help,nodead][help,nodead][@player] ", cursor = "[@cursor] " }
-- "#3\n..." = three times in a row, "#e4\n..." = again and again, every 4th press
function KT.Often(text) local e, n, body = tostring(text or ""):match("^#(e?)(%d+)\n(.*)$"); if not n then return nil, nil, text or "" end; n = tonumber(n); if e == "e" then return nil, math.max(2, math.min(20, n)), body end; return n > 1 and math.min(20, n) or nil, nil, body end
local function Prefix(st) return st.every and "#e" .. st.every .. "\n" or st.n and st.n > 1 and "#" .. st.n .. "\n" or "" end
local function Main(text)
    local slot = text:match("^/use %[combat%] (1[34])$"); if slot then return { kind = "spell", ids = { "t" .. slot }, where = "enemy" } end
    local cmd, body = text:match("^/(%a+) ([^\n]+)$")
    if cmd == "cast" or cmd == "castsequence" then
        for _, w in ipairs({ "me", "friend", "cursor", "enemy" }) do
            local head = WHERE[w]
            if body:sub(1, #head) == head then
                local rest, st = body:sub(#head + 1), { where = w, ids = {} }
                if cmd == "cast" then local id = tonumber(rest:match("^!?(%d+)$")); if id then st.kind = "spell"; st.ids[1] = id; return st end
                else
                    local r, list = rest:match("^reset=(%S+) (.+)$"); list = list or rest; st.kind = "row"
                    for x in ((r or "") .. "/"):gmatch("(.-)/") do if x == "target" then st.target = true elseif x == "combat" then st.fight = true elseif tonumber(x) then st.secs = tonumber(x) elseif x ~= "" then st.kind = "raw" end end
                    for x in (list .. ","):gmatch("%s*(.-)%s*,") do local id = tonumber(x:match("^!?(%d+)$")); if id then st.ids[#st.ids + 1] = id elseif x:lower() == "null" then st.once = true else st.kind = "raw" end end
                    if st.kind == "row" then return st end
                end
                break
            end
        end
    end
end
function KT.Step(text)
    local n, every, body = KT.Often(text); if not body:find("/%a") then return { kind = "empty", ids = {}, where = "enemy" } end
    local lines, also = {}, {}; for l in (body .. "\n"):gmatch("(.-)\n") do if l ~= "" then lines[#lines + 1] = l end end
    local st = Main(lines[#lines])
    for i = 1, #lines - 1 do local id = tonumber(lines[i]:match("^/cast !?(%d+)$")) or lines[i]:match("^/use %[combat%] 1[34]$") and "t" .. lines[i]:sub(-2); if id and #also < 3 then also[#also + 1] = id else st = nil end end
    st = st or { kind = "raw", ids = {}, where = "enemy", body = body }; if #also > 0 and st.kind ~= "raw" then st.also = also end; st.n, st.every = n, every; return st
end
function KT.Text(st)
    if st.kind == "raw" then return st.body and Prefix(st) .. st.body or "" end
    if st.kind == "empty" or #st.ids == 0 then return "" end
    local function Tok(id) return (SHAPE[id] and "!" or "") .. id end
    local out = {}; local function One_(id) local slot = tostring(id):match("^t(1[34])$"); return slot and "/use [combat] " .. slot end
    for _, id in ipairs(st.also or {}) do out[#out + 1] = One_(id) or "/cast " .. Tok(id) end
    if st.kind ~= "row" then out[#out + 1] = One_(st.ids[1]) or "/cast " .. WHERE[st.where or "enemy"] .. Tok(st.ids[1])
    else
        local r, l = {}, {}; if st.target then r[#r + 1] = "target" end; if st.fight then r[#r + 1] = "combat" end; if st.secs then r[#r + 1] = tostring(st.secs) end
        for i, id in ipairs(st.ids) do l[i] = Tok(id) end; if st.once then l[#l + 1] = "null" end
        out[#out + 1] = "/castsequence " .. WHERE[st.where or "enemy"] .. (#r > 0 and "reset=" .. table.concat(r, "/") .. " " or "") .. table.concat(l, ", ")
    end
    return Prefix(st) .. table.concat(out, "\n")
end
local function Plain(line)     -- the same line, but only while no Shift, Ctrl or Alt is held
    local cmd, body = line:match("^(/%a+) (.*)$"); if not cmd or cmd ~= "/cast" and cmd ~= "/castsequence" and cmd ~= "/use" or body:find("mod", 1, true) then return line end
    local conds, rest = "", body; while rest:match("^%b[]") do local c = rest:match("^%b[]"); conds = conds .. c:sub(1, -2) .. (c == "[]" and "" or ",") .. "nomod]"; rest = rest:sub(#c + 1) end
    return cmd .. " " .. (conds ~= "" and conds or "[nomod]") .. " " .. rest:gsub("^%s+", "")
end
function KT.Press(k, i)        -- the whole text of one press: what stands in every press, then this step
    local o, t, mod = Opt(k), {}, false
    if o.find then t[1] = "/targetenemy [noexists][dead]" end; if o.hit then t[#t + 1] = "/startattack" end
    for _, m in ipairs(MODS) do if o[m] then mod = true; t[#t + 1] = "/cast [mod:" .. m .. "] " .. o[m] end end
    for l in (k.steps[i] .. "\n"):gmatch("(.-)\n") do if l ~= "" and l:sub(1, 1) ~= "#" then t[#t + 1] = mod and Plain(l) or l end end
    return table.concat(t, "\n")
end
function KT.Order(k)           -- the presses of one round, and which block each of them is; an empty block is no press
    local text, plain, again = {}, {}, {}
    for i = 1, #k.steps do if k.steps[i]:find("/%a") then text[i] = KT.Press(k, i); local n, every = KT.Often(k.steps[i]); if every then again[#again + 1] = { i, every } else plain[#plain + 1] = { i, n or 1 } end end end
    if #plain == 0 then for _, e in ipairs(again) do plain[#plain + 1] = { e[1], 1 } end; again = {} end
    local row = {}; local function add(x) for _ = 1, x[2] do row[#row + 1] = x[1] end end
    if k.style == "first" then for a = 1, #plain do for i = 1, a do add(plain[i]) end end else for _, x in ipairs(plain) do add(x) end end
    for _, e in ipairs(again) do                                    -- the round grows until "every 4th press" is also true where it begins again
        local gap, long = e[2] - 1, #row; local a, b = long, gap; while b > 0 do a, b = b, a % b end; local rounds = math.max(1, math.floor(gap / a)); if long * rounds > 240 then rounds = 1 end
        local new, c, put = {}, 0, false; for _ = 1, rounds do for i = 1, long do new[#new + 1] = row[i]; c = c + 1; if c == gap then new[#new + 1] = e[1]; c, put = 0, true end end end
        if not put then new[#new + 1] = e[1] end; row = new
    end
    local out = {}; for i, x in ipairs(row) do out[i] = text[x] end; return out, row
end
local function Trinket(slot) return "Trinket " .. (slot == 13 and 1 or 2), type(GetInventoryItemTexture) == "function" and GetInventoryItemTexture("player", slot) or 134400 end
local function One(id) local s = tostring(id):match("^t(1[34])$"); if s then local n, t = Trinket(tonumber(s)); return { id = id, name = n, icon = t } end return { id = id, name = Ronin.Play.Name(id), icon = Ronin.SpellIcon(id) } end
-- the spells of a step as pictures: { id, name, icon }
function KT.Spells(text)
    local st, o = KT.Step(text), {}; for _, id in ipairs(st.also or {}) do o[#o + 1] = One(id); o[#o].also = true end; for _, id in ipairs(st.ids) do o[#o + 1] = One(id) end
    if st.kind == "raw" then for line in ((text or "") .. "\n"):gmatch("(.-)\n") do if line ~= "" and line:sub(1, 1) ~= "#" then local n = Ronin.KataStep(Ronin.Play.Words(line))[1]; if n then local id = tonumber(line:match("%f[%d](%d%d%d+)")); o[#o + 1] = { name = n, id = id, icon = Ronin.SpellIcon(id) } end end end end
    return o
end
local function Fits(k) for i = 1, #k.steps do local long = Ronin.Play.Letters(Ronin.Play.Words(KT.Press(k, i))) - 255; if long > 0 then return false, "Block " .. i .. " is " .. long .. " letters too long for the game. Take a spell out of it." end end return true end
-- a change of one step that has to fit; otherwise everything stays as it was
function KT.Put(k, i, st) local old = k.steps[i]; k.steps[i] = KT.Text(st); local ok, why = Fits(k); if not ok then k.steps[i] = old end; return ok, why end
-- a click on a spell: the next press. at = behind this step, or at the end
function KT.Click(k, id, at)
    if #k.steps == 1 and k.steps[1] == "" then k.steps = {} end
    if #k.steps >= KT.STEPS then return nil, "A Kata holds " .. KT.STEPS .. " blocks." end
    at = math.min(at or #k.steps, #k.steps) + 1; table.insert(k.steps, at, KT.Text({ kind = "spell", ids = { id }, where = "enemy" })); local ok, why = Fits(k)
    if not ok then table.remove(k.steps, at); if #k.steps == 0 then k.steps[1] = "" end return nil, why end
    return at
end
function KT.Out(k, i) table.remove(k.steps, i); if #k.steps == 0 then k.steps[1] = "" end end
function KT.SetMod(k, m, id) local o = Opt(k); local old = o[m]; o[m] = tonumber(id); local ok, why = Fits(k); if not ok then o[m] = old end; return ok, why end
function KT.SetOpt(k, w, v) local o = Opt(k); local old = o[w]; o[w] = v or nil; local ok, why = Fits(k); if not ok then o[w] = old end; return ok, why end
function KT.Move(k, i, to) if not k.steps[i] or not k.steps[to] or i == to then return i end; local s = table.remove(k.steps, i); table.insert(k.steps, to, s); return to end

---------------------------------------------------------------- your spells, read from your spellbook: only what you have and can press
function KT.Book()
    if KT.held then return KT.held end              -- the page reads your spellbook once each time it draws, not once for every word
    local got, list = {}, {}
    local function add(id, passive, general)
        id = tonumber(id); if not id or passive then return end
        if type(C_Spell) == "table" and C_Spell.IsSpellPassive then local ok, p = pcall(C_Spell.IsSpellPassive, id); if ok and p then return end elseif type(IsPassiveSpell) == "function" then local ok, p = pcall(IsPassiveSpell, id); if ok and p then return end end
        local n = Ronin.Play.Name(id); if type(n) ~= "string" or n == "" or tonumber(n) then return end
        if got[n] then got[n].id = id return end                            -- a later line is a higher rank of the same spell
        got[n] = { id = id, name = n, general = general }; list[#list + 1] = got[n]
    end
    local B = C_SpellBook
    if type(B) == "table" and B.GetNumSpellBookSkillLines and B.GetSpellBookSkillLineInfo and B.GetSpellBookItemInfo then
        local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0; local SPELL = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.Spell or 1
        for t = 1, B.GetNumSpellBookSkillLines() or 0 do
            local ok, l = pcall(B.GetSpellBookSkillLineInfo, t)
            if ok and type(l) == "table" and not l.shouldHide and not (l.offSpecID and l.offSpecID ~= 0) then
                for i = (l.itemIndexOffset or 0) + 1, (l.itemIndexOffset or 0) + (l.numSpellBookItems or 0) do
                    local ok2, e = pcall(B.GetSpellBookItemInfo, i, bank); if ok2 and type(e) == "table" and e.itemType == SPELL and not e.isOffSpec then add(e.spellID or e.actionID, e.isPassive, t == 1) end
                end
            end
        end
    elseif type(GetNumSpellTabs) == "function" and type(GetSpellTabInfo) == "function" and type(GetSpellBookItemInfo) == "function" then
        for t = 1, GetNumSpellTabs() do
            local _, _, off, n = GetSpellTabInfo(t)
            for i = (off or 0) + 1, (off or 0) + (n or 0) do local ok, kind, id = pcall(GetSpellBookItemInfo, i, "spell"); if ok and kind == "SPELL" then add(id, false, t == 1) end end
        end
    end
    -- a Druid: the game shows Bear spells only to a Bear. What you had in your other form stays in the list.
    local form = Ronin.Skill.Form()
    if form and not Ronin.Kit.IsRetail() then
        local p, w = Ronin.Play.DB(), Ronin.Play.Who(); if type(p.book) ~= "table" then p.book = {} end; if type(p.book[w]) ~= "table" then p.book[w] = {} end
        local mem = p.book[w]
        for n, e in pairs(mem) do if not got[n] then if e.form == form then mem[n] = nil else got[n] = { id = e.id, name = n }; list[#list + 1] = got[n] end end end
        for _, e in ipairs(list) do if not mem[e.name] then mem[e.name] = { id = e.id, form = form } else mem[e.name].id = e.id end end
    end
    table.sort(list, function(a, b) if (a.general or false) ~= (b.general or false) then return not a.general end return a.name < b.name end)
    for _, slot in ipairs({ 13, 14 }) do local n, t = Trinket(slot); if type(GetInventoryItemID) ~= "function" or GetInventoryItemID("player", slot) then list[#list + 1] = { id = "t" .. slot, name = n, icon = t } end end
    for _, e in ipairs(list) do e.icon = e.icon or Ronin.SpellIcon(e.id) end
    return list
end

---------------------------------------------------------------- Kata code: a text for a friend
local B = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function To64(s)
    local o = {}
    for i = 1, #s, 3 do
        local a, b, c = s:byte(i, i + 2); local n = a * 65536 + (b or 0) * 256 + (c or 0)
        for q = 3, 0, -1 do local v = math.floor(n / 64 ^ q) % 64; o[#o + 1] = ((q == 1 and not b) or (q == 0 and not c)) and "=" or B:sub(v + 1, v + 1) end
    end
    return table.concat(o)
end
local function From64(s)
    s = s:gsub("%s", ""); if s == "" or #s % 4 ~= 0 or s:find("[^%w%+/=]") then return nil end
    local V, o = {}, {}; for i = 1, 64 do V[B:sub(i, i)] = i - 1 end
    for i = 1, #s, 4 do
        local n, pad = 0, 0
        for q = 0, 3 do local ch = s:sub(i + q, i + q); if ch == "=" then pad = pad + 1; n = n * 64 elseif V[ch] and pad == 0 then n = n * 64 + V[ch] else return nil end end
        local t = string.char(math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256); o[#o + 1] = t:sub(1, 3 - pad)
    end
    return table.concat(o)
end
local function Sum(s) local a = 7; for i = 1, #s do a = (a * 31 + s:byte(i)) % 16777213 end return a end
function KT.OptText(k) local o, t = Opt(k), {}; for _, m in ipairs(MODS) do if o[m] then t[#t + 1] = m .. "=" .. o[m] end end; if o.find then t[#t + 1] = "find" end; if o.hit then t[#t + 1] = "hit" end; return table.concat(t, ";") end
function KT.Code(k)
    local t = table.concat({ k.name, k.world, k.class, tostring(k.spec), k.style, table.concat(k.steps, "\30"), KT.OptText(k) }, "\29"); return "!KATA1!" .. To64(Sum(t) .. "\29" .. t)
end
function KT.Read(code)         -- nothing of a foreign text is trusted: every field and every line is looked at
    code = tostring(code or ""):gsub("%s", ""); if code:sub(1, 7) ~= "!KATA1!" then return nil, "This is not a Kata code. It starts with !KATA1!" end
    if #code > 60000 then return nil, "This code is too long." end
    local t = From64(code:sub(8)); local sum, rest = (t or ""):match("^(%d+)\29(.*)$"); if not sum or tonumber(sum) ~= Sum(rest) then return nil, "This code is not complete. Copy all of it again." end
    local f = {}; for x in (rest .. "\29"):gmatch("(.-)\29") do f[#f + 1] = x end; if #f ~= 6 and #f ~= 7 then return nil, "Ronin can not read this code." end
    local tag, spec = Mine()
    if f[2] ~= (Ronin.Kit.IsRetail() and "retail" or "forever") then return nil, "This Kata is for " .. (f[2] == "retail" and "Retail." or "WoW: Forever.") end
    if f[3] ~= tag then return nil, "This Kata is for another class." end
    if tonumber(f[4]) ~= spec then return nil, "This Kata is for another spec of your class. Change your spec first." end
    local steps = {}; for x in (f[6] .. "\30"):gmatch("(.-)\30") do local ok = x == "" or KT.Safe(x); if not ok then return nil, "This code holds something that is not for a fight. Ronin did not take it." end; steps[#steps + 1] = x end
    if #steps < 1 or #steps > KT.STEPS then return nil, "Ronin can not read this code." end
    local opt = {}
    for x in ((f[7] or "") .. ";"):gmatch("(.-);") do
        local m, id = x:match("^(%a+)=(%d+)$"); if m == "shift" or m == "ctrl" or m == "alt" then opt[m] = tonumber(id) elseif x == "find" or x == "hit" then opt[x] = true elseif x ~= "" then return nil, "Ronin can not read this code." end
    end
    return { name = Clean(f[1]), style = f[5] == "first" and "first" or "row", steps = steps, opt = opt }
end
function KT.Import(code) local k, why = KT.Read(code); if not k then return nil, why end; return Put(k) end

---------------------------------------------------------------- Ronin looks at your Kata: what does not work, why, and one click that repairs it
local function Ask(new, old, id)
    if type(C_Spell) == "table" and C_Spell[new] then local ok, v = pcall(C_Spell[new], id); if ok then return v end end
    if type(_G[old]) == "function" then local ok, v = pcall(_G[old], id); if ok then return v end end
end
function KT.Wait(id)           -- how long a spell needs until you can press it again, in seconds, without talents
    if type(GetSpellBaseCooldown) ~= "function" or not tonumber(id) then return 0 end
    local ok, ms = pcall(GetSpellBaseCooldown, tonumber(id)); return ok and (tonumber(ms) or 0) / 1000 or 0
end
local need
function KT.Costs(id)          -- true when the spell starts the global cooldown: nothing else can come in the same press
    if type(GetSpellBaseCooldown) ~= "function" or not tonumber(id) then return false end; local ok, _, g = pcall(GetSpellBaseCooldown, tonumber(id)); return ok and (tonumber(g) or 0) > 0
end
local function Need(id)        -- the druid form a spell needs, for every rank of it
    if not Ronin.FORM or Ronin.Kit.IsRetail() or not tonumber(id) then return nil end
    if not need then need = {}; for x, f in pairs(Ronin.FORM) do local n = Ronin.Play.Name(x); if type(n) == "string" and not tonumber(n) then need[n] = f end end end
    return Ronin.FORM[id] or need[Ronin.Play.Name(id)]
end
local function Have(id)        -- false only when the game surely says no
    if not tonumber(id) then return true end
    if type(IsPlayerSpell) == "function" then local ok, v = pcall(IsPlayerSpell, id); if ok and v then return true end end
    if not KT.known then KT.known = {}; for _, e in ipairs(KT.Book()) do if tonumber(e.id) then KT.known[e.id] = true; KT.known[e.name] = true end end end
    if next(KT.known) == nil or KT.known[id] or KT.known[Ronin.Play.Name(id)] then return true end
    return not Ronin.Kit.IsRetail() and Ronin.Skill.Has(id) == true
end
local function Drop(k, i, id) local st = KT.Step(k.steps[i]); for q = #st.ids, 1, -1 do if st.ids[q] == id then table.remove(st.ids, q) end end; if #st.ids == 0 then KT.Out(k, i) else KT.Put(k, i, st) end end
-- returns a list { at = step, bad = it does not work, t = one sentence, fix = function }, the worst first
function KT.Look(k)
    KT.known = nil; local out, forms, n, ready, waits = {}, {}, 0, nil, nil
    local function say(at, bad, t, fix) out[#out + 1] = { at = at, bad = bad, t = t, fix = fix, no = #out } end
    for i, s in ipairs(k.steps) do
        local st = KT.Step(s); if #st.ids > 0 then
            n = n + 1; local dead, slow = nil, nil
            for _, id in ipairs(st.ids) do
                local name = One(id).name
                if not Have(id) then dead = dead or id else
                    local f = Need(id); if f and not forms[f] then forms[f] = { i, name } end
                    if KT.Wait(id) >= 8 then slow = slow or id; waits = waits or name end
                    if type(id) == "number" and st.where ~= "enemy" and Ask("IsSpellHarmful", "IsHarmfulSpell", id) and not Ask("IsSpellHelpful", "IsHelpfulSpell", id) and st.where ~= "cursor" then
                        say(i, true, name .. " is for enemies, but it aims at " .. (st.where == "me" and "you" or "a friend") .. ".", function() st.where = "enemy"; KT.Put(k, i, st) end)
                    end
                end
            end
            for q, id in ipairs(st.also or {}) do
                local name = One(id).name; local function out_() table.remove(st.also, q); if #st.also == 0 then st.also = nil end; KT.Put(k, i, st) end
                if not Have(id) then say(i, true, "You do not have " .. name .. " now.", out_)
                elseif KT.Costs(id) then say(i, true, name .. " costs time, so the spell behind it can not come in the same press. Give it a block of its own.", function() out_(); if #k.steps < KT.STEPS then table.insert(k.steps, i, KT.Text({ kind = "spell", ids = { id }, where = "enemy" })) end end) end
            end
            if dead then local name = One(dead).name; say(i, true, "You do not have " .. name .. (st.kind == "row" and #st.ids > 1 and ". The row stops there and goes no further." or " now, so this block does nothing."), function() Drop(k, i, dead) end) end
            if st.kind == "row" then
                if slow and #st.ids > 1 then
                    local name = One(slow).name
                    say(i, true, "The row stands still at " .. name .. " until it is ready again (" .. math.floor(KT.Wait(slow) + 0.5) .. " s). Give it a block of its own.", function() Drop(k, i, slow); if #k.steps < KT.STEPS then table.insert(k.steps, i, KT.Text({ kind = "spell", ids = { slow }, where = st.where })) end end)
                end
                if st.once and not (st.target or st.fight or st.secs) then say(i, true, "This row plays one time and then never again. Choose when it starts again.", function() st.target, st.fight = true, true; KT.Put(k, i, st) end)
                elseif not (st.target or st.fight or st.secs) and #st.ids > 1 then say(i, false, "This row goes on in the middle at a new enemy. It is better when it starts again there.", function() st.target, st.fight = true, true; KT.Put(k, i, st) end) end
            elseif not slow and not dead and type(st.ids[1]) == "number" and not SHAPE[st.ids[1]] then ready = ready or i end
            if st.kind == "row" and not slow and not dead then ready = ready or i end
        end
    end
    for _, m in ipairs(MODS) do local id = Opt(k)[m]; if id and not Have(id) then say(nil, true, "You do not have " .. One(id).name .. " now. " .. Up(m) .. " does nothing.", function() Opt(k)[m] = nil end) end end
    if forms.bear and forms.cat then local a, b = forms.bear, forms.cat; say(math.max(a[1], b[1]), true, a[2] .. " needs Bear Form and " .. b[2] .. " needs Cat Form. Make two Katas, one for each form.") end
    if n > 0 and not ready and waits then say(nil, true, "Every block has to wait for a cooldown. Add one spell that is always ready.") end
    if k.style == "first" and n > 9 then say(nil, false, "Block " .. n .. " comes for the first time at press " .. math.floor(n * (n + 1) / 2 + 0.5) .. ". Use fewer blocks, or one after the other.", function() k.style = "row" end) end
    table.sort(out, function(a, b) if a.bad ~= b.bad then return a.bad end return a.no < b.no end); return out, n
end

---------------------------------------------------------------- written by hand: every line is read while you type, and Ronin says what does not work
local CONDS = {}; for x in ("mod nomod modifier nomodifier combat nocombat help nohelp harm noharm exists noexists dead nodead stance nostance form noform pet nopet channeling nochanneling known noknown spec nospec talent notalent equipped noequipped worn noworn stealth nostealth mounted nomounted flying noflying flyable noflyable advflyable noadvflyable swimming noswimming indoors noindoors outdoors nooutdoors group nogroup party noparty raid noraid btn nobtn button nobutton cursor nocursor bar nobar actionbar noactionbar bonusbar nobonusbar vehicleui novehicleui possessbar nopossessbar petbattle nopetbattle pvpcombat nopvpcombat target spell"):gmatch("%S+") do CONDS[x] = true end
local function Trim(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end
local function Far(a, b)       -- how many letters are different
    local row = {}; for j = 0, #b do row[j] = j end
    for i = 1, #a do local old = row[0]; row[0] = i; for j = 1, #b do local cur = row[j]; row[j] = math.min(row[j] + 1, row[j - 1] + 1, old + (a:byte(i) == b:byte(j) and 0 or 1)); old = cur end end; return row[#b]
end
local function Close(word, names) local w, best, far = word:lower(), nil, math.max(2, math.floor(#word / 3)) + 1; for _, n in ipairs(names) do local d = Far(w, n:lower()); if d < far then best, far = n, d end end; return best end
function KT.Names() local o = {}; for _, e in ipairs(KT.Book()) do if tonumber(e.id) then o[#o + 1] = e.name end end return o end
function KT.Find(name)         -- the number of a spell from its name
    name = Trim(name):gsub("^!", ""); if tonumber(name) then return tonumber(name) end; local low = name:lower(); if low == "" then return nil end
    for _, e in ipairs(KT.Book()) do if tonumber(e.id) and e.name:lower() == low then return e.id end end
end
-- text of a player -> the same with spell numbers, and a list of what does not work: { word, what is wrong, a word that would fit }
function KT.FromWords(text)
    local out, bad, plays = {}, {}, false; local function no(word, why, try) bad[#bad + 1] = { word, why, try } end
    for raw in (tostring(text or "") .. "\n"):gmatch("(.-)\r?\n") do
        local line = Trim(raw); if line ~= "" and line:sub(1, 1) ~= "#" then
            local cmd, body = line:match("^/(%a+)%s*(.*)$"); cmd = cmd and cmd:lower()
            if not cmd then no(line:match("^%S+"), "is no command. A line begins with /cast, /castsequence or /use.", KT.Find(line) and "/cast " .. line or nil)
            elseif not OKCMD[cmd] then local t = Close(cmd, { "cast", "castsequence", "use", "startattack", "targetenemy", "petattack", "stopcasting", "cancelform", "cancelaura" }); no("/" .. cmd, "is not a command for a fight.", t and "/" .. t)
            elseif cmd ~= "cast" and cmd ~= "castsequence" and cmd ~= "use" then out[#out + 1] = "/" .. cmd .. (body ~= "" and " " .. body or ""); if cmd == "startattack" then plays = true end
            else
                local _, a = body:gsub("%[", ""); local _, b = body:gsub("%]", ""); if a ~= b then no("A bracket", a > b and "is open. Close it with ]" or "is closed, but it never began with [") end
                local parts, made = {}, {}; for x in (body .. ";"):gmatch("([^;]*);") do parts[#parts + 1] = x end
                for _, part in ipairs(parts) do
                    local conds, rest = "", Trim(part)
                    while rest:match("^%b[]") do
                        local c = rest:match("^%b[]"); rest = Trim(rest:sub(#c + 1)); conds = conds .. c
                        for w in (c:sub(2, -2) .. ","):gmatch("%s*(.-)%s*,") do if w ~= "" and w:sub(1, 1) ~= "@" then local key = (w:match("^(%a+)") or w):lower(); if not CONDS[key] then local l = {}; for n in pairs(CONDS) do l[#l + 1] = n end; table.sort(l); no(w, "is no condition of the game.", Close(key, l)) end end end
                    end
                    local reset = ""
                    if cmd == "castsequence" then
                        local r = rest:match("^reset=(%S*)"); if r then rest = Trim(rest:sub(#r + 7)); reset = "reset=" .. r .. " "; for w in (r .. "/"):gmatch("(.-)/") do if not tonumber(w) and w ~= "target" and w ~= "combat" and w ~= "shift" and w ~= "ctrl" and w ~= "alt" then no("reset=" .. r, "is not right. It can be target, combat or seconds, with / between them.", "reset=target/combat") break end end
                        elseif rest:lower():find("^reset") then no(rest:match("^%S+"), "is not right.", "reset=target/combat") end
                    end
                    if rest == "" and part ~= "" and conds == "" and #parts == 1 or rest == "" and #parts == 1 and conds == "" then no("/" .. cmd, "waits for a spell. Click one, or write its name.")
                    elseif cmd == "use" then made[#made + 1] = conds .. (conds ~= "" and rest ~= "" and " " or "") .. rest; plays = true
                    elseif cmd == "cast" and rest:find(",", 1, true) then no("The comma", "works only in a /castsequence.", "/castsequence")
                    else
                        local ids = {}
                        for one in (rest .. ","):gmatch("([^,]*),") do
                            local w = Trim(one); local id = KT.Find(w)
                            if w == "" then if cmd == "castsequence" or rest ~= "" then no("The comma", "has no spell next to it.") end
                            elseif w:lower() == "null" and cmd == "castsequence" then ids[#ids + 1] = "null"
                            elseif id then ids[#ids + 1] = (w:sub(1, 1) == "!" and "!" or "") .. id; plays = true
                            else no(w, "is not a spell you have.", Close(w:gsub("^!", ""), KT.Names())) end
                        end
                        made[#made + 1] = conds .. (conds ~= "" and (reset ~= "" or #ids > 0) and " " or "") .. reset .. table.concat(ids, ", ")
                    end
                end
                out[#out + 1] = "/" .. cmd .. " " .. table.concat(made, "; ")
            end
        end
    end
    local t = table.concat(out, "\n"); if #bad == 0 and t ~= "" and not KT.Safe(t) then no("This", "holds something that is not for a fight.") end
    if #bad == 0 and t ~= "" and not plays then no("This", "plays nothing yet. Write /cast and a spell.") end
    return t, bad
end
-- the first presses of a fight as they come out, when nothing stops you: { id, name, icon, step, wait = it is not ready }
function KT.Preview(k, n)
    local p, map = KT.Order(k); local out, pos, ready, t = {}, {}, {}, 0; if #p == 0 then return out end
    for i = 1, n do
        local s = map[(i - 1) % #p + 1]; local st = KT.Step(k.steps[s]); local e, q
        if st.kind == "row" then q = pos[s] or 1; e = st.ids[q] and One(st.ids[q]) else e = KT.Spells(k.steps[s])[1] end
        local wait = not e or e.id and (ready[e.id] or 0) > t or e.id and not Have(e.id)
        out[i] = { id = (e or {}).id or st.ids[1], name = e and e.name or One(st.ids[1]).name, icon = e and e.icon or One(st.ids[1]).icon, step = s, wait = wait and true or nil }
        if wait then t = t + 0.4 else if e.id then ready[e.id] = t + KT.Wait(e.id) end; t = t + 1.5; if q then pos[s] = q + 1; if q + 1 > #st.ids and not st.once then pos[s] = 1 end end end
    end
    return out
end

-- what your fights say about it: "214 presses in 6 fights. Skipped most: Rip, Not enough energy, 22 times."
function KT.Ran(k)
    local l = Ronin.Kit.DB().log; l = type(l) == "table" and l["MyKata" .. k.slot]; if type(l) ~= "table" or (l.presses or 0) < 5 or l.of and l.of ~= k.id then return nil end
    local top, n = nil, 0; for t, c in pairs(type(l.issues) == "table" and l.issues or {}) do if type(c) == "number" and c > n then top, n = t, c end end
    return "This works. In your fights: " .. l.presses .. " presses, " .. (l.fights or 0) .. ((l.fights or 0) == 1 and " fight" or " fights") .. "." .. (top and " Skipped most: " .. top .. ", " .. n .. " times. A few are normal." or "")
end

---------------------------------------------------------------- the page: blocks on the left, what you can put into them on the right, below what comes out
local COLS, LINES, MOST, WIDE = 7, 5, 12, 432
local COLOUR = { spell = { 0.27, 0.69, 1.00 }, row = { 0.94, 0.73, 0.36 }, raw = { 0.60, 0.49, 0.96 } }
local LABEL = { spell = "Cast", row = "Castsequence", raw = "Macro text" }
function Ronin.BuildBench(box, page)
    local K = Ronin.Kit; local C, F = K.C, K.Font
    local mid, txt, small = F("RoninFontKataM", K.F_BOLD, 13, 0.93, 0.95, 1), F("RoninFontKataX", K.F_MED, 12, 0.80, 0.85, 0.94), F("RoninFontKataS", K.F_MED, 11, 0.62, 0.69, 0.80)
    local EDGE = { bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }
    local w = Ronin.CF("Frame", nil, box); w:SetSize(720, 490); w:SetPoint("TOPLEFT", 0, -96); Ronin.Bench = w; w.sel, w.from, w.leaf, w.draft = 1, 1, 1, "spell"
    local function Panel(p, x, y, wide, h) local f = Ronin.CF("Frame", nil, p, "BackdropTemplate"); f:SetSize(wide, h); f:SetPoint("TOPLEFT", x, y); f:SetBackdrop(EDGE); f:SetBackdropColor(unpack(C.row)); f:SetBackdropBorderColor(unpack(C.edge)); return f end
    local function Words(p, font, x, y, wide, t) local f = p:CreateFontString(nil, "OVERLAY", font); f:SetPoint("TOPLEFT", x, y); if wide then f:SetWidth(wide); f:SetJustifyH("LEFT"); f:SetWordWrap(false) end; f:SetText(t or ""); return f end
    local function Lit(b, on) b.on = on and true or false; b:SetBackdropColor(unpack(on and { 0.94, 0.73, 0.36, 1 } or { 0.08, 0.13, 0.26, 1 })); b:SetBackdropBorderColor(unpack(on and C.gold or C.edge)); b.label:SetTextColor(unpack(on and { 0.027, 0.043, 0.094 } or { 0.93, 0.93, 0.98 })) end
    local function Tip(b, t) b:SetScript("OnEnter", function() b:SetBackdropBorderColor(unpack(C.gold)); if t and type(GameTooltip) == "table" and GameTooltip.SetOwner then GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:SetText(Ronin.Lang.T(t), 1, 1, 1, 1, true); GameTooltip:Show() end end)
        b:SetScript("OnLeave", function() b:SetBackdropBorderColor(unpack(b.on and C.gold or C.edge)); if type(GameTooltip) == "table" and GameTooltip.Hide then GameTooltip:Hide() end end) end
    local function Chip(p, t, wide, tip, fn, h) local b = K.MakeButton(p, t, wide, h or 22, false); b.label:SetFontObject(small); b:SetScript("OnClick", fn); Tip(b, tip); Lit(b, false); return b end
    local function Sign(p, name, tip, fn) local b = Chip(p, "", 22, tip, fn); local t = b:CreateTexture(nil, "OVERLAY"); t:SetTexture(K.MEDIA .. "H_" .. name .. ".tga"); t:SetSize(14, 14); t:SetPoint("CENTER"); t:SetVertexColor(0.94, 0.73, 0.36, 1); return b end
    local function Say(t, bad) w.msg = t and { t, bad } or nil end
    local function Cur() return w.kata end
    local function Count(k) if #k.steps == 1 and not k.steps[1]:find("/%a") then return 0 end return #k.steps end
    local function Changed() local k = Cur(); if #k.steps == 0 then k.steps[1] = "" end; local c = KT.Code(k); if c ~= w.last then w.past[#w.past + 1] = w.last; if #w.past > 60 then table.remove(w.past, 1) end; w.last = c end; Ronin.Play.Load(); page.Refresh() end
    local function Pick(at, kind) w.sel, w.slot, w.draft, w.see, w.join = at, nil, kind or "spell", true, nil end
    function w.Undo() local k, c = Cur(), table.remove(w.past); if not c then return end; local o = KT.Read(c); if o then k.steps, k.opt, k.style = o.steps, o.opt, o.style; w.last = c; w.text = nil; Pick(math.min(w.sel, Count(k) + 1)); Say(); Ronin.Play.Load(); page.Refresh() end end

    -- the head: back, its name, its key, share and delete
    local back = Chip(w, "Back", 66, "All macros of this page", function() page.which, page.closed = 1, true; page.Refresh() end, 30); back:SetPoint("TOPLEFT"); back.label:SetFontObject(txt); w.back = back
    local name = Ronin.CF("EditBox", nil, w, "BackdropTemplate"); name:SetSize(180, 30); name:SetPoint("LEFT", back, "RIGHT", 8, 0); name:SetAutoFocus(false); name:SetFontObject(txt); name:SetTextInsets(10, 10, 0, 0); name:SetMaxLetters(24); name:SetBackdrop(EDGE); name:SetBackdropColor(0.04, 0.07, 0.16, 1); name:SetBackdropBorderColor(unpack(C.edge)); w.name = name
    local function Rename() local k = w.shown; if k and name:GetText() ~= k.name then k.name = KT.Clean(name:GetText()); Ronin.Play.Load(); return true end end
    name:SetScript("OnEditFocusGained", function() name:SetBackdropBorderColor(unpack(C.gold)) end); name:SetScript("OnEditFocusLost", function() name:SetBackdropBorderColor(unpack(C.edge)); if Rename() then page.Refresh() end end)
    name:SetScript("OnEscapePressed", function() name:SetText(w.shown and w.shown.name or ""); name:ClearFocus() end); name:SetScript("OnEnterPressed", function() Rename(); name:ClearFocus(); page.Refresh() end)
    w.key = Chip(w, "", 194, "The key that plays this Kata", function() for i, r in ipairs(Ronin.Play.rows or {}) do if r.kata == Cur() then K.ShowPage("home"); return Ronin.PlayPage.Listen(i) end end end, 30); w.key:SetPoint("LEFT", name, "RIGHT", 8, 0); w.key.label:SetFontObject(txt)
    w.undo = Chip(w, "Undo", 68, "One change back", function() w.Undo() end, 30); w.undo:SetPoint("LEFT", w.key, "RIGHT", 8, 0); w.undo.label:SetFontObject(txt)
    w.share = Chip(w, "Share", 86, "A code for a friend", function() local k = Cur(); Ronin.ShowCopy("Kata code: " .. k.name, "Ctrl+C copies it. Your friend opens Kata and clicks Paste a code.", KT.Code(k)) end, 30); w.share:SetPoint("LEFT", w.undo, "RIGHT", 8, 0); w.share.label:SetFontObject(txt)
    w.del = Chip(w, "Delete", 86, nil, function() local k = Cur(); if w.sure ~= k then w.sure = k; Say("Press Delete again and it is gone.", true); page.Refresh() return end; w.sure, w.shown, w.kata = nil, nil, nil; Say(); KT.Delete(k); page.own = nil; page.which = 1; page.Refresh() end, 30); w.del:SetPoint("LEFT", w.share, "RIGHT", 8, 0); w.del.label:SetFontObject(txt)

    ------------------------------------------------ left: the blocks
    local HIGH = 366; local p = Panel(w, 0, -38, WIDE, HIGH); w.steps = p; w.rows = {}
    local function Dropped(at)     -- a spell from your spellbook or from the right side, dropped on a block
        if type(GetCursorInfo) ~= "function" then return false end; local what, _, _, id = GetCursorInfo(); if what ~= "spell" or not id then return false end
        ClearCursor(); if w.sel ~= at then Pick(at) end; w.Spell(id); return true
    end
    local function With(r, f)      -- change the block of this frame
        local k, at = Cur(), r.at; if not at or at > Count(k) then return end; local st = KT.Step(k.steps[at]); local no = f(st); if no then Say(no, true) else local ok, why = KT.Put(k, at, st); Say(not ok and why or nil, true); if ok then w.msg = nil end end; Pick(at); Changed()
    end
    for i = 1, 9 do
        local r = Ronin.CF("Button", nil, p, "BackdropTemplate"); r:SetWidth(WIDE - 16); r:SetBackdrop(EDGE); r:RegisterForDrag("LeftButton"); w.rows[i] = r
        r.bar = r:CreateTexture(nil, "ARTWORK"); r.bar:SetPoint("TOPLEFT", 1, -1); r.bar:SetPoint("BOTTOMLEFT", 1, 1); r.bar:SetWidth(4); r.bar:SetTexture(K.WHITE)
        local no = Ronin.CF("Frame", nil, r, "BackdropTemplate"); no:SetSize(24, 24); no:SetPoint("TOPLEFT", 11, -5); no:SetBackdrop(EDGE); no:SetBackdropColor(0.04, 0.07, 0.16, 1); no:SetBackdropBorderColor(unpack(C.edge)); r.box = no; r.no = no:CreateFontString(nil, "OVERLAY", mid); r.no:SetPoint("CENTER"); r.no:SetTextColor(0.94, 0.73, 0.36)
        r.what = Words(r, small, 42, -11, 92, ""); r.pics = {}
        for q = 1, MOST do
            local c = Ronin.Pic(r, 26); c:Hide(); r.pics[q] = c; c:SetScript("OnReceiveDrag", function() Dropped(r.at) end)
            c:SetScript("OnClick", function()
                local q, k, at = q, Cur(), r.at; if Dropped(at) then return end; if w.sel ~= at or r.kind == "raw" then Pick(at); Say(); return page.Refresh() end
                local also = KT.Step(k.steps[at]).also; if r.kind ~= "row" and not (also and q <= #also) then return end; With(r, function(st) local a = #(st.also or {}); if q <= a then table.remove(st.also, q); if a == 1 then st.also = nil end return end; q = q - a; if #st.ids <= 1 then return "This is the only spell of the block. The x takes the whole block out." end; table.remove(st.ids, q) end)
            end)
        end
        r.a = r:CreateFontString(nil, "OVERLAY", txt); r.a:SetJustifyH("LEFT"); r.a:SetWordWrap(false); r.dot = Ronin.Put(r, "H_dot", "OVERLAY", 20, 20, "TOPRIGHT", -2, -6)
        -- reset: when the row begins again with its first spell
        r.reset = Words(r, small, 42, -41, 40, "reset"); r.re = {}; local x = 84
        for _, e in ipairs({ { "target", "target", 58, "A new target: the row begins again with its first spell." }, { "fight", "combat", 62, "The fight is over: the row begins again with its first spell." }, { "secs", "", 44, "You did not press for this many seconds: the row begins again. The mouse wheel changes the time." } }) do
            local c = Chip(r, e[2], e[3], e[4], function() With(r, function(st) if e[1] == "secs" then st.secs = not st.secs and 10 or nil else st[e[1]] = not st[e[1]] or nil end end) end); c:SetPoint("TOPLEFT", x, -36); x = x + e[3] + 4; r.re[e[1]] = c
        end
        local function Time(d) With(r, function(st) st.secs = math.max(2, math.min(120, (st.secs or 10) + d)) end) end
        r.less, r.more = Chip(r, "-", 18, "Less time", function() Time(-1) end), Chip(r, "+", 18, "More time", function() Time(1) end); r.less:SetPoint("TOPLEFT", x, -36); r.more:SetPoint("TOPLEFT", x + 20, -36); r.re.secs:EnableMouseWheel(true); r.re.secs:SetScript("OnMouseWheel", function(_, d) Time(d > 0 and 1 or -1) end)
        r.once = Chip(r, "only once", 72, "Every spell comes one time, then the block waits until it resets. Good for a mark or a curse. The game writes null for it.", function() With(r, function(st) st.once = not st.once or nil end) end); r.once:SetPoint("TOPLEFT", x + 48, -36)
        -- on whom
        r.on = Words(r, small, 42, -41, 40, "on"); r.aim = {}; x = 84
        for _, e in ipairs({ { "enemy", "target", 52, "Your target, as always." }, { "me", "me", 34, "Always on you." }, { "friend", "friend", 50, "The friend under your mouse, then the friend you target, then you." }, { "cursor", "mouse", 50, "A spell for the ground lands where your mouse is." } }) do
            local c = Chip(r, e[2], e[3], e[4], function() With(r, function(st) if not tonumber(st.ids[1]) then return "A trinket finds its target by itself." end; st.where = e[1] end) end); r.aim[e[1]] = c; c.x = x; x = x + e[3] + 4
        end
        r.same = Chip(r, "+ same press", 86, "A spell that costs no time comes in the same press, in front of this one: a trinket, Bloodrage, a power. Click here, then the spell.", function() local on = not w.join; Pick(r.at); w.join = on or nil; Say(); page.Refresh() end)
        r.write = Chip(r, "Text", 36, "See this block as macro text and write in it", function() w.Write(r.at) end)
        -- how often it comes
        r.comes = Words(r, small, 42, -41, 40, "comes")
        local function Often(d) With(r, function(st) if st.every then st.every = math.max(2, math.min(20, st.every + d)) else st.n = math.max(1, math.min(20, (st.n or 1) + d)); if st.n == 1 then st.n = nil end end end) end
        r.times = Chip(r, "", 58, "So many times one after the other. Mouse wheel, or - and +.", function() With(r, function(st) if st.every then st.every, st.n = nil, nil else st.n = (st.n or 1) + 1; if st.n > 5 then st.n = nil end end end) end)
        r.every = Chip(r, "", 98, "It comes again and again between the other blocks. Good for a spell that must never wait.", function() With(r, function(st) if st.every then st.every = nil else st.every, st.n = 4, nil end end) end)
        for _, c in ipairs({ r.times, r.every }) do c:EnableMouseWheel(true); c:SetScript("OnMouseWheel", function(_, d) Often(d > 0 and 1 or -1) end) end
        r.fewer, r.often = Chip(r, "-", 18, "Less", function() Often(-1) end), Chip(r, "+", 18, "More", function() Often(1) end)
        r.tools = { Chip(r, "Copy", 40, "The same block once more", function() local k = Cur(); if #k.steps >= KT.STEPS then Say("A Kata holds " .. KT.STEPS .. " blocks.", true) else table.insert(k.steps, r.at + 1, k.steps[r.at]); Pick(r.at + 1); Say() end; Changed() end), Sign(r, "up", "Earlier", function() Pick(KT.Move(Cur(), r.at, r.at - 1)); Say(); Changed() end), Sign(r, "down", "Later", function() Pick(KT.Move(Cur(), r.at, r.at + 1)); Say(); Changed() end), Sign(r, "close", "Take this block out", function() local k = Cur(); KT.Out(k, r.at); Pick(math.min(r.at, Count(k) + 1)); Say(); Changed() end) }
        r:SetScript("OnClick", function() if Dropped(r.at) then return end; Pick(r.at, r.at > Count(Cur()) and w.draft or nil); Say(); page.Refresh() end); r:SetScript("OnReceiveDrag", function() Dropped(r.at) end); r:SetScript("OnDragStart", function() w.drag = r.at end)
        r:SetScript("OnDragStop", function() local from = w.drag; w.drag = nil; local n = Count(Cur()); if not from or from > n then return end; for _, o in ipairs(w.rows) do if o:IsShown() and o.IsMouseOver and o:IsMouseOver() then Pick(KT.Move(Cur(), from, math.min(o.at, n))); Say(); return Changed() end end end)
    end
    function w.Scroll(d) local k = Cur(); if k then w.from, w.see = math.max(1, math.min(w.from + d, Count(k) + 1)), nil; page.Refresh() end end
    p:EnableMouseWheel(true); p:SetScript("OnMouseWheel", function(_, d) w.Scroll(d > 0 and -1 or 1) end); w.up = Words(p, small, 0, 0); w.up:ClearAllPoints(); w.up:SetPoint("BOTTOMRIGHT", -10, 6)

    ------------------------------------------------ the text of a block: written, read and judged while you type
    local ed = Ronin.CF("Frame", nil, p); ed:SetSize(WIDE - 32, 128); ed:Hide(); w.ed = ed
    local eb = Ronin.CF("EditBox", nil, ed, "BackdropTemplate"); eb:SetSize(WIDE - 32, 66); eb:SetPoint("TOPLEFT"); if eb.SetMultiLine then eb:SetMultiLine(true) end; eb:SetAutoFocus(false); eb:SetFontObject(txt); eb:SetTextInsets(10, 10, 6, 6); eb:SetMaxLetters(400); eb:SetBackdrop(EDGE); eb:SetBackdropColor(0.04, 0.07, 0.16, 1); w.edit = eb
    w.verdict = Words(ed, small, 4, -71, nil, ""); w.verdict:SetWidth(WIDE - 40); w.verdict:SetJustifyH("LEFT"); w.verdict:SetWordWrap(true); w.guess = {}
    for i = 1, 3 do local c = Chip(ed, "", 92, "Click: Ronin writes it for you", function() w.Guess(i) end); c:SetPoint("TOPLEFT", (i - 1) * 95, -102); w.guess[i] = c end
    w.done = Chip(ed, "Done", 54, nil, function() w.Done() end); w.done:SetPoint("TOPRIGHT", 0, -102); w.stop = Chip(ed, "Cancel", 54, nil, function() w.text = nil; eb:ClearFocus(); Say(); page.Refresh() end); w.stop:SetPoint("RIGHT", w.done, "LEFT", -4, 0)
    local function Before() local t = eb:GetText() or ""; local at = eb.GetCursorPosition and tonumber(eb:GetCursorPosition()) or #t; return t:sub(1, at), t:sub(at + 1) end
    local function Half() local a = Before(); local line = a:match("[^\n]*$"); if line:find("^%s*/%a*$") then return nil end; local x = line:gsub("^%s*/%a+%s*", ""):gsub("%b[]", ""):gsub("reset=%S*%s*", ""); return Trim(x:match("[^,;%[%]]*$")) end      -- the word under your cursor
    local function Set(a, b) eb:SetText(a .. b); if eb.SetCursorPosition then eb:SetCursorPosition(#a) end; w.Judge() end
    function w.Judge()
        local t = eb:GetText() or ""; local ids, bad = KT.FromWords(t); local long = Ronin.Play.Letters(Ronin.Play.Words(ids)) - 255; local e = bad[1]; w.ids = nil
        if Trim(t) == "" then w.verdict:SetText("Write a macro, or click a spell on the right and its name comes in here.") elseif e then w.verdict:SetText("|cffff7a6b" .. e[1] .. "|r |cffff7a6b" .. e[2] .. "|r" .. (e[3] and " Did you mean " .. e[3] .. "?" or "") .. (#bad > 1 and " (" .. #bad - 1 .. " more)" or ""))
        elseif long > 0 then w.verdict:SetText("|cffff7a6bThis is " .. long .. " letters too long for the game.|r") else w.verdict:SetText("|cff61db8cThis works.|r"); w.ids = ids end
        eb:SetBackdropBorderColor(unpack((e and Trim(t) ~= "" or long > 0) and { 1, 0.48, 0.42, 1 } or C.gold)); Lit(w.done, w.ids ~= nil)
        local half, g = Half() or "", {}; if #half >= 2 then local h = half:lower():gsub("^!", ""); for pass = 1, 2 do for _, n in ipairs(KT.Names()) do local at = n:lower():find(h, 1, true); if n:lower() ~= h and at and (pass == 1 and at == 1 or pass == 2 and at > 1) and #g < 3 then g[#g + 1] = n end end end; if #g == 0 and e and e[3] and e[1] == half then g[1] = e[3] end end
        for i, c in ipairs(w.guess) do c.name = g[i]; c:SetShown(g[i] ~= nil); c.label:SetText(g[i] or "") end
    end
    function w.Guess(i) local n, half = w.guess[i].name, Half(); if n and half then local a, b = Before(); Set(a:sub(1, #a - #half) .. n, b) end end
    function w.Insert(n, spell)    -- a click on the right writes for you, with the comma where it belongs
        local a, b = Before(); local line = a:match("[^\n]*$")
        if spell then if Trim(line) == "" then n = "/cast " .. n elseif line:find("^%s*/castsequence") and line:find("[^%s,%]]%s*$") and not line:find("reset=%S*%s*$") and not line:find("^%s*/castsequence%s*$") then n = ", " .. n; a = a:gsub("%s+$", "") elseif not line:find("[%s!]$") then n = " " .. n end
        elseif n:sub(1, 1) == "/" then if Trim(line) ~= "" then n = "\n" .. n end elseif line ~= "" and not line:find("%s$") then n = " " .. n end
        Set(a .. n, b); if eb.SetFocus then eb:SetFocus() end
    end
    function w.Write(at)
        local k = Cur(); local new = at > Count(k); if new and Count(k) >= KT.STEPS then return end; Pick(at); w.text, w.leaf = { at = at, new = new }, 1; Say(); page.Refresh()
        Set(new and "" or Ronin.Play.Words((select(3, KT.Often(k.steps[at])))), ""); if eb.SetFocus then eb:SetFocus() end
    end
    function w.Done()
        w.Judge(); if not w.ids then return end; local k, at = Cur(), w.text.at; if w.text.new and Count(k) == 0 then k.steps = {} end; local old = k.steps[at]; k.steps[at] = (tostring(old or ""):match("^#e?%d+\n") or "") .. w.ids; local ok, why = Fits(k)
        if not ok then k.steps[at] = old; if #k.steps == 0 then k.steps[1] = "" end; w.verdict:SetText("|cffff7a6b" .. why .. "|r"); return end
        w.text, KT.held = nil, nil; eb:ClearFocus(); Say(); Pick(at); Changed()
    end
    eb:SetScript("OnTextChanged", function() if w.text then w.Judge() end end); eb:SetScript("OnCursorChanged", function() if w.text and not w.busy then w.busy = true; w.Judge(); w.busy = nil end end); eb:SetScript("OnEscapePressed", function() eb:ClearFocus() end)

    ------------------------------------------------ right: a block, your spells, and what stands in every press
    local g = Panel(w, WIDE + 10, -38, 720 - WIDE - 10, HIGH); w.pics, w.add = {}, {}; Words(g, mid, 10, -9, 200, "Add a block")
    for i, e in ipairs({ { "spell", "Cast", 48, "One spell for one press." }, { "row", "Castsequence", 94, "Several spells in one block. Each time it comes, the next one is played." }, { "rec", "Record", 58, "Fight with your own hands. Ronin writes a block for every spell you cast." }, { "raw", "Write", 54, "Write the macro yourself. Ronin reads along and tells you what does not work." } }) do
        local c = Chip(g, e[2], e[3], e[4], function() local n = Count(Cur()); if n >= KT.STEPS then Say("A Kata holds " .. KT.STEPS .. " blocks.", true) return page.Refresh() end; w.text = nil; Say(); if e[1] == "raw" then return w.Write(n + 1) elseif e[1] == "rec" then return w.Record() end; Pick(n + 1, e[1]); page.Refresh() end, 28); c:SetPoint("TOPLEFT", ({ 8, 59, 156, 217 })[i], -28); w.add[e[1]] = c
    end
    -- two steps (29 Dec 2026): first only what everybody needs; More opens the rest and stays open. What a block already uses is always said in its line
    function w.Full() return K.DB().kataMore and true or false end
    w.full = Chip(g, "More", 62, "Reset, on whom, every 4th press, macro text, Shift, Ctrl and Alt", function() K.DB().kataMore = not K.DB().kataMore or nil; w.join, w.slot = nil, nil; page.Refresh() end); w.full:SetPoint("TOPRIGHT", -8, -4)
    w.into = Words(g, small, 10, -65, 230, ""); w.next = Sign(g, "next", "More spells", function() w.leaf = w.leaf + 1; page.Refresh() end); w.next:SetPoint("TOPRIGHT", -8, -58)
    function w.Spell(id)
        local k = Cur(); local n, num, ok, why = Count(k), tonumber(id), nil, nil; Say()
        if w.text then return w.Insert(num and Ronin.Play.Name(num) or "/use " .. tostring(id):sub(2), num ~= nil) end
        if w.slot then
            if not num then Say("Only a spell can stand here.", true) else ok, why = KT.SetMod(k, w.slot, num); if ok then Say(Up(w.slot) .. " and your key: " .. Ronin.Play.Name(num) .. "."); w.slot = nil end end
        elseif w.join and w.sel <= n then
            local st = KT.Step(k.steps[w.sel]); st.also = st.also or {}; if #st.also >= 3 then Say("That is enough for one press.", true) else st.also[#st.also + 1] = num or id; ok, why = KT.Put(k, w.sel, st) end; w.join = nil
        elseif w.sel > n then
            local row = w.draft == "row"; if row and not num then Say("A trinket needs a block of its own.", true) return page.Refresh() end
            local at; at, why = KT.Click(k, id); ok = at ~= nil; if ok and row then ok, why = KT.Put(k, at, { kind = "row", ids = { num }, where = "enemy", target = true, fight = true }) end
            if at then if row then Pick(at) else Pick(math.min(at + 1, KT.STEPS)) end end
        else
            local st = KT.Step(k.steps[w.sel])
            if st.kind == "row" then if not num then Say("A trinket needs a block of its own.", true) elseif #st.ids >= MOST then Say("One block holds " .. MOST .. " spells.", true) else st.ids[#st.ids + 1] = num; ok, why = KT.Put(k, w.sel, st) end
            elseif st.kind == "raw" then return w.Write(w.sel)
            else ok, why = KT.Put(k, w.sel, { kind = "spell", ids = { id }, where = num and st.where or "enemy", also = st.also, n = st.n, every = st.every }) end
        end
        if ok == false and why then Say(why, true) end; Changed()
    end
    for i = 1, COLS * LINES do
        local c = Ronin.Pic(g, 34); c:SetPoint("TOPLEFT", 9 + ((i - 1) % COLS) * 37.6, -84 - math.floor((i - 1) / COLS) * 37); w.pics[i] = c; c.n = c:CreateFontString(nil, "OVERLAY", small); c.n:SetPoint("BOTTOMRIGHT", -2, 2); c.n:SetTextColor(1, 0.83, 0.51); c:RegisterForDrag("LeftButton")
        c:SetScript("OnClick", function() if c.id then w.Spell(c.id) end end); c:SetScript("OnDragStart", function() local f = type(C_Spell) == "table" and C_Spell.PickupSpell or PickupSpell; if tonumber(c.id) and type(f) == "function" and not InCombatLockdown() then pcall(f, tonumber(c.id)) end end)
    end
    g:EnableMouseWheel(true); g:SetScript("OnMouseWheel", function(_, d) if w.leaves > 1 then w.leaf = (w.leaf - 1 + (d > 0 and -1 or 1)) % w.leaves + 1; page.Refresh() end end)
    local ev = Ronin.CF("Frame", nil, g); ev:SetSize(278, 90); ev:SetPoint("TOPLEFT", 0, -272); w.every, w.mods, w.opts = ev, {}, {}; Words(ev, mid, 10, -2, 200, "In every press")
    for i, m in ipairs(MODS) do
        local b = Ronin.CF("Button", nil, ev, "BackdropTemplate"); b:SetSize(84, 32); b:SetPoint("TOPLEFT", 9 + (i - 1) * 88, -22); b:SetBackdrop(EDGE); b:SetBackdropColor(0.08, 0.13, 0.26, 1); b:SetBackdropBorderColor(unpack(C.edge)); b.t = b:CreateTexture(nil, "ARTWORK"); b.t:SetSize(24, 24); b.t:SetPoint("RIGHT", -5, 0); if b.t.SetTexCoord then b.t:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
        b.a = Words(b, small, 8, -10, 46, Up(m)); b:RegisterForClicks("LeftButtonUp", "RightButtonUp"); Tip(b, "Click, then click a spell: while you hold " .. Up(m) .. ", your key casts it. Right-click takes it away.")
        b:SetScript("OnClick", function(_, btn) Say(); w.text = nil; if btn == "RightButton" then Opt(Cur())[m] = nil; w.slot = nil; return Changed() end; w.slot = w.slot ~= m and m or nil; page.Refresh() end); w.mods[m] = b
    end
    for i, e in ipairs({ { "find", "Find target", "Every press looks for an enemy when you have none. (/targetenemy)" }, { "hit", "Start attack", "Every press starts your attack. (/startattack)" }, { "first", "Top first", "The upper blocks come more often: 1, then 1 2, then 1 2 3. Put your best spells on top." } }) do
        local b = Chip(ev, e[2], 84, e[3], function() local k = Cur(); Say(); if e[1] == "first" then k.style = k.style == "first" and "row" or "first" else local ok, why = KT.SetOpt(k, e[1], not Opt(k)[e[1]]); if not ok then Say(why, true) end end; Changed() end, 28); b:SetPoint("TOPLEFT", 9 + (i - 1) * 88, -59); w.opts[e[1]] = b
    end
    w.enough = Words(g, small, 10, -300, 258, "This is all you need for a good macro. More opens the rest: reset, on whom, every 4th press, Shift, Ctrl and Alt."); w.enough:SetWordWrap(true)
    local wd = Ronin.CF("Frame", nil, g); wd:SetSize(278, 90); wd:SetPoint("TOPLEFT", 0, -272); w.words = wd; Words(wd, mid, 10, -2, 250, "Words of a macro"); w.word = {}; local x, y = 9, -21
    for i, e in ipairs({ { "/cast", 46, "Casts one spell." }, { "/castsequence", 100, "Several spells, with a comma between them. Each time the next one." }, { "reset=target", 92, "The castsequence begins again at a new target. You can write more: reset=target/combat/10" }, { "[mod:shift]", 80, "Only while you hold Shift. Also mod:ctrl and mod:alt." }, { "[@player]", 72, "On you." }, { "[harm]", 54, "Only on an enemy." }, { "null", 38, "At the end of a castsequence: it waits until it resets." }, { "[@mouseover,help]", 122, "On the friend under your mouse." }, { "[@cursor]", 70, "On the ground where your mouse is." }, { "[combat]", 60, "Only in a fight." } }) do
        if x + e[2] > 272 then x, y = 9, y - 23 end; local c = Chip(wd, e[1], e[2], e[3], function() w.Insert(e[1]) end, 21); c:SetPoint("TOPLEFT", x, y); x = x + e[2] + 3; w.word[i] = c
    end

    ------------------------------------------------ you play, Ronin writes
    local rp = Ronin.CF("Frame", nil, p); rp:SetAllPoints(p); rp:SetFrameLevel(p:GetFrameLevel() + 20); rp:EnableMouse(true); rp:Hide(); w.rec = rp; local rb = rp:CreateTexture(nil, "BACKGROUND"); rb:SetPoint("TOPLEFT", 1, -1); rb:SetPoint("BOTTOMRIGHT", -1, 1); rb:SetTexture(K.WHITE); rb:SetVertexColor(0.04, 0.07, 0.16, 1)
    local rd = Ronin.Put(rp, "H_dot", "ARTWORK", 34, 34, "TOPLEFT", 10, -10); rd:SetVertexColor(1, 0.48, 0.42, 1); Words(rp, mid, 46, -20, 300, "Ronin is writing"); w.recsay = Words(rp, small, 16, -50, 400, ""); w.recsay:SetWordWrap(true); w.recpics = {}
    for i = 1, 40 do local c = Ronin.Pic(rp, 34); c:SetPoint("TOPLEFT", 14 + ((i - 1) % 10) * 40, -100 - math.floor((i - 1) / 10) * 42); c.n = c:CreateFontString(nil, "OVERLAY", small); c.n:SetPoint("BOTTOMRIGHT", -2, 2); c.n:SetTextColor(1, 0.83, 0.51); c:Hide(); w.recpics[i] = c end
    local rs = Chip(rp, "Stop, make blocks", 200, nil, function() w.Record(true) end, 36); rs:SetPoint("BOTTOMLEFT", 14, 14); rs.label:SetFontObject(txt); Lit(rs, true); w.recstop = rs
    local rx = Chip(rp, "Cancel", 100, nil, function() w.Record(false) end, 36); rx:SetPoint("LEFT", rs, "RIGHT", 8, 0); rx.label:SetFontObject(txt); w.reccancel = rx
    local ear = CreateFrame("Frame"); w.ear = ear
    function w.Record(take)
        local R_ = w.tape
        if not R_ then      -- begin
            if Ronin.Bench ~= w then return end; local by = {}; for _, e in ipairs(KT.Book()) do if tonumber(e.id) then by[e.id] = e; by[e.name] = e end end
            w.text = nil; w.tape = { kata = Cur(), by = by, list = {}, all = 0 }; if not pcall(ear.RegisterUnitEvent, ear, "UNIT_SPELLCAST_SUCCEEDED", "player") then pcall(ear.RegisterEvent, ear, "UNIT_SPELLCAST_SUCCEEDED") end; Say(); return page.Refresh()
        end
        ear:UnregisterAllEvents(); w.tape = nil; if not take then Say(); return page.Refresh() end
        local k = R_.kata; if #R_.list == 0 then Say(R_.hidden and "The game hides your spells in this fight. Try it on a training dummy." or "No spell of yours came. Press Record and fight with your own hands.", true); return page.Refresh() end
        if Count(k) == 0 then k.steps = {} end; local put = 0; for _, e in ipairs(R_.list) do if #k.steps < KT.STEPS then k.steps[#k.steps + 1] = KT.Text({ kind = "spell", ids = { e.id }, where = "enemy", n = e.n }); put = put + 1 end end
        Pick(Count(k) + 1); Say("Ronin wrote " .. put .. (put == 1 and " block" or " blocks") .. " from " .. R_.all .. " spells. Look at them and change what you like."); if w.kata == k then Changed() else Ronin.Play.Load() end
    end
    ear:SetScript("OnEvent", function(_, _, unit, _, id)
        local t = w.tape; if not t or unit ~= "player" then return end; if Ronin.Secret and Ronin.Secret(id) then t.hidden = true return end
        local e = t.by[id] or t.by[Ronin.Play.Name(id)]; if not e then return end; local last = t.list[#t.list]; t.all = t.all + 1
        if last and last.id == e.id and last.n < 20 then last.n = last.n + 1 elseif #t.list < KT.STEPS then t.list[#t.list + 1] = { id = e.id, name = e.name, icon = e.icon, n = 1 } end
        if w:IsVisible() then w.Tape() end
    end)
    function w.Tape()
        local t = w.tape; rp:SetShown(t ~= nil); if not t then return end
        w.recsay:SetText(t.all == 0 and "Now fight with your own hands, best on a training dummy. Every spell you cast becomes a block. You can close this window: it goes on until you press Stop." or t.all .. (t.all == 1 and " spell" or " spells") .. " so far. Play the way you like it, then press Stop.")
        for i, c in ipairs(w.recpics) do local e = t.list[i]; c.Show_(e); c.n:SetText(e and e.n > 1 and "x" .. e.n or "") end
    end
    -- an empty Kata: three ways to begin
    local doors = Ronin.CF("Frame", nil, p); doors:SetSize(WIDE - 16, 300); doors:SetPoint("TOPLEFT", 8, -50); w.doors = {}; w.doorframe = doors; Words(doors, mid, 4, -4, 400, "Three ways to begin")
    for i, e in ipairs({ { "1", "Click your spells", "Click them on the right, in the order you want to press them. Each click is one block.", function() Pick(1); page.Refresh() end }, { "2", "Play, and Ronin writes", "Press here, then fight a training dummy with your own hands. Every spell you cast becomes a block.", function() w.Record() end }, { "3", "Write a macro", "You know how macros look? Write or paste one. Ronin reads along and says what does not work.", function() w.Write(1) end } }) do
        local d = Ronin.CF("Button", nil, doors, "BackdropTemplate"); d:SetSize(WIDE - 16, 76); d:SetPoint("TOPLEFT", 0, -26 - (i - 1) * 84); d:SetBackdrop(EDGE); d:SetBackdropColor(0.08, 0.13, 0.26, 1); d:SetBackdropBorderColor(unpack(C.edge)); local q = Words(d, F("RoninFontKataT", K.F_TITLE, 28, 0.93, 0.95, 1), 16, -22, 30, e[1]); q:SetTextColor(0.94, 0.73, 0.36)
        Words(d, mid, 56, -12, 340, e[2]); local z = Words(d, small, 56, -32, 344, e[3]); z:SetWordWrap(true); Tip(d, nil); d:SetScript("OnClick", e[4]); w.doors[i] = d
    end

    ------------------------------------------------ below: what comes out of it, press by press
    local s = Panel(w, 0, -38 - HIGH - 6, 720, 42); w.strip = {}; Words(s, small, 10, -8, 80, "How it plays,"); Words(s, small, 10, -22, 80, "press by press"); w.empty = Words(s, small, 104, -15, 600, "Your presses appear here while you build.")
    for i = 1, 19 do local c = Ronin.Pic(s, 28); c:SetPoint("LEFT", 100 + (i - 1) * 32.3, 0); c.n = c:CreateFontString(nil, "OVERLAY", small); c.n:SetPoint("BOTTOMRIGHT", -1, 1); c.n:SetTextColor(1, 0.83, 0.51); c:Hide(); c:SetScript("OnClick", function() if c.step then Pick(c.step); page.Refresh() end end); w.strip[i] = c end
    local a = Ronin.CF("Button", nil, w, "BackdropTemplate"); a:SetSize(720, 30); a:SetPoint("TOPLEFT", 0, -38 - HIGH - 53); a:SetBackdrop(EDGE); a:SetBackdropColor(0.04, 0.07, 0.16, 1); w.advice = a; a.dot = Ronin.Put(a, "H_dot", "ARTWORK", 24, 24, "LEFT", 6, 0); a.t = a:CreateFontString(nil, "OVERLAY", small); a.t:SetPoint("LEFT", 34, 0); a.t:SetJustifyH("LEFT"); a.t:SetWordWrap(true)
    a:SetScript("OnClick", function() local l = w.found or {}; if #l == 0 then return end; if not w.msg then w.nth = (w.nth or 1) % #l + 1 end; Say(); local e = l[w.nth or 1]; if e and e.at then Pick(e.at) end; page.Refresh() end)
    w.fix = Chip(a, "Repair", 84, "Ronin repairs this one for you.", function() local e = w.found[w.nth or 1]; if e and e.fix then e.fix(); Say(); w.nth = 1; Pick(math.min(w.sel, Count(Cur()) + 1)); Changed() end end); w.fix:SetPoint("RIGHT", -4, 0)

    function w.Place(k) if w.kata ~= k then w.past, w.last = {}, KT.Code(k); w.kata, w.sure, w.nth, w.leaf, w.from, w.msg, w.text = k, nil, 1, 1, 1, nil, nil; Pick(Count(k) + 1) end end
    local function Tall(k, at, n) if w.text and w.text.at == at then return 170 end; if at > n or at ~= w.sel then return 34 end; if not w.Full() then return 62 end; return KT.Step(k.steps[at]).kind == "row" and 120 or 92 end
    function w.Refresh()
        KT.held = nil; KT.held = KT.Book(); local ok, why = pcall(w.Draw); if not w.text then KT.held = nil end; if not ok then error(why, 0) end
    end
    function w.Draw()
        local k = Cur(); local full = w.Full(); if #k.steps == 0 then k.steps[1] = "" end; local n = Count(k); if w.sel > n + 1 then w.sel = n + 1 end; if w.sure and not (w.msg and w.msg[2]) then w.sure = nil end; local last = n < KT.STEPS and n + 1 or n
        if w.shown ~= k or not name.HasFocus or not name:HasFocus() then w.shown = k; name:SetText(k.name); if name.SetCursorPosition then name:SetCursorPosition(0) end end
        local key = Ronin.Play.Keys()["k" .. k.id]; w.key.label:SetText(key and "Key: " .. Ronin.NiceKey(key) or "Choose your key"); Lit(w.key, not key and n > 0); w.del.label:SetText(w.sure == k and "Really?" or "Delete")
        local ok, found = pcall(KT.Look, k); w.found = ok and found or {}; if (w.nth or 1) > #w.found then w.nth = 1 end; local mark = {}; for _, e in ipairs(w.found) do if e.at then mark[e.at] = mark[e.at] or e.bad and "bad" or "hint" end end
        -- the chosen block and the one behind it are always in sight
        if w.see then local h = 0; w.from = math.min(w.from, w.sel); for at = w.from, math.min(w.sel + 1, last) do h = h + Tall(k, at, n) + 4 end; while h > HIGH - 14 and w.from < w.sel do h = h - Tall(k, w.from, n) - 4; w.from = w.from + 1 end end
        local y, shown = -8, 0; ed:Hide()
        for i, r in ipairs(w.rows) do
            local at = w.from + i - 1; local h = Tall(k, at, n); local fits = at <= last and -y + h <= HIGH - 6; r:SetShown(fits); r.at = at
            if fits then
                shown = at; local real, on = at <= n, at == w.sel and not w.slot; local st = real and KT.Step(k.steps[at]) or { kind = at == w.sel and w.draft or "spell", ids = {}, where = "enemy" }; local kind, writes = st.kind, w.text and w.text.at == at; if writes then kind = "raw" end; r.kind = kind; local open = on and real and not writes; local isrow = open and full and kind == "row"
                r:ClearAllPoints(); r:SetPoint("TOPLEFT", 8, y); r:SetHeight(h); y = y - h - 4; r.no:SetText(tostring(at)); local col = COLOUR[kind]; r.bar:SetVertexColor(col[1], col[2], col[3], (real or on) and 1 or 0.35); r.what:SetText((real or on) and LABEL[kind] or "Next"); r.what:SetTextColor(col[1], col[2], col[3])
                local v = real and not writes and KT.Spells(k.steps[at]) or {}; for q, c in ipairs(r.pics) do c.Show_(v[q]); c.tip = on and kind == "row" and "Click: take it out of the row" or nil; c:ClearAllPoints(); c:SetPoint("TOPLEFT", 134 + (q - 1) * 22.8, -4); c:SetSize(#v > 10 and 22 or 26, #v > 10 and 22 or 26); if #v <= 10 then c:ClearAllPoints(); c:SetPoint("TOPLEFT", 134 + (q - 1) * (#v > 8 and 26.5 or 29), -4) end end
                local more = {}; if real and not (open and full) and not writes then if st.where == "me" then more[1] = "on you" elseif st.where == "friend" then more[1] = "on a friend" elseif st.where == "cursor" then more[1] = "at your mouse" end; if st.once then more[#more + 1] = "only once" end; if st.also and not (#v == 2) then more[#more + 1] = "+ same press" end; if st.n and not open then more[#more + 1] = "x" .. st.n elseif st.every then more[#more + 1] = "every " .. st.every .. (({ [2] = "nd", [3] = "rd" })[st.every] or "th") .. " press" end end
                r.a:ClearAllPoints(); r.a:SetPoint("TOPLEFT", real and not writes and 140 + #v * 29 or 134, -10); r.a:SetWidth(math.max(10, 416 - (real and not writes and 140 + #v * 29 or 134) - (mark[at] and 24 or 8)))
                r.a:SetText(writes and "" or not real and (on and (kind == "row" and "Click its spells on the right, one after the other" or "Click a spell on the right") or "Click here, or choose a block on the right") or #v > 6 and "" or (#v == 1 and v[1].name or #v == 0 and "" or st.also and #v == 2 and v[1].name .. " + " .. v[2].name or #v < 4 and v[1].name .. " ..." or "") .. (#more > 0 and (#v > 0 and #v < 4 and ", " or "") .. table.concat(more, ", ") or ""))
                r.dot:SetShown(mark[at] ~= nil and not writes); if mark[at] == "bad" then r.dot:SetVertexColor(1, 0.48, 0.42, 1) else r.dot:SetVertexColor(0.94, 0.73, 0.36, 1) end
                r.reset:SetShown(isrow); for m, c in pairs(r.re) do c:SetShown(isrow); Lit(c, st[m]) end; r.less:SetShown(isrow); r.more:SetShown(isrow); r.once:SetShown(isrow); Lit(r.once, st.once); r.re.secs.label:SetText((st.secs or 10) .. " s")
                local low = isrow and -64 or -36; local raw = kind == "raw"; local aim = open and full and not raw and tonumber(st.ids[1]) ~= nil; r.on:SetShown(aim); r.on:ClearAllPoints(); r.on:SetPoint("TOPLEFT", 42, low - 5); for m, c in pairs(r.aim) do c:SetShown(aim); c:ClearAllPoints(); c:SetPoint("TOPLEFT", c.x, low); Lit(c, st.where == m) end
                r.same:SetShown(open and full and not raw); r.same:ClearAllPoints(); r.same:SetPoint("TOPLEFT", 284, low); Lit(r.same, w.join); r.write:SetShown(open and (full or raw)); r.write:ClearAllPoints(); r.write:SetPoint("TOPLEFT", not full and 300 or raw and 84 or 374, low); if full then low = low - 28 end
                r.comes:SetShown(open); r.comes:ClearAllPoints(); r.comes:SetPoint("TOPLEFT", 42, low - 5); local x = 84; for _, c in ipairs({ r.times, r.every, r.fewer, r.often }) do local on = open and (c ~= r.every or full or st.every); c:SetShown(on); if on then c:ClearAllPoints(); c:SetPoint("TOPLEFT", x, low); x = x + c:GetWidth() + 4 end end
                r.times.label:SetText((st.n or 1) == 1 and "one time" or st.n .. " times"); r.every.label:SetText("every " .. (st.every or 4) .. (({ [2] = "nd", [3] = "rd" })[st.every or 4] or "th") .. " press"); Lit(r.times, not st.every); Lit(r.every, st.every)
                for q, c in ipairs(r.tools) do c:SetShown(open and not (q == 2 and at == 1) and not (q == 3 and at == n)); c:ClearAllPoints(); c:SetPoint("TOPRIGHT", q == 1 and -80 or -6 - (4 - q) * 24, low) end
                r:SetBackdropColor(unpack((on or writes) and { 0.10, 0.19, 0.38, 1 } or real and { 0.08, 0.13, 0.26, 1 } or { 0.04, 0.07, 0.16, 1 })); r:SetBackdropBorderColor(unpack((on or writes) and C.gold or C.edge)); r.box:SetBackdropBorderColor(unpack((on or writes) and C.gold or C.edge)); r.box:SetBackdropColor(0.04, 0.07, 0.16, 1)
                if writes then ed:ClearAllPoints(); ed:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -36); ed:SetFrameLevel(r:GetFrameLevel() + 6); ed:Show() end
            end
        end
        doors:SetShown(n == 0 and not w.text and w.draft == "spell"); w.Tape(); Lit(w.undo, false); w.undo:SetAlpha(#w.past > 0 and 1 or 0.45); 
        w.up:SetText((w.from > 1 or shown < last) and "Mouse wheel: " .. n .. " blocks" or "")
        local st = w.sel <= n and KT.Step(k.steps[w.sel]) or { kind = w.draft }; for m, c in pairs(w.add) do Lit(c, m == "rec" and w.tape or not w.text and w.sel > n and w.draft == m or w.text and w.text.new and m == "raw") end
        local size, book = COLS * LINES, KT.Book(); w.book = book; w.leaves = math.max(1, math.ceil(#book / size)); if w.leaf > w.leaves then w.leaf = 1 end; w.next:SetShown(w.leaves > 1)
        local first = {}; for i = n, 1, -1 do local x = KT.Step(k.steps[i]); for _, l in ipairs({ x.ids, x.also or {} }) do for _, id in ipairs(l) do first[id] = i end end end
        for i, c in ipairs(w.pics) do local e = book[(w.leaf - 1) * size + i]; c.Show_(e); c.n:SetText(e and first[e.id] and tostring(first[e.id]) or ""); if e then local q = KT.Wait(e.id); c.tip = (w.text and "Click: its name comes into the text" or w.slot and "Click: " .. Up(w.slot) .. " casts it" or "Click it, or drag it on a block") .. (q >= 8 and ". Ready again after " .. math.floor(q + 0.5) .. " s" or "") end end
        w.into:SetText(#book == 0 and "Your spellbook is not ready yet" or w.text and "Click: the name comes into your text" or w.slot and "Click the spell for " .. Up(w.slot) or w.join and "Click the spell for the same press" or st.kind == "row" and "Click the next spell of block " .. w.sel or w.sel <= n and "Click another spell for block " .. w.sel or "Click a spell: it is block " .. w.sel)
        local uses = Opt(k); uses = uses.shift or uses.ctrl or uses.alt or uses.find or uses.hit or k.style == "first"; ev:SetShown(not w.text and (full or uses and true or false)); w.enough:SetShown(not w.text and not full and not uses and n > 0); wd:SetShown(w.text ~= nil)
        w.full.label:SetText(full and "Less" or "More"); Lit(w.full, full); w.add.raw:SetShown(full)
        for m, b in pairs(w.mods) do local id = Opt(k)[m]; b.t:SetShown(id ~= nil); if id then b.t:SetTexture(Ronin.SpellIcon(id)) end; b.on = w.slot == m; b:SetBackdropBorderColor(unpack(b.on and C.gold or C.edge)) end
        Lit(w.opts.find, Opt(k).find); Lit(w.opts.hit, Opt(k).hit); Lit(w.opts.first, k.style == "first")
        local good, list = pcall(KT.Preview, k, #w.strip); if not good then list = {} end; w.empty:SetShown(#list == 0)
        for i, c in ipairs(w.strip) do local e = list[i]; c.Show_(e); c.step = e and e.step; c.n:SetText(e and tostring(e.step) or ""); c.tip = e and "Press " .. i .. ", block " .. e.step .. (e.wait and ": not ready yet, the next press goes on" or "") or nil; c.t:SetAlpha(e and e.wait and 0.28 or 1) end
        local e, col, t = w.found[w.nth or 1], { 0.38, 0.86, 0.55 }, nil
        if w.msg then t = w.msg[1]; if w.msg[2] then col = { 1, 0.48, 0.42 } end elseif e then t = (e.at and "Block " .. e.at .. ": " or "") .. e.t .. (#w.found > 1 and " (" .. (w.nth or 1) .. " of " .. #w.found .. ")" or ""); col = e.bad and { 1, 0.48, 0.42 } or { 0.94, 0.73, 0.36 }
        else t = n == 0 and "Ronin looks at every block and tells you when something does not work." or KT.Ran(k) or key and "This works. Press " .. Ronin.NiceKey(key) .. " and play." or "This works. Choose your key and play." end
        local fix = not w.msg and e and e.fix; w.fix:SetShown(fix and true or false); a.t:SetWidth(fix and 590 or 676); a.t:SetText(t); a.dot:SetVertexColor(col[1], col[2], col[3], 1); a:SetBackdropBorderColor(unpack((w.msg and w.msg[2] or e and e.bad) and { 1, 0.48, 0.42, 1 } or C.edge))
    end
    -- the block that your key plays now has a light
    function w.Played(at)
        if not w:IsVisible() then return end; local _, map = KT.Order(Cur()); local step = map and map[at]
        for _, r in ipairs(w.rows) do if r:IsShown() then local on = r.at == step; r.box:SetBackdropColor(unpack(on and { 0.20, 0.88, 0.48, 1 } or { 0.04, 0.07, 0.16, 1 })) end end
    end
    w:SetScript("OnHide", function() Rename(); w.text, KT.held = nil, nil end)
    return w
end
