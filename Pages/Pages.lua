--[[
    The pages of the window that are the same everywhere: the tabs of your class, Check, How it ran, Report and News (29 December 2026).
    Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
    One window, one look: nothing opens on top of another page any more. Every page speaks about the tab you look at and shows only what you have.
]]
local _, Ronin = ...
local GOLD, WHITE_T = "|cfff0bb5c", "|cffedf2ff"
local EDGE
local function Nice(k)
    local pre = ""; k = tostring(k)
    for _, m in ipairs({ { "ALT", "Alt" }, { "CTRL", "Ctrl" }, { "SHIFT", "Shift" }, { "META", "Cmd" } }) do local a = k:match("^" .. m[1] .. "%-(.+)$"); if a then k = a; pre = pre .. m[2] .. " + " end end
    local mouse = k:match("^BUTTON(%d+)$"); if mouse then return pre .. "Mouse " .. mouse end
    if k == "MOUSEWHEELUP" then return pre .. "Wheel up" elseif k == "MOUSEWHEELDOWN" then return pre .. "Wheel down" end
    if type(GetBindingText) == "function" then local ok, t = pcall(GetBindingText, k); if ok and type(t) == "string" and t ~= "" then return pre .. t end end
    return pre .. k
end
Ronin.NiceKey = Nice

local pics
local function PicOf(id)         -- the picture of a spec, as it stands in our list; a hero tree has the one of its class
    if not pics then pics = {}; for _, p in pairs(Ronin.Kit.PACKS) do for _, g in ipairs(p.groups or {}) do if g.seqs and g.seqs[1] and g.icon then pics[g.seqs[1]] = g.icon end end end end
    return pics[id] or 134400
