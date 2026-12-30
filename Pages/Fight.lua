--[[
    What the last fight says, and the kind word in the chat (30 December 2026, Ron1n: Home should live, and a level is worth a "GG").
    Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
    A fight is looked at once, when it is over. Nothing here runs between two presses.
]]
local _, Ronin = ...
local function Later(s, f) if type(C_Timer) == "table" and C_Timer.After then C_Timer.After(s, f) else f() end end
---------------------------------------------------------------- the last fight: how long, how many presses, what came, one tip
-- what stood in the way most, as { words of SoftIssue, share of the presses from which it counts, tip }
local WAY = {
    { "was too close", 0.12, "close" }, { "was too far away", 0.12, "far" }, { "needed you to face the target", 0.08, "face" }, { "needed you to stand still", 0.12, "move" },
    { "had no free line to the target", 0.08, "line" }, { "had no target", 0.15, "target" }, { "waited for mana", 0.15, "mana" },
}
local TIP = {
    close = { "The target stood very close", "Take a few steps back, and your shots come again." }, far = { "The target was often too far away", "Stay a little closer, and more of your spells land." },
    face = { "The target was not in front of you", "Turn to it, and your spells come." }, move = { "Some spells want you to stand still", "Stop for a moment when it is safe. While you run, the others go on." },
    line = { "Something stood in the way", "A step to the side, until you see the target freely." }, target = { "Often there was no target", "Pick an enemy first, then press your key." },
    mana = { "Your mana ran low", "Drink before the next fight, and everything is there again." }, slow = { "A little faster helps", "Two or three quiet presses a second are the best." },
    good1 = { "GG, that was a clean fight", "Nothing stood in the way. Just go on like this." }, good2 = { "Well played", "Nothing to repair here. Keep your rhythm." }, good3 = { "Strong fight", "You press, Ronin does the rest. That is how it should be." },
}
Ronin.TIPS = TIP
-- Heart Strike turns into Vampiric Strike: the game knows from which button a spell comes, but only while you have the talent. So it is asked right after the fight (his own Blood fight, 30 Dec 2026: 8 Vampiric Strikes were missing)
local TURN = { [433895] = 206930, [433899] = 206930, [433901] = 206930 }
local function Base(id)
    local b = Ronin.WhyAsk("C_Spell", "GetBaseSpell", id); if not b and type(FindBaseSpellByID) == "function" then local ok, v = pcall(FindBaseSpellByID, id); b = ok and v or nil end
    b = tonumber(b); return b and b ~= id and b or TURN[id]
