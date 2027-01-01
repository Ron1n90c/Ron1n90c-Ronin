--[[
    The first page: choose your key and play (29 December 2026).
    Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
]]
local _, Ronin = ...
local K, page
local MODS = { LSHIFT = 1, RSHIFT = 1, LCTRL = 1, RCTRL = 1, LALT = 1, RALT = 1, LMETA = 1, RMETA = 1, UNKNOWN = 1 }
local function Nice(k) return Ronin.NiceKey(k) end
function Ronin.BuildPlay(inner)
    K = Ronin.Kit
    local C, F = K.C, K.Font
    local big, mid = F("RoninFontPlayT", K.F_TITLE, 28, 0.93, 0.95, 1), F("RoninFontPlayM", K.F_BOLD, 14, 0.93, 0.95, 1)
    local txt, small = F("RoninFontPlayX", K.F_MED, 12, 0.80, 0.85, 0.94), F("RoninFontPlayS", K.F_MED, 11, 0.62, 0.69, 0.80)
    page = Ronin.CF("Frame", nil, inner); page:SetAllPoints(inner); page.fade = K.FadeIn(page); Ronin.PlayPage = page
    local box = Ronin.CF("Frame", nil, page); box:SetSize(720, 596); box:SetPoint("TOP", page, "TOP", 0, -8); page.box = box; Ronin.Halo(box)
    local EDGE = { bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }
    local function Text(p, font, x, y, words) local t = p:CreateFontString(nil, "OVERLAY", font); t:SetPoint("TOPLEFT", x, y); if words then t:SetText(words) end; return t end
    page.title = box:CreateFontString(nil, "OVERLAY", big); page.title:SetPoint("TOP", 0, -17)
    page.sub = box:CreateFontString(nil, "OVERLAY", small); page.sub:SetPoint("TOP", 0, -53)
    page.say = box:CreateFontString(nil, "OVERLAY", txt); page.say:SetPoint("BOTTOMLEFT", 0, 6); page.say:SetWidth(700); page.say:SetHeight(32); page.say:SetJustifyH("LEFT"); page.say:SetJustifyV("MIDDLE"); page.say:SetTextColor(0.94, 0.73, 0.36)
    local bar = Ronin.TabBar(box, -94, function(t) page.Say(t) end); page.bar, page.tabs = bar, bar.tabs
    function page.Choose(id) Ronin.Choose(id, page.Say); page.Refresh() end
    local wait                                                             -- the row that waits for a key
    page.rows = {}
    for i = 1, Ronin.Play.MAX do
        local r = Ronin.CF("Frame", nil, box, "BackdropTemplate"); r:SetSize(720, 72); r:SetBackdrop(EDGE); r:SetBackdropColor(unpack(C.row)); r:SetBackdropBorderColor(unpack(C.edge))
        r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(48, 48); r.icon:SetPoint("LEFT", 10, 0); r.t = Text(r, mid, 70, -15); r.s = Text(r, small, 70, -37); r.s:SetJustifyH("LEFT"); r.s:SetWordWrap(false); r.pics = {}
        for q = 1, 8 do local c = Ronin.Pic(r, 24); c:SetPoint("BOTTOMLEFT", 70 + (q - 1) * 28, 9); c:Hide(); r.pics[q] = c end      -- what this macro plays for you
        r.key = K.MakeButton(r, "", 190, 40, false); r.key.label:SetFontObject(mid)
        r.key:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        r.key:SetScript("OnEnter", nil); r.key:SetScript("OnLeave", nil)
        r.key:SetScript("OnClick", function(_, b)
            if InCombatLockdown() then page.Say("Not in combat. Try again after the fight.") return end
            if b == "RightButton" then wait = nil; Ronin.Play.Set(i, nil); page.Say(""); page.Refresh() else page.Listen(i) end
        end)
        r.off = K.MakeButton(r.key, "x", 24, 24, false); r.off:SetPoint("RIGHT", -8, 0); r.off.label:SetFontObject(mid); r.off:SetScript("OnEnter", nil); r.off:SetScript("OnLeave", nil)      -- takes the key away, and the game has it back
        r.off:SetScript("OnClick", function() if InCombatLockdown() then page.Say("Not in combat. Try again after the fight.") return end; wait = nil; Ronin.Play.Set(i, nil); page.Say("The key is free again."); page.Refresh() end)
        r.bar = K.MakeButton(r, "Drag to bar", 108, 40, false); r.bar:SetPoint("RIGHT", -12, 0); r.bar.label:SetFontObject(txt)
        r.bar:RegisterForDrag("LeftButton")
        local function take() local no = Ronin.Play.ToBar(i); page.Say(no or "Now drop it on your bar. Every press is one step.") end
        r.bar:SetScript("OnDragStart", take); r.bar:SetScript("OnClick", take)
        r:Hide(); page.rows[i] = r
    end
    page.pick = {}
    for i = 1, 10 do
        local b = K.MakeButton(box, "", 720, 40, false); b.label:SetFontObject(mid); b:SetPoint("TOPLEFT", 0, -118 - (i - 1) * 46); b:Hide(); page.pick[i] = b; b:SetScript("OnEnter", nil); b:SetScript("OnLeave", nil)
        b:SetScript("OnClick", function() page.Choose(b.id) end)
    end
    -- where you play (Retail: Mythic+, Raid and Delve have their own steps)
    local w = Ronin.CF("Frame", nil, box); w:SetSize(720, 56); page.where = w; Text(w, small, 0, 0, "Where do you play?"); page.place = {}
    for i, e in ipairs({ "Auto", "Mythic+", "Raid", "Delve" }) do
        local b = K.MakeButton(w, e, 118, 34, false); b:SetPoint("TOPLEFT", (i - 1) * 126, -20); b.label:SetFontObject(txt); b.what = e; b:SetScript("OnEnter", nil); b:SetScript("OnLeave", nil)
        b:SetScript("OnClick", function()
            if InCombatLockdown() then page.Say("Not in combat. Try again after the fight.") return end
            Ronin.Play.DB().place = e; Ronin.Play.Load(); page.Refresh()
        end); page.place[i] = b
    end
    page.now = Text(w, txt, 518, -30); page.now:SetTextColor(0.27, 0.69, 1)
    -- the Class Guide: how it plays and what Shift, Ctrl and Alt do
    local h = Ronin.CF("Button", nil, box, "BackdropTemplate"); h:SetSize(720, 58); h:SetBackdrop(EDGE); page.guide = h
    local function lit(on) h:SetBackdropColor(unpack(on and { 0.08, 0.13, 0.26, 1 } or C.row)); h:SetBackdropBorderColor(unpack(C.gold)) end; lit()
    local hi = h:CreateTexture(nil, "ARTWORK"); hi:SetTexture(K.MEDIA .. "N_guide.tga"); hi:SetSize(46, 46); hi:SetPoint("LEFT", 11, 0); Text(h, mid, 70, -11, "Class Guide"); Text(h, small, 70, -32, "How it plays, your keys and tips for your spec")
    local ho = h:CreateFontString(nil, "OVERLAY", mid); ho:SetPoint("RIGHT", -20, 0); ho:SetText("Open"); ho:SetTextColor(0.94, 0.73, 0.36)
    h:SetScript("OnEnter", function() lit(true) end); h:SetScript("OnLeave", function() lit() end); h:SetScript("OnClick", function() K.ShowPage("guide") end)
    page.fight = Ronin.FightCard(box)                                      -- your last fight and one tip
    page.news = box:CreateFontString(nil, "OVERLAY", small); page.news:SetPoint("BOTTOMLEFT", 0, 16)
    page.tiles = {}
    for i, e in ipairs({ { "Check", "IconOK" }, { "My fights", "H_log" }, { "Ronin Client", "H_rep" } }) do
        local b = Ronin.CF("Button", nil, box, "BackdropTemplate"); b:SetSize(233, 56); b:SetPoint("BOTTOMLEFT", (i - 1) * 243.5, 44); b:SetBackdrop(EDGE); b:SetBackdropColor(unpack(C.row)); b:SetBackdropBorderColor(unpack(C.edge))
        b.icon = Ronin.Put(b, e[2], "ARTWORK", 26, 26, "LEFT", 14, 0); if i > 1 then b.icon:SetVertexColor(0.94, 0.73, 0.36, 1) end; b.a = Text(b, mid, 52, -10, e[1]); b.b = Text(b, small, 52, -32)
        b:SetScript("OnEnter", function() b:SetBackdropColor(0.08, 0.13, 0.26, 1); b:SetBackdropBorderColor(unpack(C.gold)) end); b:SetScript("OnLeave", function() b:SetBackdropColor(unpack(C.row)); b:SetBackdropBorderColor(unpack(C.edge)) end); page.tiles[i] = b
    end
    page.tiles[1]:SetScript("OnClick", function() K.ShowPage("check") end); page.tiles[2]:SetScript("OnClick", function() K.ShowPage("log") end)
    page.tiles[3]:SetScript("OnClick", function() Ronin.ShowCopy("Ronin Client", "Free, for Windows and Linux. It sends your fights after you play, without names, and tells you when we answer. Ctrl+C copies the link.", "https://ron1n.cc/client.html") end)
    function page.Say(t) page.say:SetText(t or ""); page.news:SetShown(t == nil or t == "") end

    local function Gold(b, on)
        b:SetBackdropColor(unpack(on and { 0.94, 0.73, 0.36, 1 } or { 0.08, 0.13, 0.26, 1 })); b:SetBackdropBorderColor(unpack(on and C.gold or C.edge)); b.label:SetTextColor(unpack(on and { 0.027, 0.043, 0.094 } or { 0.93, 0.93, 0.98 }))
    end

    ------------------------------------------------ one key press or mouse button, then the keyboard is yours again
    local catch = Ronin.CF("Button", nil, page); catch:SetAllPoints(K.frame()); catch:SetFrameLevel(box:GetFrameLevel() + 40); catch:Hide(); page.catch = catch
    catch:EnableKeyboard(true); catch:EnableMouseWheel(true); catch:RegisterForClicks("AnyUp")
    local hello
    local function Stop() wait = nil; catch:Hide(); if hello.on and not InCombatLockdown() then return hello.Done() end; page.Refresh() end
    local function Took(key)
        local i = wait; if not i or not key then return end
        wait = nil; catch:Hide()
        if InCombatLockdown() then page.Refresh() return end
        key = (IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown() and "SHIFT-" or "") .. key
        if hello.on then      -- the first minute: a key that walks or opens the chat stays what it is
            local busy = Ronin.Busy(key); if busy then return hello.Ask(Nice(key) .. " is already " .. busy .. ". Take another one.") end
            Ronin.Play.Set(i, key); hello.Took(Nice(key)); return page.Refresh()
        end
        local was = Ronin.Play.Set(i, key); page.Refresh()
        page.Say(was and (Nice(key) .. " was " .. was .. ". Now it plays this. Right-click it to undo.") or "")
    end
    catch:SetScript("OnKeyDown", function(_, key) if key == "ESCAPE" then Stop() elseif Ronin.Play.Pad.Is(key) then PadTook(key) elseif not MODS[key] then if Ronin.Play.DB().pad then Ronin.Play.DB().pad = nil; Ronin.Play.Load() end; Took(key) end end)
    -- a controller: its buttons come through a door of their own. A button with a job in the game stays what it is, the macro goes on the bar (Engine.lua, E.Pad)
    local BAR = "Controller: put the macro on your bar with Drag to bar. Then hold your trigger and press its button, as always. All your buttons keep their job."
    local function Bar(t) wait = nil; catch:Hide(); if hello.on then hello.Done() end; page.Refresh(); page.Say(t or BAR) end
    local function PadTook(b)
        local pad = Ronin.Play.Pad; if not wait or type(b) ~= "string" or InCombatLockdown() then return end
        if not Ronin.Play.DB().pad then Ronin.Play.DB().pad = true; Ronin.Play.Load() end
        if pad.Native() and not pad.Free(b) then return Bar() end
        if pad.Mod(b) then return end                       -- this one is Shift, Ctrl or Alt: no key alone
        local full = (IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown() and "SHIFT-" or "") .. b
        local busy = Ronin.Busy(full); if busy then return Bar(Nice(full) .. " is already " .. busy .. ". Take a free button, or put the macro on your bar with Drag to bar.") end
        Took(b)
    end
    if catch.EnableGamePadButton then pcall(function() catch:EnableGamePadButton(true); catch:SetScript("OnGamePadButtonDown", function(_, b) PadTook(b) end) end) end
    catch:SetScript("OnMouseWheel", function(_, d) Took(d > 0 and "MOUSEWHEELUP" or "MOUSEWHEELDOWN") end)
    catch:SetScript("OnClick", function(_, b)
        if b == "LeftButton" or b == "RightButton" then Stop() return end      -- these two stay yours
        Took(b == "MiddleButton" and "BUTTON3" or (b:gsub("Button", "BUTTON")))
    end)
    catch:RegisterEvent("PLAYER_REGEN_DISABLED"); catch:SetScript("OnEvent", function() if wait then Stop() end end)
    function page.Listen(i) wait = i; page.Say(""); catch:Show(); page.Refresh() end
    page:SetScript("OnHide", function() if wait then wait = nil; catch:Hide() end; if hello.on == "took" then Ronin.Kit.DB().hello = true end; hello.on = nil; hello:Hide(); page.Say("") end)
    hello = Ronin.BuildHello(page, box, function() if not wait then wait = 1; catch:Show() end end); page.hello = hello
    local function First()      -- true while the first minute is on the page
        local DB = K.DB(); if DB.hello or InCombatLockdown() then return false end
        if not hello.on and next(Ronin.Play.Keys()) ~= nil and not Ronin.again then DB.hello = true; return false end
        Ronin.again = nil; return true
    end

    function page.Refresh()
        local plan, P = Ronin.HomePlan(), Ronin.Play; page.plan = plan
        if Ronin.CombatLog and Ronin.CombatLog.Label then Ronin.CombatLog.Label() end; if Ronin.NewsBadge then Ronin.NewsBadge() end
        page.title:SetText(Ronin.ClassColour(plan))
        for _, r in ipairs(page.rows) do r:Hide() end; for _, b in ipairs(page.pick) do b:Hide() end; page.bar:Hide()
        page.where:Hide(); page.guide:Hide(); page.fight:Hide(); if hello.on == nil then hello:Hide() end; for _, t in ipairs(page.tiles) do t:Hide() end
        if plan.state == "none" then page.sub:SetText(plan.retail and "Ronin has no macro for this specialization yet" or "Ronin has no macro for your class here yet"); page.news:SetText(""); return end
        if plan.state == "choose" then
            page.sub:SetText(plan.ask or ""); page.news:SetText("")
            for i, c in ipairs(plan.choices or {}) do local b = page.pick[i]; if b then b.id = c.id; b.label:SetText(c.label); Gold(b, false); b:Show() end end
            return
        end
        if First() then page.sub:SetText(plan.auto and ("Found automatically" .. (plan.hero and (": " .. plan.hero) or "")) or plan.hero or ""); page.say:SetText(""); page.news:SetText(""); if not hello.on then hello.Ask(nil, Ronin.soft); Ronin.soft = nil end return end
        local tabs = bar.Refresh(plan)
        page.sub:SetText(tabs and not plan.retail and "Every tab has its own keys, and they all work at the same time" or plan.auto and ("Found automatically" .. (plan.hero and (": " .. plan.hero) or "")) or plan.hero or "")
        local keys, list, any = P.Keys(), P.rows or P.Rows(plan), false; local n = #list; local top = tabs and 154 or 106; local step, high = n > 4 and 64 or 78, n > 4 and 58 or 72
        for i = 1, n do
            local e, r = list[i], page.rows[i]; local k, w8 = keys[e.id], wait == i; any = any or k ~= nil
            r:ClearAllPoints(); r:SetPoint("TOP", 0, -top - (i - 1) * step); r:SetHeight(high); r.label = e.label; r.t:ClearAllPoints(); r.s:ClearAllPoints()
            r.icon:SetTexture(K.MEDIA .. "N_" .. e.kind .. ".tga"); r.t:SetText(e.label); r.s:SetText(w8 and "Keyboard, mouse or controller. Esc leaves it as it was." or e.sub)
            local pics = not w8 and Ronin.KataSpells(e.kata or e.key, k and 8 or 8) or {}; for q, c in ipairs(r.pics) do c.Show_(pics[q]); c:ClearAllPoints(); c:SetPoint("BOTTOMLEFT", 70 + (q - 1) * 28, n > 4 and 5 or 9) end
            if #pics > 0 then r.t:SetPoint("TOPLEFT", 70, n > 4 and -7 or -12); r.s:SetPoint("LEFT", r.t, "RIGHT", 10, -1); else r.t:SetPoint("LEFT", 70, 10); r.s:SetPoint("LEFT", 70, -11) end
            r.key.label:SetText(w8 and "Press a key now" or k and Nice(k) or "Choose your key"); Gold(r.key, w8 or not k)
            local both = (k or P.Pad.On()) and not w8 and true or false; r.key:ClearAllPoints(); r.key:SetPoint("RIGHT", both and -132 or -12, 0); r.key:SetWidth(both and 190 or 230); r.bar:SetShown(both); r.off:SetShown(k ~= nil and not w8)
            r:SetBackdropBorderColor(unpack(w8 and C.gold or C.edge)); r:Show()
        end
        local y = -top - n * step - 12
        if plan.retail then
            page.where:ClearAllPoints(); page.where:SetPoint("TOPLEFT", 0, y); page.where:Show(); y = y - 74
            for _, b in ipairs(page.place) do Gold(b, b.what == P.DB().place) end
            page.now:SetText(P.DB().place == "Auto" and "Now: " .. P.Where() or "")
        end
        local last = Ronin.LastFight(); if last and y > -412 then page.fight:ClearAllPoints(); page.fight:SetPoint("TOPLEFT", 0, y); y = y - page.fight.Show_(last, y <= -366) - 10 end
        page.guide:ClearAllPoints(); page.guide:SetPoint("TOPLEFT", 0, y); local g = (y > -492 and not last or y > -424) and Ronin.GUIDE_OF[plan.rows[1].key] ~= nil; page.guide:SetShown(g); if g then y = y - 68 end
        -- three doors at the bottom: how it stands with your spells, your fights and the client
        local roomy = y >= -470; for i, t in ipairs(page.tiles) do t:SetShown(roomy) end
        if roomy then
            local bad, first = 0, nil; for _, c in ipairs((Ronin.CheckItems())) do if c.state == "no" then bad = bad + 1; first = first or c.head end end
            local t = page.tiles; t[1].icon:SetTexture(K.MEDIA .. (bad > 0 and "IconNo" or "IconOK") .. ".tga"); t[1].b:SetText(bad == 0 and "Everything fits" or first)
            local pr, fi = 0, 0; for _, x in pairs(type(K.DB().log) == "table" and K.DB().log or {}) do if type(x) == "table" then pr = pr + (x.presses or 0); fi = fi + (x.fights or 0) end end
            t[2].b:SetText(pr == 0 and "No fight yet" or pr .. " presses, " .. fi .. (fi == 1 and " fight" or " fights"))
            local s = Ronin.Outbox and Ronin.Outbox.New and Ronin.Outbox.New() or 0; t[3].b:SetText(s > 0 and "Your fights are ready to send" or "Sends your fights by itself")
        end
        if P.Pad.back then P.Pad.back = nil; page.Say(BAR) end
        page.news:SetText(any and "Ready. Press your key and play." or "One key is enough to start.")
    end
    page:Hide(); return page
end
