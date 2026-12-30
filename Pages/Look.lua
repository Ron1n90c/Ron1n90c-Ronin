--[[
    The look of the new Ronin: the gold name, the frame, the left side, the opening, spells as pictures (29 December 2026).
    Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
    Every picture is our own drawing; spells show the picture the game itself has for them. Nothing here runs while you play: the game turns the light by itself.
]]
local _, Ronin = ...
Ronin.SIDE = 214
local GOLDEN = {}                                                          -- gold on a bright window is a little darker, so you can read it
local function Golden(t) GOLDEN[#GOLDEN + 1] = t; return t end
local function Put(p, file, layer, w, h, ...) local t = p:CreateTexture(nil, layer); t:SetTexture(Ronin.Kit.MEDIA .. file .. ".tga"); t:SetSize(w, h); if ... then t:SetPoint(...) end; return t end
Ronin.Put = Put

---------------------------------------------------------------- the frame of the window: a corner of gold on each side
function Ronin.Dress(f)
    local top = Ronin.CF("Frame", nil, f); top:SetAllPoints(f); top:SetFrameLevel(f:GetFrameLevel() + 12); if top.EnableMouse then top:EnableMouse(false) end; f.dress = top
    for i, e in ipairs({ { "TOPLEFT", -1, 1 }, { "TOPRIGHT", 1, 1 }, { "BOTTOMLEFT", -1, -1 }, { "BOTTOMRIGHT", 1, -1 } }) do Golden(Put(top, "W_c" .. i, "OVERLAY", 46, 46, e[1], e[2], e[3])) end
    Ronin.Skins.Hand(function(bright) for _, t in ipairs(GOLDEN) do local m = Ronin.Skins.Cur().metal; if bright then t:SetVertexColor(0.80, 0.66, 0.44, 1) elseif m then t:SetVertexColor(0.35 + m[1] * 0.65, 0.35 + m[2] * 0.65, 0.35 + m[3] * 0.65, 1) else t:SetVertexColor(1, 1, 1, 1) end end end)
end
-- light behind the title of every page
function Ronin.Halo(box)
    local g = Put(box, "W_glow", "BACKGROUND", 520, 150, "TOP", 0, 34); g:SetBlendMode("ADD"); g:SetAlpha(0.26)
    Ronin.Skins.Hand(function(bright) g:SetAlpha(bright and 0 or 0.26) end)
    Golden(Put(box, "W_line", "ARTWORK", 300, 18.75, "TOP", 0, -69))
end

---------------------------------------------------------------- the left side: the sign, the name, five doors, how it stands. A door with more behind it opens while you are inside
local marks, doors = {}, {}
function Ronin.SideMark(name)
    local at = name == "report" and "rep" or name == "builder" and "kata" or name; local y = -146
    for _, d in ipairs(doors) do
        local inside = false; for _, c in ipairs(d.kids) do if c.id == at then inside = true end end
        d.on = d.id == at or inside; d.paint(); d:ClearAllPoints(); d:SetPoint("TOPLEFT", 0, y); y = y - 42
        for _, c in ipairs(d.kids) do c:SetShown(d.on); if d.on then c.on = c.id == at; c.paint(); c:ClearAllPoints(); c:SetPoint("TOPLEFT", 0, y + 3); y = y - 29 end end; if d.on and #d.kids > 0 then y = y - 5 end
    end
end
function Ronin.BuildSide(f, go)
    local K = Ronin.Kit; local F = K.Font; local W = Ronin.SIDE
    local bold, med, small = F("RoninFontSideB", K.F_BOLD, 13, 0.93, 0.95, 1), F("RoninFontSide", K.F_MED, 13, 0.80, 0.85, 0.94), F("RoninFontSideS", K.F_MED, 10, 0.62, 0.69, 0.80); local kidf = F("RoninFontSideK", K.F_MED, 12, 0.62, 0.69, 0.80)
    local s = Ronin.CF("Frame", nil, f, "BackdropTemplate"); s:SetPoint("TOPLEFT", 1, -1); s:SetPoint("BOTTOMLEFT", 1, 1); s:SetWidth(W - 2); s:SetFrameLevel(f:GetFrameLevel() + 2)
    local bg = s:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(s); bg:SetTexture(K.WHITE); Ronin.Skins.Hand(function(b) if b then bg:SetVertexColor(1, 1, 1, 0.88) elseif Ronin.Skins.Cur().side then local c = Ronin.Skins.Cur().side; bg:SetVertexColor(c[1], c[2], c[3], 0.80) else bg:SetVertexColor(0.024, 0.040, 0.094, 0.78) end end)
    local ln = s:CreateTexture(nil, "ARTWORK"); ln:SetPoint("TOPRIGHT"); ln:SetPoint("BOTTOMRIGHT"); ln:SetWidth(1); ln:SetColorTexture(0.94, 0.73, 0.36, 0.45)
    local glow = Put(s, "W_glow", "BORDER", 150, 110, "TOP", 0, 12); glow:SetBlendMode("ADD"); Ronin.Skins.Hand(function(b) glow:SetAlpha(b and 0 or 0.30) end)
    Put(s, "Icon", "ARTWORK", 46, 46, "TOP", 0, -16)
    Golden(Put(s, "W_name", "ARTWORK", 148, 37, "TOP", 0, -67)); Golden(Put(s, "W_tag", "ARTWORK", 160, 20, "TOP", 0, -99))
    local function talents()
        local plan = Ronin.HomePlan(); local keys = {}; for _, r in ipairs(plan.rows) do keys[#keys + 1] = r.key end
        if #keys == 0 then go("check") else go("guide"); Ronin.ShowTalents(keys, "Talents for " .. tostring(plan.title)) end
    end
    local list = {
        { "home", "home", "Home", function() go("home") end }, { "kata", "kata", "Kata", function() go("kata") end },
        { "guide", "guide", "Class Guide", function() go("guide") end, { { "guide", "How it plays" }, { "check", "Check" }, K.IsRetail() and { "tal", "Talents", talents } or nil } },
        { "log", "log", "My fights", function() go("log") end, { { "log", "How it ran" }, { "rhythm", "Rhythm", function() K.frame():Hide(); Ronin.Rhythm.Show() end }, { "rep", "Report", function() go("report") end } } },
        { "skin", "more", "Settings", function() go("skin") end, { { "skin", "Skins and language" }, { "news", "News" }, { "links", "Links" } } },
    }
    s.items = {}
    local function Door(id, sign, words, fn, kid)
        local n = Ronin.CF("Button", nil, s); n:SetSize(W - 3, kid and 28 or 40); n:SetFrameLevel(s:GetFrameLevel() + 2); n.id, n.kids = id, {}
        local lit = n:CreateTexture(nil, "BACKGROUND"); lit:SetAllPoints(n); lit:SetColorTexture(0.94, 0.73, 0.36, 0.16); lit:Hide()
        local bar = n:CreateTexture(nil, "ARTWORK"); bar:SetPoint("TOPLEFT"); bar:SetPoint("BOTTOMLEFT"); bar:SetWidth(3); bar:SetColorTexture(0.94, 0.73, 0.36, 1); bar:Hide()
        local ic; if sign then ic = Put(n, "H_" .. sign, "ARTWORK", 20, 20, "LEFT", 24, 0) else ic = Put(n, "H_dot", "ARTWORK", 14, 14, "LEFT", 58, 0) end; ic:SetVertexColor(0.62, 0.69, 0.80, 1)
        local t = n:CreateFontString(nil, "OVERLAY", kid and kidf or med); t:SetPoint("LEFT", kid and 78 or 58, 0); t:SetText(words); n.label = t
        function n.paint(over)
            local on = n.on or over; lit:SetShown(on and true or false); bar:SetShown(n.on and not kid and true or false); lit:SetAlpha(n.on and not kid and 1 or 0.45); if kid and n.on and not over then lit:Hide() end
            if kid then if on then t:SetTextColor(0.94, 0.73, 0.36) else t:SetTextColor(0.62, 0.69, 0.80) end else t:SetFontObject(n.on and bold or med) end
            if on then ic:SetVertexColor(0.94, 0.73, 0.36, 1) else ic:SetVertexColor(0.62, 0.69, 0.80, 1) end
        end
        n:SetScript("OnEnter", function() n.paint(true) end); n:SetScript("OnLeave", function() n.paint() end); n:SetScript("OnClick", fn); return n
    end
    for _, e in ipairs(list) do
        local d = Door(e[1], e[2], e[3], e[4]); doors[#doors + 1] = d
        for q = 1, 3 do local c = e[5] and e[5][q]; if c then local id = c[1]; local k = Door(id, nil, c[2], c[3] or function() go(id) end, true); k:Hide(); d.kids[#d.kids + 1] = k; s.items[id] = k; marks[id] = k end end
        if e[1] == "skin" then      -- something new to read: the door says it, and the News inside
            for _, p in ipairs({ d, s.items.news }) do p.new = p:CreateFontString(nil, "OVERLAY", small); p.new:SetPoint("RIGHT", -18, 0); p.new:SetText("|cfff0bb5cNEW|r"); p.new:Hide() end; s.items.news.door = d
        end
        if not s.items[e[1]] then s.items[e[1]] = d; marks[e[1]] = d end
    end
    Ronin.SideMark("home")
    -- how it stands: the combat log, what drives Ronin, and which version this is
    local L = Ronin.CombatLog; local c = Ronin.CF("Button", nil, s); c:SetSize(W - 3, 24); c:SetPoint("BOTTOMLEFT", 0, 52); c:SetFrameLevel(s:GetFrameLevel() + 2)
    c.dot = Put(c, "H_dot", "ARTWORK", 24, 24, "LEFT", 20, 0); c.dot:SetVertexColor(0.38, 0.86, 0.55, 1)
    c.label = c:CreateFontString(nil, "OVERLAY", med); c.label:SetPoint("LEFT", 50, 0); c.label:SetText("Combat log: On"); c:SetScript("OnClick", function() L.Toggle() end); s.logBtn = c; Ronin.SideLog = c
    Golden(Put(s, "W_rust", "ARTWORK", 152, 19, "BOTTOM", 0, 28))
    local v = s:CreateFontString(nil, "OVERLAY", small); v:SetPoint("BOTTOM", 0, 13); v:SetText((K.IsRetail() and "Retail" or "WoW: Forever") .. "   V" .. K.VERSION)
    Ronin.Side = s; if Ronin.NewsBadge then Ronin.NewsBadge() end
    return s
end

---------------------------------------------------------------- a spell as a picture; under the mouse the game shows its own words about it
function Ronin.SpellIcon(id)
    if id then
        if type(C_Spell) == "table" and C_Spell.GetSpellTexture then local ok, t = pcall(C_Spell.GetSpellTexture, id); if ok and t then return t end end
        if type(GetSpellTexture) == "function" then local ok, t = pcall(GetSpellTexture, id); if ok and t then return t end end
    end
    return 134400
end
function Ronin.Pic(p, size)
    local K = Ronin.Kit; local C = K.C
    local b = Ronin.CF("Button", nil, p, "BackdropTemplate"); b:SetSize(size, size); b:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }); b:SetBackdropColor(0.04, 0.07, 0.16, 1); b:SetBackdropBorderColor(unpack(C.edge))
    b.t = b:CreateTexture(nil, "ARTWORK"); b.t:SetPoint("TOPLEFT", 2, -2); b.t:SetPoint("BOTTOMRIGHT", -2, 2); if b.t.SetTexCoord then b.t:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
    b:SetScript("OnEnter", function()
        b:SetBackdropBorderColor(unpack(C.gold)); if type(GameTooltip) ~= "table" or not GameTooltip.SetOwner then return end
        GameTooltip:SetOwner(b, "ANCHOR_RIGHT"); if not (tonumber(b.id) and GameTooltip.SetSpellByID and pcall(GameTooltip.SetSpellByID, GameTooltip, tonumber(b.id))) then GameTooltip:SetText(Ronin.Lang.T(b.name) or "") end
        if b.tip and GameTooltip.AddLine then GameTooltip:AddLine(Ronin.Lang.T(b.tip), 0.94, 0.73, 0.36) end; GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() b:SetBackdropBorderColor(unpack(C.edge)); if type(GameTooltip) == "table" and GameTooltip.Hide then GameTooltip:Hide() end end)
    function b.Show_(e) b:SetShown(e ~= nil); if e then b.id, b.name = e.id, e.name; b.t:SetTexture(e.icon or Ronin.SpellIcon(e.id)) end end
    return b
end

---------------------------------------------------------------- the opening: once after each login, a second and a half, a click ends it
function Ronin.Opening(f)
    if Ronin.opened or type(C_Timer) ~= "table" or not C_Timer.After then return end
    Ronin.opened = true; if Ronin.Kit.DB().skyOff or Ronin.NO_OPENING then return end              -- who stopped the moving sky wants it calm
    local K = Ronin.Kit; local o = Ronin.CF("Button", nil, f); o:SetPoint("TOPLEFT", 6, -6); o:SetPoint("BOTTOMRIGHT", -6, 6); o:SetFrameLevel(f:GetFrameLevel() + 60)
    local bg = o:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(o); bg:SetTexture(K.WHITE); Ronin.Skins.Hand(function(b) if b then bg:SetVertexColor(0.95, 0.96, 0.99, 0.98) elseif Ronin.Skins.Cur().side then local c = Ronin.Skins.Cur().side; bg:SetVertexColor(c[1], c[2], c[3], 0.98) else bg:SetVertexColor(0.014, 0.022, 0.055, 0.98) end end)
    local glow = Put(o, "W_glow", "BORDER", 760, 520, "CENTER", 0, 40); glow:SetBlendMode("ADD"); glow:SetAlpha(0.35)
    local parts = { Put(o, "Icon", "ARTWORK", 112, 112, "CENTER", 0, 104), Put(o, "W_name", "ARTWORK", 400, 100, "CENTER", 0, 8), Put(o, "W_line", "ARTWORK", 380, 23.75, "CENTER", 0, -42), Put(o, "W_tag", "ARTWORK", 340, 42.5, "CENTER", 0, -68), Put(o, "W_rust", "ARTWORK", 160, 20, "BOTTOM", 0, 34) }
    local function anim(t, order, from, to, delay, dur) local g = t:CreateAnimationGroup(); if type(g) ~= "table" then return end; local a = g:CreateAnimation("Alpha"); if type(a) ~= "table" then return end; a:SetFromAlpha(from); a:SetToAlpha(to); if delay > 0 and a.SetStartDelay then a:SetStartDelay(delay) end; a:SetDuration(dur); if g.SetToFinalAlpha then g:SetToFinalAlpha(true) end; g:Play(); return g end
    for i, t in ipairs(parts) do t:SetAlpha(0); if not anim(t, 1, 0, 1, (i - 1) * 0.12, 0.35) then t:SetAlpha(1) end end
    local function close() if o:IsShown() then o:Hide() end end
    o:SetScript("OnClick", close); C_Timer.After(1.45, function() if o:IsShown() then anim(o, 1, 1, 0, 0, 0.4) end end); C_Timer.After(1.85, close); Ronin.OpeningFrame = o
end