end
local turn = 0
function Ronin.FightDone(issues, presses, secs, key)
    presses, secs = tonumber(presses) or 0, tonumber(secs) or 0; if presses < 6 or secs < 8 then return end
    local kinds, bad = {}, 0
    for _, list in pairs(issues or {}) do for issue, n in pairs(list) do local _, w = Ronin.SoftIssue(issue); kinds[w] = (kinds[w] or 0) + n; bad = bad + n end end
    local tip, most = nil, 0; for _, e in ipairs(WAY) do local q = (kinds[e[1]] or 0) / presses; if q >= e[2] and q > most then tip, most = e[3], q end end
    if not tip and presses / secs < 1.2 then tip = "slow" end
    if not tip then turn = turn % 3 + 1; tip = "good" .. turn end
    local came = {}; for id, n in pairs(Ronin.casts or {}) do came[#came + 1] = { id, n, Ronin.Kit.IsRetail() and Base(id) or nil } end
    table.sort(came, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end); for i = #came, 41, -1 do came[i] = nil end
    local DB = Ronin.Kit.DB(); if type(DB.fight) ~= "table" then DB.fight = {} end
    DB.fight[Ronin.Play.Who()] = { secs = math.floor(secs + 0.5), presses = presses, tip = tip, came = came, key = key }
    if Ronin.PlayPage and Ronin.PlayPage:IsShown() then Ronin.PlayPage.Refresh() end
end
function Ronin.LastFight() local f = Ronin.Kit.DB().fight; f = type(f) == "table" and f[Ronin.Play.Who()]; return type(f) == "table" and TIP[f.tip] and f or nil end
-- The game also tells of things nobody cast (the second hit of a spell, a trinket that wakes up). Only what stands in your macro or in your spellbook is shown, every rank and every form of a spell once
local function Came(f)
    local mine, at, out, what = {}, {}, {}, Ronin.Sequences[f.key] and f.key; for _, r in ipairs(Ronin.Play.live or {}) do if r.kata and r.key == f.key then what = r.kata end end
    if not what then return out end; for _, e in ipairs(Ronin.KataSpells(what, 60)) do mine[e.id] = true; mine[tostring(e.name)] = true end
    for _, e in ipairs(f.came or {}) do
        local n = tostring(Ronin.Play.Name(e[1]))
        if at[n] then at[n][2] = at[n][2] + e[2] elseif mine[e[1]] or mine[n] or e[3] and (mine[e[3]] or mine[tostring(Ronin.Play.Name(e[3]))]) or Ronin.WhyAsk("C_SpellBook", "IsSpellInSpellBook", e[1]) == true then at[n] = { e[1], e[2], n }; out[#out + 1] = at[n] end
    end
    table.sort(out, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end); return out
end
local function Long(s) if s < 60 then return s .. " s" end return math.floor(s / 60) .. " min " .. s % 60 .. " s" end
-- the card on Home; low = there is little room, only the words
function Ronin.FightCard(box)
    local K = Ronin.Kit; local C, F = K.C, K.Font; local mid, txt, small = F("RoninFontFightM", K.F_BOLD, 15, 0.93, 0.95, 1), F("RoninFontFightX", K.F_MED, 12, 0.80, 0.85, 0.94), F("RoninFontFightS", K.F_MED, 11, 0.62, 0.69, 0.80)
    local c = Ronin.CF("Button", nil, box, "BackdropTemplate"); c:SetSize(720, 112); c:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }); c:SetBackdropColor(unpack(C.row)); c:SetBackdropBorderColor(unpack(C.edge))
    local function Text(font, x, y) local t = c:CreateFontString(nil, "OVERLAY", font); t:SetPoint("TOPLEFT", x, y); t:SetJustifyH("LEFT"); return t end
    c.sign = c:CreateTexture(nil, "ARTWORK"); c.sign:SetSize(46, 46); c.sign:SetPoint("TOPLEFT", 11, -10)
    c.head = Text(mid, 70, -13); c.say = Text(txt, 70, -35); c.nums = c:CreateFontString(nil, "OVERLAY", small); c.nums:SetPoint("TOPRIGHT", -18, -15); c.pics = {}
    for i = 1, 12 do
        local p = Ronin.Pic(c, 30); p:SetPoint("BOTTOMLEFT", 70 + (i - 1) * 52, 13); p.n = c:CreateFontString(nil, "OVERLAY", small); p.n:SetPoint("LEFT", p, "RIGHT", 4, 0); p:Hide(); c.pics[i] = p
    end
    c:SetScript("OnEnter", function() c:SetBackdropColor(0.08, 0.13, 0.26, 1); c:SetBackdropBorderColor(unpack(C.gold)) end); c:SetScript("OnLeave", function() c:SetBackdropColor(unpack(C.row)); c:SetBackdropBorderColor(unpack(C.edge)) end)
    c:SetScript("OnClick", function() K.ShowPage("log") end); c:Hide()
    function c.Show_(f, low)
        local t = TIP[f.tip]; local came = not low and Came(f) or {}; local pics = #came > 0; c:SetHeight(pics and 112 or 66)
        c.sign:SetTexture(K.MEDIA .. (f.tip:find("^good") and "N_st" or "N_kata") .. ".tga"); c.head:SetText(t[1]); c.head:SetTextColor(0.94, 0.73, 0.36); c.say:SetText(t[2]); c.nums:SetText("Your last fight: " .. Long(f.secs) .. ", " .. f.presses .. " presses")
        for i, p in ipairs(c.pics) do local e = came[i]; p.Show_(e and { id = e[1], name = e[3] } or nil); p.n:SetShown(e and true or false); if e then p.n:SetText(tostring(e[2])) end end
        c:Show(); return pics and 112 or 66
    end
    return c
end

