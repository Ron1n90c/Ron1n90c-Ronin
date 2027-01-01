--[[
    Ronin plays its macros itself (29 December 2026).
    Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
    One press, one step. The order is worked out before the fight from the same steps every Ronin macro has. In a fight nothing is worked out, no timer runs, and
    between two presses this file does nothing at all. Written from the public interface code of the game.
]]
local _, Ronin = ...
local E = { slots = {}, MAX = 6 }
Ronin.Play = E
local load = loadstring or load

---------------------------------------------------------------- 1: from the steps of a version to the order of the presses
local Walk
local function Settle(list)      -- a step with an interval comes again and again between the others
    local plain, again, far = {}, {}, {}
    for i, x in ipairs(list) do if type(x) == "table" then again[#again + 1] = { x[1], x[2] + 1, i } else plain[#plain + 1] = x end end
    local function put(p, x)     -- a place behind the end waits: it is played only when the row grows up to it
        if p <= #plain + 1 then table.insert(plain, p, x) else far[p] = x end
        while far[#plain + 1] do local n = #plain + 1; plain[n] = far[n]; far[n] = nil end
    end
    for _, a in ipairs(again) do
        local gap, at = a[2] == 1 and 2 or a[2], a[3]
        local n = math.ceil((#plain - at) / gap); n = math.ceil((#plain + n - at) / gap)
        for k = 0, n do put(at + k * a[2], a[1]) end
    end
    return plain
end
local function Known(cond)       -- "IsPlayerSpell(768) and UnitLevel('player') >= 40": what this character is and knows
    local f = load("return " .. tostring(cond)); if not f then return false end
    local ok, v = pcall(f); return ok and v and true or false
end
local function Add(out, unit) for _, x in ipairs(unit) do out[#out + 1] = x end end
Walk = function(a)
    if type(a) ~= "table" or a.Disabled then return nil end
    if a.Type == "If" then
        local out = {}
        for _, x in ipairs(a[Known(a.Variable) and 1 or 2] or {}) do local u = Walk(x); if u then Add(out, u) end end
        return out
    elseif a.Type == "Loop" or not a.macro and a[1] then
        local kids, out = {}, {}
        for _, x in ipairs(a) do local u = Walk(x); if u then kids[#kids + 1] = u end end
        for _ = 1, math.max(1, tonumber(a.Repeat) or 1) do
            if a.StepFunction == "Priority" then for n = 1, #kids do for i = 1, n do Add(out, kids[i]) end end
            elseif a.StepFunction == "ReversePriority" then for n = 1, #kids do for i = n, 1, -1 do Add(out, kids[i]) end end
            else for _, u in ipairs(kids) do Add(out, u) end end
        end
        return Settle(out)
    elseif type(a.macro) == "string" then
        if a.Type == "Repeat" then return { { a.macro, tonumber(a.Interval) or tonumber(a.Repeat) or 2 } } end
        return { a.macro }
    end
end
function E.Order(version) local out = {}; for _, a in ipairs(version.Actions or {}) do local u = Walk(a); if u then Add(out, u) end end; return Settle(out) end

---------------------------------------------------------------- 2: the button. Only the game's own secure code runs when you press.
local LOAD = [=[
    TEXT, ORDER, COUNT, AT, FIGHT, LAST = newtable(), newtable(), self:GetAttribute("count"), 0, 0, nil
    for i = 1, self:GetAttribute("texts") do TEXT[i] = self:GetAttribute("t" .. i) end
    for i = 1, COUNT do ORDER[i] = self:GetAttribute("o" .. i) end
]=]
local PRESS = [=[
    if COUNT == 0 then return end
    local c = PlayerInCombat() and 1 or 0
    if c ~= FIGHT then FIGHT = c; AT = 0 end
    AT = AT % COUNT + 1
    self:SetAttribute("at", AT)
    local s = ORDER[AT]
    if s ~= LAST then LAST = s; self:SetAttribute("macrotext", TEXT[s]) end
]=]
local function Slot(i)
    local s = E.slots[i]; if s then return s end
    local b = CreateFrame("Button", "RoninKey" .. i, UIParent, "SecureActionButtonTemplate")
    b:SetSize(1, 1); b:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0); b:SetAlpha(0); b:EnableMouse(false)
    b:RegisterForClicks("AnyDown")                       -- the spell goes off when the key goes down, not when it comes up
    b:SetAttribute("useOnKeyDown", true); b:SetAttribute("type", "macro")
    local h = CreateFrame("Frame", nil, UIParent, "SecureHandlerBaseTemplate")
    s = { button = b, header = h, texts = 0, count = 0 }; E.slots[i] = s
    return s
end
-- A CONTROLLER, any one (1 Jan 2027, a player of 1.0.1: "takes over interact buttons"). Its buttons have a job already: talk, jump, and with a trigger held the spells of the bar.
-- So Ronin never takes a button that has a job. The macro goes on the bar, and there the game itself brings the trigger, the button and the bar together.
E.Pad = {}
local function Var(k) local get = type(C_CVar) == "table" and C_CVar.GetCVar or GetCVar; local ok, v = pcall(get, k); return ok and v or nil end
function E.Pad.Is(key) return type(key) == "string" and (key:gsub("^ALT%-", ""):gsub("^CTRL%-", ""):gsub("^SHIFT%-", "")):find("^PAD%u*%d*") ~= nil end
function E.Pad.Free(key) return key:find("PADPADDLE%d$") ~= nil end                     -- the paddles on the back have no job in the game
function E.Pad.Native() return tostring(Var("InputDeviceInterfaceStyle")) == "1" end      -- the controller window of the game itself (WoW: Forever)
function E.Pad.Mod(key) for _, m in ipairs({ "Shift", "Ctrl", "Alt" }) do if Var("GamePadEmulate" .. m) == key then return true end end return false end
function E.Pad.On() return E.Pad.Native() or E.DB().pad == true end
-- With a controller the triggers are Shift and Ctrl for the game, and you hold one of them for the bar: "only without Shift" would never play. So the macro plays its steps whatever you hold, and the three extra keys are left out.
function E.Pad.Plain(text)
    local out = {}
    for l in text:gmatch("[^\n]+") do
        local cmd, body = l:match("^(/%a+)%s*(.*)$")
        if cmd and body:find("%[[^%]]*mod") then
            local keep = {}
            for part in (body .. ";"):gmatch("([^;]*);") do
                local had, left, rest = 0, "", part:gsub("^%s+", "")
                while rest:sub(1, 1) == "[" do
                    local g, after = rest:match("^%[([^%]]*)%]%s*(.*)$"); if not g then break end
                    had = had + 1; rest = after; local c, no = {}, false
                    for x in g:gmatch("[^,]+") do local w = x:gsub("%s", ""); if w == "mod" or w:find("^mod:") then no = true elseif w ~= "nomod" and not w:find("^nomod:") then c[#c + 1] = w end end
                    if not no then left = left .. "[" .. table.concat(c, ",") .. "]" end
                end
                if had == 0 or left ~= "" then keep[#keep + 1] = (left:gsub("^%[%]$", "") .. (left ~= "" and left ~= "[]" and " " or "") .. rest) end
            end
            if #keep > 0 then out[#out + 1] = (cmd .. " " .. table.concat(keep, "; ")):gsub("%s+$", "") end
        else out[#out + 1] = l end
    end
    return #out > 0 and table.concat(out, "\n") or text
end
local function Fill(i, key, order)
    if #order > 0 and E.Pad.On() then local o, w = {}, {}; for k, t in ipairs(order) do w[t] = w[t] or E.Pad.Plain(t); o[k] = w[t] end; order = o end
    local s = Slot(i); local h, seen, n = s.header, {}, 0
    for k, t in ipairs(order) do
        if not seen[t] then n = n + 1; seen[t] = n; h:SetAttribute("t" .. n, t) end
        h:SetAttribute("o" .. k, seen[t])
    end
    for k = n + 1, s.texts do h:SetAttribute("t" .. k, nil) end
    for k = #order + 1, s.count do h:SetAttribute("o" .. k, nil) end
    s.texts, s.count, s.key = n, #order, key
    h:SetAttribute("texts", n); h:SetAttribute("count", #order); h:Execute(LOAD)
    if not s.on then s.on = true; h:WrapScript(s.button, "OnClick", PRESS); s.button:HookScript("OnClick", function(self) local w = Ronin.Bench; if w and w.kata and w:IsVisible() and s.key == "MyKata" .. w.kata.slot then w.Played(self:GetAttribute("at")) end end) end
    -- our signature, the same as in every Ronin since the first: on the button and on the macro. It is no part of a step, so it costs no letter and no press. A Kata is the player's own and carries none.
    local q = key and Ronin.Sequences[key]; local sig = q and q.MetaData and Ronin.Sign(key) or nil; h:SetAttribute("ronin", sig); if sig then q.MetaData.RoninSig = sig end
    if Ronin.PlaysKey and key then Ronin.PlaysKey(s.button, key) end      -- How it ran, Rhythm and the report count these presses
end

---------------------------------------------------------------- 3: which macro, which steps, which keys
function E.DB()
    local db = Ronin.Kit.DB(); if type(db.play) ~= "table" then db.play = {} end
    local p = db.play; if type(p.keys) ~= "table" then p.keys = {} end; p.place = p.place or "Auto"; return p
end
function E.Who()          -- your keys belong to this character and this spec
    local name, realm = UnitName and UnitName("player") or "?", GetRealmName and GetRealmName() or "?"
    local id = Ronin.Kit.IsRetail() and tostring((Ronin.Kit.PlayerSpec())) or "forever"
    return tostring(name) .. "-" .. tostring(realm) .. "-" .. id
end
function E.Keys() local k = E.DB().keys; local w = E.Who(); if type(k[w]) ~= "table" then k[w] = {} end; return k[w] end
function E.Where()
    if type(GetInstanceInfo) ~= "function" then return "Mythic+" end
    local _, kind, diff = GetInstanceInfo()
    if diff == 208 then return "Delve" end
    return kind == "raid" and "Raid" or "Mythic+"
end
function E.Place() local p = E.DB().place; return p ~= "Auto" and p or E.Where() end
local function VersionOf(seq)
    local place, first = E.Place(), seq.Versions[1]
    for _, v in ipairs(seq.Versions) do if v.Auto then return v end end
    for _, v in ipairs(seq.Versions) do if v.Label == place then return v end end
    return first
end
local function NameOf(num)
    local id = tonumber(num); local n = type(C_Spell) == "table" and C_Spell.GetSpellName and C_Spell.GetSpellName(id) or type(GetSpellInfo) == "function" and GetSpellInfo(id) or nil
    if type(n) == "string" and n ~= "" then return n end
    if id and type(C_Spell) == "table" and type(C_Spell.RequestLoadSpellData) == "function" then pcall(C_Spell.RequestLoadSpellData, id) end      -- 31 Dec 2026: ask for it, the macro is written again in two seconds
    return num
end
-- Power Word: Shield is spell 17: a cast that is nothing but a number is a spell, also a small one. "Call Pet 1" is not. Returns the text and whether a number is left.
local function Small(text)
    local left = false
    local out = text:gsub("[^\n]+", function(l)
        local cmd, body = l:match("^(/cast%a*%s+)(.*)$"); if not cmd then return l end
        local keep = {}; body = body:gsub("%b[]", function(x) keep[#keep + 1] = x; return "\1" end):gsub("reset=%S+", function(x) keep[#keep + 1] = x; return "\2" end)
        body = body:gsub("[^;,]+", function(part)
            local pre, num, post = part:match("^([%s\1\2!]*)(%d+)(%s*)$"); if not num then return part end
            local n = NameOf(num); if n == num then left = true end; return pre .. n .. post
        end)
        local br, rs, a, b = {}, {}, 0, 0; for _, k in ipairs(keep) do if k:sub(1, 1) == "[" then br[#br + 1] = k else rs[#rs + 1] = k end end
        body = body:gsub("\1", function() a = a + 1; return br[a] end):gsub("\2", function() b = b + 1; return rs[b] end); return cmd .. body
    end)
    return out, left
end
function E.Words(text) return (Small(Ronin.LocalText(text))) end
function E.Name(id) return NameOf(id) end
function E.Letters(text) return type(strlenutf8) == "function" and strlenutf8(text) or select(2, text:gsub("[^\128-\191]", "")) end
function E.Raw(key) local seq = Ronin.Sequences[key]; if not seq then return {} end; return E.Order(VersionOf(seq)) end
function E.Texts(key, show)     -- the presses of one macro in your language; second value: a spell whose name the game has not loaded yet
    local order, words, late = nil, {}, false
    if type(key) == "table" then order = Ronin.Katas.Order(key)
    else
        local seq = Ronin.Sequences[key]; if not seq then return {} end
        seq = Ronin.CopySeq(seq); if Ronin.FitLocale then pcall(Ronin.FitLocale, seq) end; order = Ronin.Skill.Row(E.Order(VersionOf(seq)), show, key)      -- only what you have
    end
    local raw = {}
    for i, t in ipairs(order) do
        raw[i] = t
        if not words[t] then
            local w, left = Small(Ronin.LocalText(t)); while type(key) == "table" and E.Letters(w) > 255 and w:find("\n") do w = w:gsub("\n[^\n]*$", "") end      -- a friend's Kata can be longer in your language
            words[t] = w; late = late or left
        end
        order[i] = words[t]
    end
    return order, late, raw
end
function E.Short(id, plan) -- "Feral Druid (Cat)" is Cat, "Arms Warrior" is Arms
    for _, c in ipairs(plan.choices or {}) do if c.id == id then
        local s = c.label:find("Wand") and "Wand" or c.label:match("%((.-)%)") or c.label:gsub("%s*" .. (plan.class or "?") .. "%s*", " "):gsub("^%s+", ""):gsub("%s+$", ""); return s ~= "" and s or c.label
    end end
    return "Extra"
end
-- WoW: Forever: a macro keeps its own key and its own button, whatever you look at: Bear on one key, Cat on another, both ready
local function SlotOf(key)
    key = Ronin.KeyOf(key); local p = E.DB(); if type(p.xslot) ~= "table" then p.xslot, p.xn = {}, 0 end
    if not p.xslot[key] then p.xn = (p.xn or 0) + 1; p.xslot[key] = 20 + p.xn end
    return p.xslot[key]
end
local function Move(plan)         -- keys of the first tests belonged to a place on the page, now they belong to the macro
    local k, p = E.Keys(), E.DB(); if plan.retail or plan.state ~= "ok" then return end
    if plan.rows[1].key == "RoninFDPS_Druid_Cat" and k[2] then k.RoninForever_Druid_AoE = k.RoninForever_Druid_AoE or k[2]; k[2] = nil end
    for i, r in ipairs(plan.rows) do
        if k[i] then
            local own = Ronin.KeyOf(r.key); k[own] = k[own] or k[i]; k[i] = nil; if type(p.xslot) ~= "table" then p.xslot, p.xn = {}, 0 end
            local free = not p.xslot[own]; for _, n in pairs(p.xslot) do if n == i then free = false end end; if free then p.xslot[own] = i end
        end
    end
end
function E.Rows(plan)      -- what this page shows: { id (your key belongs to it), slot (its button, always the same one), key, label, sub, kind }
    plan = plan or Ronin.HomePlan(); local out = {}
    if plan.state == "ok" then for i, r in ipairs(plan.rows) do if i <= 5 then
        out[#out + 1] = { id = plan.retail and i or Ronin.KeyOf(r.key), slot = plan.retail and i or SlotOf(r.key), key = r.key, label = r.label, sub = r.sub, kind = r.kind, of = not plan.retail and E.Short(plan.rows[1].key, plan) or nil }
    end end end
    if Ronin.Katas and plan.state ~= "choose" then for _, k in ipairs(Ronin.Katas.List()) do if #out < E.MAX then out[#out + 1] = { id = "k" .. k.id, slot = 10 + k.slot, key = "MyKata" .. k.slot, kata = k, label = k.name, sub = "Your own Kata", kind = "kata" } end end end
    return out
end
function E.OnBar() local p = E.DB(); if type(p.bar) ~= "table" then p.bar = {} end; local w = E.Who(); if type(p.bar[w]) ~= "table" then p.bar[w] = {} end; return p.bar[w] end
function E.Others(plan)    -- the other ways you play: every macro that has a key or lies on your bar goes on working
    local out, keys, bar, seen = {}, E.Keys(), E.OnBar(), {}; E.tabkeys = {}; if plan.retail or plan.state ~= "ok" then return out end
    for _, r in ipairs(plan.rows) do seen[r.key] = true end
    for _, c in ipairs(plan.choices or {}) do if c.id ~= plan.rows[1].key then
        local q, t = Ronin.HomePlanWith(c.id), {}; E.tabkeys[c.id] = t
        for _, r in ipairs(q and q.state == "ok" and q.rows or {}) do
            local own = Ronin.KeyOf(r.key); if keys[own] then t[#t + 1] = keys[own] end
            if (keys[own] or bar[own]) and not seen[r.key] then seen[r.key] = true; out[#out + 1] = { id = own, slot = SlotOf(r.key), key = r.key, label = r.label, kind = r.kind, of = E.Short(c.id, plan), choice = c.id } end
        end
    end end
    return out
end
-- Your key is a key of the action bar ("1")? On a flying mount, in a vehicle or in a pet battle the game puts other buttons there, and it gets the key back until you are down again.
-- Only the game's own secure code does that, also in a fight. A key that is not on the bar (Mouse 4) never needs it: there everything is as it was.
local function AWAY() return Ronin.Kit.IsRetail() and "[petbattle][vehicleui][overridebar][possessbar][bonusbar:5] away; here" or "[bonusbar:5] away; here" end      -- a word the client does not know would write an error into the chat
local BACK = [=[
    self:ClearBindings()
    if newstate == "here" then for i = 1, 4 do local k = self:GetAttribute("k" .. i); if k then self:SetBindingClick(true, k, self:GetAttribute("click"), "LeftButton") end end end
]=]
local function Base(k) local a = type(GetBindingAction) == "function" and GetBindingAction(k) or ""; return type(a) == "string" and a or "" end
local PET = { HUNTER = true, WARLOCK = true, DEATHKNIGHT = true, MAGE = true }
-- Shift + 1 turns the page of the action bar in the game, and then Shift never reaches the macro. The pages (and the bar of a pet you do not have) Ronin takes over for its key;
-- anything else is yours and stays: Check says it. Returns the keys, and what is taken: { key, what it does }
function E.KeysOf(k)
    local out, busy = { k }, {}; if E.Pad.Is(k) or k:find("^ALT%-") or k:find("^CTRL%-") or k:find("^SHIFT%-") then return out, busy end
    local mine = {}; for _, v in pairs(E.Keys()) do mine[v] = true end
    local tag = type(UnitClass) == "function" and select(2, UnitClass("player")) or ""
    for _, m in ipairs({ "SHIFT-", "CTRL-", "ALT-" }) do
        local a = Base(m .. k)
        if a ~= "" and not mine[m .. k] and not a:find("RoninKey", 1, true) then
            if a:find("^ACTIONPAGE%d") or a == "NEXTACTIONPAGE" or a == "PREVIOUSACTIONPAGE" or a:find("^BONUSACTIONBUTTON") and not PET[tag] then out[#out + 1] = m .. k else busy[#busy + 1] = { m .. k, a } end
        end
    end
    return out, busy
end
-- what the game itself has on your keys: only when that changed (you changed a key of the game, or its keys came late at the login) everything is bound again
local function Theirs() local t = {}; for _, k in pairs(E.Keys()) do for _, m in ipairs({ "", "SHIFT-", "CTRL-", "ALT-" }) do t[#t + 1] = m .. k .. "=" .. Base(m .. k) end end table.sort(t); return table.concat(t, " ") end
function E.Bind()
    if InCombatLockdown() then E.wait = true; return end
    E.theirs = Theirs()
    local keys = E.Keys(); E.busy = {}
    for _, s in pairs(E.slots) do
        ClearOverrideBindings(s.header); if s.driver then UnregisterStateDriver(s.driver, "ronin"); ClearOverrideBindings(s.driver); for i = 1, 4 do s.driver:SetAttribute("k" .. i, nil) end end
        local k = s.id and keys[s.id]
        if k then
            local list, busy = E.KeysOf(k); for _, b in ipairs(busy) do E.busy[#E.busy + 1] = b end
            local owner, here = s.header, true
            if Base(k):find("^ACTIONBUTTON%d") and type(RegisterStateDriver) == "function" and type(SecureCmdOptionParse) == "function" then
                if not s.driver then s.driver = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate"); s.driver:SetAttribute("_onstate-ronin", BACK) end
                owner = s.driver; owner:SetAttribute("click", s.button:GetName()); for i, x in ipairs(list) do owner:SetAttribute("k" .. i, x) end
                here = SecureCmdOptionParse(AWAY()) ~= "away"
            end
            if here then for _, x in ipairs(list) do SetOverrideBindingClick(owner, true, x, s.button:GetName(), "LeftButton") end end
            if owner == s.driver then RegisterStateDriver(owner, "ronin", AWAY()) end
        end
    end
end
-- a key of yours that another add-on holds too (somebody comes from 5.7 and his old add-on still has it): the game plays only one of the two
function E.Stolen()
    if type(GetBindingAction) ~= "function" then return nil end
    if type(SecureCmdOptionParse) == "function" and SecureCmdOptionParse(AWAY()) == "away" then return nil end      -- in the air the bar has its keys, that is right
    local keys = E.Keys(); for _, s in pairs(E.slots) do local k = s.id and keys[s.id]; if k then local ok, a = pcall(GetBindingAction, k, true); if ok and type(a) == "string" and a ~= "" and a:find("^CLICK ") and not a:find("RoninKey", 1, true) then return k end end end
end
function E.Load()
    if not Ronin.Kit then return end
    if InCombatLockdown() then E.wait = true; return end
    E.wait = nil
    Ronin.Skill.Forget(); if Ronin.RnpForget then Ronin.RnpForget() end; E.FollowForm()
    if E.Pad.Native() then local k = E.Keys(); for id, v in pairs(k) do if E.Pad.Is(v) and not E.Pad.Free(v) then k[id] = nil; E.Pad.back = true end end end      -- 1.0.1 took a button that had a job: the controller gets it back
    local plan = Ronin.HomePlan(); Move(plan); E.rows = E.Rows(plan); E.others = E.Others(plan); E.late = false
    local used, all = {}, {}; for _, r in ipairs(E.rows) do all[#all + 1] = r end; for _, r in ipairs(E.others) do all[#all + 1] = r end; E.live = all
    for _, r in ipairs(all) do
        local order, late = E.Texts(r.kata or r.key); Fill(r.slot, r.key, order); E.slots[r.slot].id = r.id; used[r.slot] = true; if late then E.late = true end
    end
    for i, s in pairs(E.slots) do if not used[i] then Fill(i, nil, {}); s.id = nil end end
    E.plan = plan; E.sign = not plan.retail and Ronin.Skill.Sign() or nil; E.Bind()
    if E.late and (E.tries or 0) < 8 and type(C_Timer) == "table" and C_Timer.After then E.tries = (E.tries or 0) + 1; C_Timer.After(2, function() E.Load() end) else E.tries = 0 end
    if Ronin.Outbox then Ronin.Outbox.at = -999 end      -- something is different: the report for the client writes down who you are after the next fight
    E.Repaint()
end
-- every page of the window that is open now
function E.Repaint() for _, n in ipairs({ "PlayPage", "KataPage", "GuidePage", "CheckPage" }) do local p = Ronin[n]; if p and p:IsShown() and p.Refresh then p.Refresh() end end end
-- You are a Cat: the window shows Cat. You are a Bear: it shows Bear. A tab you press yourself stays until you change your form again or open the window again.
local FORM_OF = { cat = "RoninFDPS_Druid_Cat", bear = "RoninForever_Druid" }
function E.FollowForm(new)
    local form = Ronin.Skill.Form(); if form == E.form and not new then return false end; E.form = form
    local id = FORM_OF[form or ""]; if not id or Ronin.Kit.IsRetail() then return false end
    local plan = Ronin.HomePlan(); if not plan.pickId or plan.state == "ok" and plan.rows[1].key == id then return false end
    Ronin.HomePick(plan.pickId, id); return true
end
-- "Cat, Single target": the name of a macro as a player reads it
function E.NameOf(key)
    if type(key) ~= "string" then return "?" end
    for _, r in ipairs(E.live or {}) do if r.key == key then return r.kata and r.label or (r.of and r.of .. ", " or "") .. r.label end end
    local plan = Ronin.HomePlan()
    for _, r in ipairs(plan.rows or {}) do if r.key == key then return (not plan.retail and E.Short(plan.rows[1].key, plan) .. ", " or "") .. r.label end end
    for _, c in ipairs(not plan.retail and plan.choices or {}) do local q = Ronin.HomePlanWith(c.id); for _, r in ipairs(q and q.rows or {}) do if r.key == key then return E.Short(c.id, plan) .. ", " .. r.label end end end
    if key:find("^MyKata") then return "A Kata of yours" end
    return (key:gsub("^Ronin%u*%l*%u*_?", ""):gsub("_", " "))
end
function E.Set(i, key)    -- i = the row; returns what the key did before, if it did something
    if InCombatLockdown() then return nil end
    local r, k, was = (E.rows or E.Rows())[i], E.Keys(), nil; if not r then return nil end
    if key then
        for _, o in ipairs(E.live or {}) do if o ~= r and k[o.id] == key then was = (o.of and o.of .. ", " or "") .. o.label; k[o.id] = nil end end
        for id, v in pairs(k) do if v == key then k[id] = nil end end
        local a = type(GetBindingAction) == "function" and GetBindingAction(key) or ""
        if a and a ~= "" and not a:find("RoninKey", 1, true) then was = was or type(GetBindingName) == "function" and GetBindingName(a) or a end
    end
    k[r.id] = key; E.Load(); return was
end
function E.ToBar(i)   -- a small macro of your character that presses the same button: you can drop it on any bar
    if InCombatLockdown() then return "Not in combat. Try again after the fight." end
    local r = (E.rows or {})[i]; if not r or not E.slots[r.slot] then return "One moment, the macro is not ready yet." end
    local kind = { st = "ST", aoe = "AoE", pvp = "PvP", wand = "Wand", heal = "Heal" }
    local name, body = r.kata and "Ronin Kata " .. r.kata.slot or r.of and "Ronin " .. r.of:sub(1, 5) .. " " .. (kind[r.kind] or "") or r.slot == 1 and "Ronin" or ("Ronin " .. r.label):sub(1, 16), "/click RoninKey" .. r.slot .. " LeftButton 1"
    local id, gen = GetMacroIndexByName(name), "Ronin Key " .. r.slot     -- a General macro is shared by all your characters, so its name is the button it presses
    if not id or id == 0 then id = GetMacroIndexByName(gen); if id and id ~= 0 then name = gen end end
    if not id or id == 0 then
        -- 1 Jan 2027, a player of 1.0: "it says I have no room, but I have many slots open". We counted against 18 on our own. Now the game decides: first your character, then General.
        local ok, new = pcall(CreateMacro, name, 134400, body, true); if not (ok and new) then ok, new = pcall(CreateMacro, gen, 134400, body, false) end
        if not (ok and new) then return "All your macro places are full. Delete one macro and try again." end
        id = new
    else EditMacro(id, name, nil, body) end
    if id then PickupMacro(id); E.OnBar()[r.id] = true end
    return nil
end
function E.Has(key) for _, s in pairs(E.slots) do if s.key == key then return true end end return false end
-- one line for /ronin report
function E.ReportLine()
    local n, own = 0, 0; for _, r in ipairs(E.live or {}) do if E.Keys()[r.id] then n = n + 1 end; if r.kata then own = own + 1 end end
    return "Played by Ronin itself: " .. #(E.live or {}) .. " macros ready, " .. n .. " keys, " .. own .. " own Katas" .. (Ronin.Kit.IsRetail() and ", " .. E.Place() or "") .. (E.late and ", a spell name is missing" or "")
end

local f = CreateFrame("Frame"); f:RegisterEvent("PLAYER_LOGIN")
local pend = false
local function Soon()     -- several events come together: one time is enough
    if pend then return end
    if type(C_Timer) ~= "table" or not C_Timer.After then return E.Load() end
    pend = true; C_Timer.After(0.6, function() pend = false; E.Load() end)
end
f:SetScript("OnEvent", function(_, ev)
    if ev == "PLAYER_LOGIN" then
        if type(C_Timer) == "table" and C_Timer.After then C_Timer.After(5, function() if E.Stolen() then E.Bind() end end) end      -- all others are there now: who binds last has the key
        for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_SPECIALIZATION_CHANGED", "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED", "PLAYER_LEVEL_UP",
            "LEARNED_SPELL_IN_TAB", "LEARNED_SPELL_IN_SKILL_LINE", "SPELLS_CHANGED", "UPDATE_SHAPESHIFT_FORM", "PLAYER_REGEN_ENABLED", "PLAYER_DIFFICULTY_CHANGED", "UPDATE_BINDINGS" }) do pcall(f.RegisterEvent, f, e) end
        E.Load(); if Ronin.Kit.DB().langBack then Ronin.Kit.DB().langBack = nil; if Ronin.OpenPage then Ronin.OpenPage("skin") end end      -- after a new language: back where he was
    elseif ev == "UPDATE_BINDINGS" then if E.theirs and not E.wait and E.theirs ~= Theirs() then E.Bind() end
    elseif ev == "PLAYER_REGEN_ENABLED" then if E.wait or E.look then E.look = nil; E.Load() elseif E.Stolen() then E.Bind() end
    elseif ev == "SPELLS_CHANGED" or ev == "UPDATE_SHAPESHIFT_FORM" then      -- both come often: look first, work only when your spells or your form are different
        if Ronin.Kit.IsRetail() or ev == "UPDATE_SHAPESHIFT_FORM" and Ronin.Skill.Form() == E.form then return end
        if InCombatLockdown() then E.look = true; return end
        if E.asked or type(C_Timer) ~= "table" or not C_Timer.After then return end
        E.asked = true; C_Timer.After(0.4, function()
            E.asked = nil; if InCombatLockdown() then E.look = true; return end
            Ronin.Skill.Forget(); if E.FollowForm() or Ronin.Skill.Sign() ~= E.sign then E.Load() end
        end)
    else Soon() end
end)