end
---------------------------------------------------------------- one tab for every way your class plays, on Home and on Kata
function Ronin.TabBar(box, y, say)
    local K = Ronin.Kit; local C, F = K.C, K.Font; EDGE = { bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }
    local mid, small = F("RoninFontTabM", K.F_BOLD, 14, 0.93, 0.95, 1), F("RoninFontTabS", K.F_MED, 11, 0.62, 0.69, 0.80)
    local bar = Ronin.CF("Frame", nil, box, "BackdropTemplate"); bar:SetSize(720, 50); bar:SetPoint("TOP", 0, y); bar:SetBackdrop(EDGE); bar:SetBackdropColor(unpack(C.row)); bar:SetBackdropBorderColor(unpack(C.edge)); bar.tabs = {}
    for i = 1, 8 do
        local b = Ronin.CF("Button", nil, bar); b:SetHeight(50)
        b.bg = b:CreateTexture(nil, "BACKGROUND"); b.bg:SetPoint("TOPLEFT", 1, -1); b.bg:SetPoint("BOTTOMRIGHT", -1, 1); b.bg:SetTexture(K.WHITE); b.bg:SetVertexColor(0.94, 0.73, 0.36, 0.13)
        b.line = b:CreateTexture(nil, "ARTWORK"); b.line:SetPoint("BOTTOMLEFT", 1, 0); b.line:SetPoint("BOTTOMRIGHT", -1, 0); b.line:SetHeight(3); b.line:SetTexture(K.WHITE); b.line:SetVertexColor(0.94, 0.73, 0.36, 1)
        b.pic = b:CreateTexture(nil, "ARTWORK"); b.pic:SetSize(32, 32); b.pic:SetPoint("LEFT", 10, 0); if b.pic.SetTexCoord then b.pic:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
        b.label = b:CreateFontString(nil, "OVERLAY", mid); b.label:SetPoint("TOPLEFT", 51, -9); b.label:SetJustifyH("LEFT"); b.label:SetWordWrap(false); b.keys = b:CreateFontString(nil, "OVERLAY", small); b.keys:SetPoint("TOPLEFT", 51, -28); b.keys:SetHeight(14); b.keys:SetJustifyH("LEFT"); b.keys:SetWordWrap(false)
        b:SetScript("OnEnter", function() if not b.on then b.label:SetTextColor(1, 1, 1) end end); b:SetScript("OnLeave", function() if not b.on then b.label:SetTextColor(0.72, 0.78, 0.88) end end)
        b:SetScript("OnClick", function() if b.id and not b.on then Ronin.Choose(b.id, say) end end); b:Hide(); bar.tabs[i] = b
    end
    function bar.Refresh(plan)
        local P = Ronin.Play; local tabs = plan.state == "ok" and plan.canChange and plan.choices and #plan.choices > 1 and #plan.choices <= #bar.tabs
        bar:SetShown(tabs and true or false)
        for i, b in ipairs(bar.tabs) do
            local c = tabs and plan.choices[i]; b:SetShown(c and true or false)
            if c then
                local w, have, mine = 720 / #plan.choices, {}, P.Keys(); b.id, b.on = c.id, plan.hero == c.id or plan.rows[1].key == c.id
                b:SetWidth(w); b:ClearAllPoints(); b:SetPoint("LEFT", (i - 1) * w, 0); b.keys:SetWidth(w - 58); b.label:SetWidth(w - 56); b.pic:SetTexture(PicOf(c.id)); b.pic:SetAlpha(b.on and 1 or 0.75)
                if b.on then for _, r in ipairs(P.rows or {}) do if not r.kata and mine[r.id] then have[#have + 1] = Nice(mine[r.id]) end end else for _, k in ipairs(P.tabkeys and P.tabkeys[c.id] or {}) do have[#have + 1] = Nice(k) end end
                b.label:SetText(plan.retail and c.label or P.Short(c.id, plan)); b.keys:SetText(#have > 0 and table.concat(have, ", ") or plan.retail and "" or "no key yet")
                b.bg:SetShown(b.on); b.line:SetShown(b.on); if b.on then b.label:SetTextColor(0.94, 0.73, 0.36) else b.label:SetTextColor(0.72, 0.78, 0.88) end
            end
        end
        return tabs and true or false
    end
    return bar
end
function Ronin.Choose(id, say)
    if InCombatLockdown() then if say then say("Not in combat. Try again after the fight.") end return end
    Ronin.HomePick(Ronin.HomePlan().pickId, id); if say then say("") end; Ronin.Play.Load()
end

---------------------------------------------------------------- Check: what is good and what is not, one sentence each
local function Names(list) local o = {}; for i, id in ipairs(list) do o[i] = tostring(Ronin.Play.Name(id)) end; return table.concat(o, ", ") end
local function Session() return math.max(0, Ronin.Outbox and Ronin.Outbox.New and Ronin.Outbox.New() or 0) end
local function Level() return tostring(UnitLevel and UnitLevel("player") or "?") end
-- { state = "ok" | "wait" | "no", head, text }
function Ronin.CheckItems()
    local plan, o, P = Ronin.HomePlan(), {}, Ronin.Play
    local function add(state, head, text) o[#o + 1] = { state = state, head = head, text = text } end
    if plan.state ~= "ok" then add("wait", plan.state == "choose" and "Choose what you play" or "No macro yet", plan.state == "choose" and "On Home, press the one you play. Then the check is here." or "Ronin has no macro for this one yet."); return o, plan end
    if plan.retail then
        local res = Ronin.Check(); local mine, miss, later, seen, best = {}, {}, {}, {}, nil
        for _, r in ipairs(plan.rows) do mine[r.key] = true end
        for _, r in ipairs(res) do if mine[r.name] then
            for _, s in ipairs(r.missing) do if not seen[s] then seen[s] = true; miss[#miss + 1] = s end end
            for _, s in ipairs(r.later or {}) do if not seen[s] then seen[s] = true; later[#later + 1] = s end end
            if r.tal and (not best or r.tal.diff < best.diff) then best = r.tal end
        end end
        if #miss > 0 then add("no", "Spells you do not have", table.concat(miss, ", ") .. ". The macro goes on without them. Look at your talents.")
        elseif #later > 0 then add("wait", "Spells of a talent or a later level", table.concat(later, ", ") .. ". They come by themselves when you have them.")
        else add("ok", "Your spells", "You have every spell of this macro.") end
        if best and best.diff == 0 then add("ok", "Your talents", "The Ronin build for " .. best.label .. ".")
        elseif best then add("wait", "Your talents", best.diff .. " different from the Ronin build for " .. best.label .. ". Under Class Guide, Talents has the text to copy.") end
    else
        local wait, seen = {}, {}
        for _, r in ipairs(plan.rows) do for _, id in ipairs(Ronin.Skill.Spells(r.key)) do if not seen[id] then seen[id] = true; if Ronin.Skill.Waits(id) then wait[#wait + 1] = id end end end end
        if #wait > 0 then add("no", "Your class trainer has something for you", Names(wait) .. ". Learn it, and your macro plays it by itself.")
        else add("ok", "Your spells", "Level " .. Level() .. ": you have everything your trainer can give you for " .. P.Short(plan.rows[1].key, plan) .. ".") end
        local tri = Ronin.TrinketIssue and Ronin.TrinketIssue(); if tri then add("no", "Your lower trinket", tri) end
    end
    local n, keys, bar = 0, P.Keys(), P.OnBar(); for _, r in ipairs(P.rows or {}) do if keys[r.id] or bar[r.id] then n = n + 1 end end
    if n == 0 then add("wait", "Your key", "No key yet. On Home, press Choose your key.") else add("ok", "Your key", n == 1 and "One macro has its key." or n .. " macros have their keys.") end
    local st = P.Stolen(); if st then P.Bind(); st = P.Stolen() end; if st then add("no", "Another add-on has your key", Nice(st) .. " plays something of another add-on. Turn that one off, or choose another key on Home.") end
    local sck = Ronin.SelfCastKey and Ronin.SelfCastKey()
    if P.Pad.On() then add("ok", "Your controller", "Your triggers stay free for the bar, so Shift, Ctrl and Alt play no extra spell. Put your interrupt and your heal on the bar too.")
    elseif sck then local k = sck:sub(1, 1) .. sck:sub(2):lower(); add("no", k .. " belongs to the game", "While you hold " .. k .. ", the game casts on yourself. In the game: Options, Combat, Self Cast Key: None. Then /reload.")
    elseif P.busy and P.busy[1] then local b = P.busy[1]; add("wait", Nice(b[1]) .. " does something else", "In the game it is: " .. tostring(type(GetBindingName) == "function" and GetBindingName(b[2]) or b[2]) .. ". So this key never reaches your macro. Free it in the key bindings of the game, or choose another key on Home.")
    else add("ok", "Shift, Ctrl and Alt", "They are free for your macro.") end
    if Ronin.SelfCastOff and Ronin.SelfCastOff() then add("no", "Heals for yourself", "In the game: Options, Combat, turn on Auto Self Cast.") end
    local L, s = Ronin.CombatLog, Session()
    if L and not L.Wanted() then add("no", "Your fights are not saved", "Turn the combat log on: the last line on the left.")
    elseif s > 0 then add("ok", "Your fights", s .. (s == 1 and " press" or " presses") .. " since you logged in. The Ronin Client sends them after you leave the game.")
    else add("wait", "Your fights", "No press in a fight yet. After your first fight the Ronin Client has something to send.") end
    return o, plan
end
function Ronin.CheckPlain()
    local o, plan = Ronin.CheckItems(); local t = { "Ronin check: " .. tostring(plan.title or plan.class) .. (plan.hero and " - " .. plan.hero or "") .. " - level " .. Level() }
    for _, e in ipairs(o) do t[#t + 1] = (e.state == "ok" and "OK " or e.state == "no" and "X " or "~ ") .. e.head .. ": " .. e.text end
    return table.concat(t, " | ")
end

---------------------------------------------------------------- building the pages
local function Base(inner, name, title)
    local K = Ronin.Kit; local C, F = K.C, K.Font; EDGE = { bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }
    local page = Ronin.CF("Frame", nil, inner); page:SetAllPoints(inner); page.fade = K.FadeIn(page)
    local box = Ronin.CF("Frame", nil, page); box:SetSize(720, 596); box:SetPoint("TOP", page, "TOP", 0, -8); page.box = box; Ronin.Halo(box)
    page.F = { big = F("RoninFontPageT", K.F_TITLE, 28, 0.93, 0.95, 1), mid = F("RoninFontPageM", K.F_BOLD, 14, 0.93, 0.95, 1), txt = F("RoninFontPageX", K.F_MED, 12, 0.80, 0.85, 0.94), small = F("RoninFontPageS", K.F_MED, 11, 0.62, 0.69, 0.80) }
    page.title = box:CreateFontString(nil, "OVERLAY", page.F.big); page.title:SetPoint("TOP", 0, -17); page.title:SetText(title)
    page.sub = box:CreateFontString(nil, "OVERLAY", page.F.small); page.sub:SetPoint("TOP", 0, -53)
    function page.Panel(w, h, x, y, gold) local p = Ronin.CF("Frame", nil, box, "BackdropTemplate"); p:SetSize(w, h); p:SetPoint("TOPLEFT", x, y); p:SetBackdrop(EDGE); p:SetBackdropColor(unpack(C.row)); p:SetBackdropBorderColor(unpack(gold and C.gold or C.edge)); return p end
    function page.Text(p, font, x, y, w, words) local t = p:CreateFontString(nil, "OVERLAY", font); t:SetPoint("TOPLEFT", x, y); if w then t:SetWidth(w); t:SetJustifyH("LEFT"); t:SetJustifyV("TOP") end; if t.SetSpacing then t:SetSpacing(3) end; if words then t:SetText(words) end; return t end
    function page.Button(words, w, gold, fn) local b = K.MakeButton(box, words, w, 36, gold); b.label:SetFontObject(page.F.txt); if gold then b.label:SetTextColor(0.027, 0.043, 0.094) end; b:SetScript("OnClick", fn); return b end
    page.foot = box:CreateFontString(nil, "OVERLAY", page.F.small); page.foot:SetPoint("BOTTOMLEFT", 0, 16)
    Ronin[name] = page; page:Hide(); return page, box, K
end
function Ronin.BuildCheck(inner)
    local page, _, K = Base(inner, "CheckPage", "Check"); page.rows = {}
    for i = 1, 7 do
        local r = page.Panel(720, 62, 0, -98 - (i - 1) * 68); r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(24, 24); r.icon:SetPoint("LEFT", 18, 0)
        r.a = page.Text(r, page.F.mid, 60, -11, 640); r.b = page.Text(r, page.F.txt, 60, -33, 646); page.rows[i] = r
    end
    function page.Refresh()
        local o, plan = Ronin.CheckItems(); page.items = o; page.sub:SetText(Ronin.ClassColour(plan) .. (plan.hero and ", " .. plan.hero or "") .. ", level " .. Level())
        for i, r in ipairs(page.rows) do
            local e = o[i]; r:SetShown(e ~= nil)
            if e then r.icon:SetTexture(K.MEDIA .. (e.state == "ok" and "IconOK" or e.state == "no" and "IconNo" or "IconWait") .. ".tga"); r.a:SetText(e.head); r.b:SetText(e.text); r:SetBackdropBorderColor(unpack(e.state == "no" and K.C.gold or K.C.edge)) end
        end
    end
    return page
end
function Ronin.BuildLog(inner)
    local page, _, K = Base(inner, "LogPage", "How it ran"); page.rows, page.from, page.total = {}, 1, 0; page.sub:SetText("What your macros did in your fights. A skipped press is normal, the next one goes on.")
    for i = 1, 3 do
        local r = page.Panel(720, 140, 0, -98 - (i - 1) * 148); r.a = page.Text(r, page.F.mid, 18, -14, 420); r.n = r:CreateFontString(nil, "OVERLAY", page.F.txt); r.n:SetPoint("TOPRIGHT", -18, -15); r.n:SetTextColor(0.94, 0.73, 0.36); r.b = page.Text(r, page.F.txt, 18, -42, 684); page.rows[i] = r
    end
    page.none = page.Panel(720, 84, 0, -98); page.Text(page.none, page.F.mid, 20, -18, 660, "No fight yet"); page.Text(page.none, page.F.txt, 20, -44, 660, "Press your Ronin key in a fight. Then you see here how it went.")
    local cl = page.Button("Clear", 110, false, function() Ronin.ClearLog(); page.from = 1; page.Refresh() end); cl:SetPoint("BOTTOMRIGHT", 0, 4); page.clear = cl
    local nx = page.Button("More", 110, false, function() page.from = page.from + 3; if page.from > page.total then page.from = 1 end; page.Refresh() end); nx:SetPoint("RIGHT", cl, "LEFT", -10, 0); page.more = nx
    function page.Refresh()
        local DB = K.DB(); local log, keys = type(DB.log) == "table" and DB.log or {}, {}
        for k, b in pairs(log) do if type(b) == "table" and (b.presses or 0) > 0 then keys[#keys + 1] = k end end
        table.sort(keys, function(a, b) local x, y = log[a].presses or 0, log[b].presses or 0; if x ~= y then return x > y end return a < b end); page.total = #keys; if page.from > #keys then page.from = 1 end
        page.none:SetShown(#keys == 0); cl:SetShown(#keys > 0); nx:SetShown(#keys > 3)
        for i, r in ipairs(page.rows) do
            local k = keys[page.from + i - 1]; r:SetShown(k ~= nil)
            if k then
                local b, list, lines = log[k], {}, {}; r.a:SetText(Ronin.Play.NameOf(k)); r.n:SetText(b.presses .. " presses, " .. (b.fights or 0) .. (b.fights == 1 and " fight" or " fights"))
                for issue, n in pairs(b.issues or {}) do list[#list + 1] = { issue, n } end; table.sort(list, function(x, y) if x[2] ~= y[2] then return x[2] > y[2] end return x[1] < y[1] end)
                local rnp = Ronin.RnpText and Ronin.RnpText(k, 3); if rnp then lines[1] = "Could come more often: " .. rnp end
                for j = 1, math.min(rnp and 3 or 4, #list) do local sp, msg = Ronin.SoftIssue(list[j][1]); lines[#lines + 1] = GOLD .. "x" .. list[j][2] .. "|r   " .. (sp and WHITE_T .. sp .. "|r  " or "") .. tostring(msg) end
                if #list == 0 then lines[#lines + 1] = "Every press went through." end; r.b:SetText(table.concat(lines, "\n"))
            end
        end
        page.foot:SetText(DB.logOff and "Counting is off. /ronin log on starts it again." or "")
    end
    return page
end
function Ronin.BuildReport(inner)
    local page, _, K = Base(inner, "ReportPage", "Report"); page.sub:SetText("It shows us how your macro really plays. No name, no realm, no account.")
    local a = page.Panel(720, 84, 0, -98, true); page.Text(a, page.F.mid, 20, -16, 660, "With the Ronin Client you do nothing"); page.auto = page.Text(a, page.F.txt, 20, -42, 680)
    local b = page.Panel(720, 340, 0, -192); page.Text(b, page.F.mid, 20, -16, 660, "Without it: copy the text, open the page, paste it there")
    local link = Ronin.CF("EditBox", nil, b, "BackdropTemplate"); link:SetSize(400, 34); link:SetPoint("TOPLEFT", 20, -44); link:SetAutoFocus(false); link:SetFontObject(page.F.txt); link:SetTextInsets(12, 12, 0, 0); link:SetBackdrop(EDGE); link:SetBackdropColor(0.04, 0.07, 0.16, 1); link:SetBackdropBorderColor(unpack(K.C.edge)); link:SetText(Ronin.REPORT_LINK); page.link = link
    link:SetScript("OnEditFocusGained", function() link:HighlightText(); page.foot:SetText("The link is marked. Press Ctrl+C.") end); link:SetScript("OnEscapePressed", function() link:ClearFocus() end); link:SetScript("OnTextChanged", function(self, user) if user then self:SetText(Ronin.REPORT_LINK); self:HighlightText() end end)
    local sf = Ronin.CF("ScrollFrame", nil, b); sf:SetPoint("TOPLEFT", 20, -92); sf:SetSize(680, 232); sf:EnableMouseWheel(true); if sf.SetClipsChildren then sf:SetClipsChildren(true) end
    local eb = Ronin.CF("EditBox", nil, sf); eb:SetMultiLine(true); eb:SetAutoFocus(false); eb:SetFontObject(page.F.small); eb:SetWidth(676); sf:SetScrollChild(eb); page.eb = eb
    sf:SetScript("OnMouseWheel", function(_, d) local max, at = tonumber(sf:GetVerticalScrollRange()) or 0, tonumber(sf:GetVerticalScroll()) or 0; sf:SetVerticalScroll(math.max(0, math.min(max, at - d * 40))) end)
    eb:SetScript("OnEscapePressed", function() eb:ClearFocus() end); eb:SetScript("OnTextChanged", function(self, user) if user and page.text then self:SetText(page.text); self:HighlightText() end end)
    function page.Mark() eb:SetFocus(); eb:HighlightText(); page.foot:SetText("The text is marked. Press Ctrl+C.") end
    local m = page.Button("Mark the text", 160, true, page.Mark); m:SetPoint("BOTTOMRIGHT", 0, 4); page.mark = m
    function page.Refresh()
        local s = Session(); page.auto:SetText(s > 0 and (s .. (s == 1 and " press" or " presses") .. " in your fights since you logged in. The client sends them by itself after you leave the game.") or "No press in a fight since you logged in, so there is nothing to send yet. Play one fight, then leave the game.")
        local ok, t = pcall(Ronin.ReportText); page.text = ok and t or "Ronin could not write the report: " .. tostring(t); eb:SetText(page.text); page.foot:SetText("")
    end
    return page
end
function Ronin.BuildNews(inner)
    local page = Base(inner, "NewsPage", "News"); page.rows = {}
    for i = 1, 6 do local r = page.Panel(720, 62, 0, -98 - (i - 1) * 68); r.no = page.Text(r, page.F.mid, 22, -22); r.no:SetTextColor(0.94, 0.73, 0.36); r.a = page.Text(r, page.F.mid, 60, -11, 640); r.b = page.Text(r, page.F.txt, 60, -33, 646); page.rows[i] = r end
    function page.Refresh()
        local N = Ronin.NEWS or {}; page.sub:SetText("Ronin " .. tostring(N.version) .. ": " .. tostring(N.headline or ""))
        for i, r in ipairs(page.rows) do local e = (N.items or {})[i]; r:SetShown(e ~= nil); if e then r.no:SetText(tostring(i)); r.a:SetText(e[1]); r.b:SetText(e[2]) end end
        page.foot:SetText(N.feedback or ""); local DB = Ronin.Kit.DB(); if DB and N.version then DB.newsSeen = N.version end; if Ronin.NewsBadge then Ronin.NewsBadge() end
    end
    return page
end

---------------------------------------------------------------- the old doors lead to these pages
local open = Ronin.OpenPage
Ronin.ShowCheck = function() open("check") end; Ronin.ShowLog = function() open("log") end; Ronin.ShowNews = function() open("news") end; Ronin.ShowReportPanel = function() open("report") end
Ronin.ShowReport = function() open("report"); Ronin.ReportPage.Mark() end
local old = SlashCmdList["RONIN"]
SlashCmdList["RONIN"] = function(msg, box)
    local m = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if m == "update" or m == "retail" or m == "forever" or m == "quick" or m == "quick start" or m == "start" then return open("home") end
    if m == "kata" or m == "builder" then return open("kata") end; if m == "skin" or m == "skins" then return open("skin") end
    if m == "welcome" or m == "hello" then Ronin.Kit.DB().hello = nil; Ronin.again = true; if Ronin.PlayPage then Ronin.PlayPage.hello.on = nil end; return open("home") end
    if m == "gg" then local DB = Ronin.Kit.DB(); DB.ggOff = not DB.ggOff or nil; return Ronin.Kit.Print(DB.ggOff and "No words at a new level any more. /ronin gg brings them back." or "At a new level Ronin says a kind word again.") end
    if m == "debug" or m == "log debug" then return Ronin.Kit.Print(Ronin.Play.ReportLine()) end
    if m == "help" then return Ronin.Kit.Print("/ronin opens the window. Also: /ronin check, kata, log, report, news, skins, rhythm, combatlog, guide, welcome, gg") end
    return old(msg, box)
end
function Ronin.LoginLine() return "|cff45b0ffRonin " .. Ronin.Kit.VERSION .. "|r is ready. Type |cffffffff/ronin|r" .. (Ronin.NewsUnseen and Ronin.NewsUnseen() and ". There are |cffffffffNews|r" or "") end