---------------------------------------------------------------- a new level: one golden line in the chat, and what joined your macro
local GG = { "GG! Level #, you are doing great.", "Level #! Azeroth can be proud of you.", "Level #. One more step on your road. Well done!", "Ding! Level #. Keep going, we are with you.", "Level #! Look how far you have come.", "GG! Level #. Take a breath, be proud, and go on." }
local TEN, TOP = "Level #! That is a big one. Thank you for taking Ronin with you.", "Level #. You made it to the top. GG, from the heart!"
Ronin.GGS = GG
local new, up, wait, at = {}, nil, false, 0
local function Top() local f = GetMaxLevelForPlayerExpansion or GetMaxPlayerLevel; local ok, n = pcall(f or error); return ok and tonumber(n) or (Ronin.Kit.IsRetail() and 90 or 60) end
local function Say()
    if InCombatLockdown() then wait = true; return end      -- never in a fight: right after it
    wait = false; local out, T = {}, Ronin.Lang.T
    if up then
        at = at % #GG + 1; local t = up >= Top() and TOP or up % 10 == 0 and TEN or GG[at]; out[1] = T((t:gsub("#", tostring(up))))
    end
    if next(new) and (up or not Ronin.Kit.IsRetail()) then      -- Retail tells of new spells at every change of spec too: there only together with a level
        local mine, names, seen = Ronin.Play.Keys(), {}, {}
        for _, r in ipairs(Ronin.Play.live or {}) do if mine[r.id] then for _, e in ipairs(Ronin.KataSpells(r.kata or r.key, 40)) do
            if (new[e.id] or Ronin.Kit.IsRetail() and new[e.name]) and not seen[e.name] then seen[e.name] = true; names[#names + 1] = e.name end end end end
        if #names > 0 then out[#out + 1] = T("New in your macro: " .. table.concat(names, ", ")) .. "." end
    end
    new, up = {}, nil; if #out > 0 then print("|cff45b0ff[Ronin]|r |cfff0bb5c" .. table.concat(out, " ") .. "|r") end
end
local soon = false
local function Soon() if soon then return end; soon = true; Later(2.5, function() soon = false; Say() end) end
local f = CreateFrame("Frame"); for _, e in ipairs({ "PLAYER_LEVEL_UP", "LEARNED_SPELL_IN_TAB", "LEARNED_SPELL_IN_SKILL_LINE", "PLAYER_REGEN_ENABLED" }) do pcall(f.RegisterEvent, f, e) end
f:SetScript("OnEvent", function(_, ev, a)
    if ev == "PLAYER_REGEN_ENABLED" then if wait then wait = false; Soon() end return end
    if Ronin.Kit.DB().ggOff then return end
    if ev == "PLAYER_LEVEL_UP" then up = tonumber(a) or up; if up then Soon() end return end
    if tonumber(a) then new[tonumber(a)] = true; local n = Ronin.Kit.IsRetail() and Ronin.Play.Name(tonumber(a)); if n then new[n] = true end; Soon() end
end)

---------------------------------------------------------------- the first minute: one page, one key
-- a key that already does something in the game (walking, the chat, the map) is not taken here; the buttons of the bars are
function Ronin.Busy(key) local a = type(GetBindingAction) == "function" and GetBindingAction(key) or ""; if type(a) ~= "string" or a == "" or a:find("ACTIONBUTTON") or a:find("ACTIONBAR%d") or a:find("RoninKey", 1, true) then return nil end return type(GetBindingName) == "function" and GetBindingName(a) or a end
function Ronin.BuildHello(page, box, Listen)
    local K = Ronin.Kit; local C, F = K.C, K.Font
    local h = Ronin.CF("Frame", nil, box); h:SetAllPoints(box); h:SetFrameLevel(box:GetFrameLevel() + 2); h:Hide()
    local big, mid, txt, small = F("RoninFontHelloB", K.F_BOLD, 24, 0.94, 0.73, 0.36), F("RoninFontHelloM", K.F_BOLD, 16, 0.93, 0.95, 1), F("RoninFontHelloX", K.F_MED, 14, 0.80, 0.85, 0.94), F("RoninFontHelloS", K.F_MED, 12, 0.62, 0.69, 0.80)
    local function Mid(font, y, w) local t = h:CreateFontString(nil, "OVERLAY", font); t:SetPoint("TOP", 0, y); t:SetWidth(w or 640); t:SetJustifyH("CENTER"); if t.SetSpacing then t:SetSpacing(5) end; return t end
    h.glow = Ronin.Put(h, "W_glow", "BACKGROUND", 640, 380, "TOP", 0, -130); h.glow:SetBlendMode("ADD"); h.glow:SetAlpha(0.30)
    h.sign = Ronin.Put(h, "Icon", "ARTWORK", 96, 96, "TOP", 0, -104); h.a = Mid(mid, -216); h.b = Mid(txt, -246, 560)
    local key = Ronin.CF("Frame", nil, h, "BackdropTemplate"); key:SetSize(420, 84); key:SetPoint("TOP", 0, -316); key:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 2 }); key:SetBackdropColor(0.08, 0.13, 0.26, 1); key:SetBackdropBorderColor(unpack(C.gold))
    h.key = key:CreateFontString(nil, "OVERLAY", big); h.key:SetPoint("CENTER"); h.c = Mid(small, -420, 600)
    h.go = K.MakeButton(h, "Let's play", 200, 42, true); h.go:SetPoint("TOP", -108, -470); h.home = K.MakeButton(h, "Show me Home", 200, 42, false); h.home:SetPoint("TOP", 108, -470)
    function h.Done() K.DB().hello = true; h.on = nil; h:Hide(); page.Refresh() end
    h.go:SetScript("OnClick", function() h.Done(); K.frame():Hide() end); h.home:SetScript("OnClick", h.Done)
    -- soft = the window came by itself (after an update): then a key is only taken after a click, he may be running
    local door = Ronin.CF("Button", nil, key); door:SetAllPoints(key); door:Hide(); door:SetScript("OnClick", function() h.Ask() end)
    door:SetScript("OnEnter", function() key:SetBackdropColor(0.13, 0.20, 0.38, 1) end); door:SetScript("OnLeave", function() key:SetBackdropColor(0.08, 0.13, 0.26, 1) end)
    function h.Ask(busy, soft)
        local back = K.DB().back; h.on = "ask"; h.a:SetText(back and "Welcome back. It is good to see you again." or "Welcome. It is good that you are here.")
        h.b:SetText(back and "Ronin plays its macros by itself now, you need no other add-on for it. Choose your key once, and you are ready. Your old macros are not deleted." or "Ronin has found your class and your macro. Now it needs one thing from you: the key you want to play with.")
        door:SetShown(soft and true or false); h.go:Hide(); h.home:SetShown(soft and true or false); h.home:ClearAllPoints(); h.home:SetPoint("TOP", soft and 0 or 108, -470); h:Show()
        if soft then h.key:SetText("Choose your key"); h.c:SetText("Click here first, then press the key you want to play with."); return end
        h.key:SetText("Press your key now"); h.c:SetText(busy or "Keyboard or mouse button. Esc shows you Home first."); Listen()
    end
    function h.Took(k)
        h.on = "took"; door:Hide(); h.home:ClearAllPoints(); h.home:SetPoint("TOP", 108, -470); h.a:SetText("That was all. You are ready."); h.b:SetText("Go to an enemy and press it, again and again. Every press is the next spell. A skipped press is normal, the next one goes on.")
        h.key:SetText(k); h.c:SetText("You can change it on Home at any time."); h.go:Show(); h.home:Show(); h:Show()
    end
    return h
end
-- After the update from 5.7 or older nobody knows that he has to choose a key: the window opens once by itself, a few seconds after the login, never in a fight or in a dungeon
local first = CreateFrame("Frame"); first:RegisterEvent("PLAYER_LOGIN")
first:SetScript("OnEvent", function()
    local DB = Ronin.Kit.DB(); if DB.hello or DB.back ~= nil then return end
    DB.back = (type(DB.log) == "table" and next(DB.log) ~= nil or DB.last ~= nil or DB.newsSeen ~= nil) and true or false
    if not DB.back then return end
    Later(6, function()
        local inside = type(IsInInstance) == "function" and IsInInstance(); if DB.hello or inside or InCombatLockdown() or next(Ronin.Play.Keys()) ~= nil or Ronin.HomePlan().state == "none" then return end
        if Ronin.PlayPage and Ronin.PlayPage:IsVisible() then return end; Ronin.soft = true; Ronin.OpenPage("home")
    end)
end)
