--[[
    More skins and their page (29 December 2026, Ron1n: skins in the style of the game, and modern ones).
    Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
    A skin says what each Ronin colour becomes. metal = the colour laid over the gold name and corners, side = behind the left side, font = the letters of the game.
]]
local _, Ronin = ...
local S = Ronin.Skins
local function X(h) return { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 } end
local function Hex(c) return string.format("%02x%02x%02x", math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5)) end
local function Mix(a, b, q) local x, y = X(a), X(b); return Hex({ x[1] + (y[1] - x[1]) * q, x[2] + (y[2] - x[2]) * q, x[3] + (y[3] - x[3]) * q }) end
-- one dark skin from a few colours: the window, a box, a button, the line of a box, the accent, and the words
local function Dark(name, sub, bg, row, btn, line, main, soft, mute, more)
    local hi = Mix(main, "ffffff", 0.25)
    local s = { name = name, sub = sub, side = Mix(bg, "000000", 0.25), metal = main,
        fill = { bg = bg, bg2 = bg, pop = Mix(bg, row, 0.4), well = Mix(bg, "000000", 0.30), row = row, btn = btn, btnhi = Mix(btn, main, 0.22), badge = Mix(bg, main, 0.12), gold = main, goldhi = hi, line = line },
        edge = { gold = main, goldhi = hi, blue = main, line = line, edge = line, edge2 = Mix(line, main, 0.25) },
        text = { gold = main, goldhi = hi, blue = Mix(main, "ffffff", 0.35), sky = Mix(main, "ffffff", 0.45), white = "f6f3ee", soft = soft, mute = mute, grey = Mix(mute, "000000", 0.15) },
        tint = { gold = main, sky = hi, blue = main, line = line, mute = mute, grey = mute }, bar = { gold = main, blue = main, edge = line } }
    for k, v in pairs(more or {}) do s[k] = v end; return s
end
local tag = type(UnitClass) == "function" and select(2, UnitClass("player")) or nil
local cc = type(RAID_CLASS_COLORS) == "table" and tag and RAID_CLASS_COLORS[tag]; local own = cc and Hex({ cc.r, cc.g, cc.b }) or "45b0ff"
local lum = X(own); lum = 0.3 * lum[1] + 0.59 * lum[2] + 0.11 * lum[3]; if lum < 0.5 then own = Mix(own, "ffffff", (0.5 - lum) / (1 - lum)) end      -- a dark class colour, bright enough to read
local new = {
    { "modern", Dark("Modern", "Dark stone and bronze, letters of the game", "121110", "211f1c", "322d27", "4d443a", "e2b35c", "ddd6ca", "a39a8c", { font = true }) },
    { "class", Dark("Your class", "Calm grey with the colour of your class", "0f1114", "1b1e24", "282d36", "3b424f", own, "d5dae3", "99a2b1", { metal = "" }) },
    { "midnight", Dark("Midnight", "Deep violet, light of the void", "0e0719", "1d1133", "2e1b52", "4d3380", "c79bff", "dccff0", "a08fc0", { metal = "" }) },
    { "alliance", Dark("Alliance", "Royal blue and bright gold", "05122b", "0d2550", "14387a", "2f5da8", "ffd66b", "d3e0f7", "93a9d0") },
    { "horde", Dark("Horde", "Dark red and iron", "140605", "2a0e0b", "451612", "7a2c20", "ff9d57", "efd9cf", "b8958a") },
}
for _, e in ipairs(new) do local L = e[2]; L.show = { L.fill.bg, L.fill.btn, L.fill.gold }; for _, g in ipairs({ "fill", "edge", "text", "tint", "bar" }) do for n, h in pairs(L[g]) do L[g][n] = X(h) end end; L.metal, L.side = L.metal ~= "" and X(L.metal) or nil, X(L.side)      -- blue or violet over gold would turn green: the gold stays gold there
   ; S.list[e[1]] = L; S.order[#S.order + 1] = e[1] end
S.list.classic.side = { 0.04, 0.025, 0.015 }
function S.Cur() return S.list[S.now] end

---------------------------------------------------------------- the page: every skin as a small window of its own
function Ronin.BuildSkins(inner)
    local K = Ronin.Kit; local C, F = K.C, K.Font
    local big, mid, small = F("RoninFontSkinT", K.F_TITLE, 28, 0.93, 0.95, 1), F("RoninFontSkinM", K.F_BOLD, 14, 0.93, 0.95, 1), F("RoninFontSkinS", K.F_MED, 11, 0.62, 0.69, 0.80)
    local EDGE = { bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }
    local page = Ronin.CF("Frame", nil, inner); page:SetAllPoints(inner); page.fade = K.FadeIn(page); Ronin.SkinPage = page
    local box = Ronin.CF("Frame", nil, page); box:SetSize(720, 596); box:SetPoint("TOP", page, "TOP", 0, -8); Ronin.Halo(box)
    local t = box:CreateFontString(nil, "OVERLAY", big); t:SetPoint("TOP", 0, -17); t:SetText("Skins and language"); local u = box:CreateFontString(nil, "OVERLAY", small); u:SetPoint("TOP", 0, -53); u:SetText("Click one and the whole window wears it")
    page.cards = {}
    for i, key in ipairs(S.order) do
        local d = S.list[key]; local b = Ronin.CF("Button", nil, box, "BackdropTemplate"); b:SetSize(354, 100); b:SetPoint("TOPLEFT", ((i - 1) % 2) * 366, -98 - math.floor((i - 1) / 2) * 108); b:SetBackdrop(EDGE); b.key = key
        -- the small window: its own colours, the same in every skin, so it is made without the skins
        local fl, ed, tx = d.fill or {}, d.edge or {}, d.text or {}
        local function Col(a, n, r, g, z) local c = a[n]; if c then return c[1], c[2], c[3] end return r, g, z end
        local m = CreateFrame("Frame", nil, b); m:SetSize(124, 80); m:SetPoint("LEFT", 10, 0); m:EnableMouse(false)
        local function Bit(layer, x, y, w, h, r, g, z) local q = m:CreateTexture(nil, layer); q:SetPoint("TOPLEFT", x, -y); q:SetSize(w, h); q:SetColorTexture(r, g, z, 1); return q end
        Bit("BACKGROUND", 0, 0, 124, 80, Col(ed, "gold", 0.94, 0.73, 0.36)); Bit("BORDER", 1, 1, 122, 78, Col(fl, "bg", 0.027, 0.043, 0.094)); Bit("ARTWORK", 1, 1, 30, 78, Col(fl, "pop", 0.03, 0.05, 0.12))
        for q = 1, 5 do Bit("OVERLAY", 7, 12 + q * 10, 18, 3, Col(q == 1 and tx or tx, q == 1 and "gold" or "mute", q == 1 and 0.94 or 0.62, q == 1 and 0.73 or 0.69, q == 1 and 0.36 or 0.80)) end
        Bit("OVERLAY", 57, 8, 40, 4, Col(tx, "white", 0.93, 0.93, 0.98))
        for q = 1, 3 do Bit("ARTWORK", 38, 6 + q * 15, 79, 12, Col(fl, "row", 0.059, 0.090, 0.188)); Bit("OVERLAY", 42, 10 + q * 15, 26, 3, Col(tx, "soft", 0.80, 0.85, 0.94)); Bit("OVERLAY", 92, 9 + q * 15, 21, 6, Col(fl, q == 1 and "gold" or "btn", q == 1 and 0.94 or 0.08, q == 1 and 0.73 or 0.13, q == 1 and 0.36 or 0.26)) end
        local n = b:CreateFontString(nil, "OVERLAY", mid); n:SetPoint("TOPLEFT", 148, -20); n:SetText(d.name)
        local s = b:CreateFontString(nil, "OVERLAY", small); s:SetPoint("TOPLEFT", 148, -40); s:SetWidth(196); s:SetJustifyH("LEFT"); s:SetWordWrap(true); s:SetText(d.sub)
        b.now = b:CreateFontString(nil, "OVERLAY", small); b.now:SetPoint("BOTTOMLEFT", 148, 12); b.now:SetText("|cfff0bb5cYou wear it now|r")
        function b.mark(over) local on = S.now == key; b.now:SetShown(on); b:SetBackdropColor(unpack((on or over) and { 0.08, 0.13, 0.26, 1 } or C.row)); b:SetBackdropBorderColor(unpack((on or over) and C.gold or C.edge)) end
        b:SetScript("OnEnter", function() b.mark(true) end); b:SetScript("OnLeave", function() b.mark() end)
        b:SetScript("OnClick", function() K.DB().skin = key; S.Apply(key); page.Refresh(); if type(page.fade) == "table" and page.fade.Play then page.fade:Stop(); page.fade:Play() end end); page.cards[i] = b
    end
    local sk = K.MakeButton(box, "", 354, 40, false); sk:SetPoint("TOPLEFT", 0, -540); page.skyBtn = sk
    sk:SetScript("OnClick", function() K.DB().skyOff = not K.DB().skyOff or nil; page.Refresh(); Ronin.SkyRun() end)
    -- the language of the window: his game says it, or he chooses it here
    local L = Ronin.Lang; page.lang = {}; local h = box:CreateFontString(nil, "OVERLAY", small); h:SetPoint("TOPLEFT", 366, -539); h:SetWidth(354); h:SetJustifyH("LEFT"); h:SetWordWrap(false); h:SetText("The window loads once, your macros stay the same.")
    local w = (354 - (#L.order - 1) * 4) / #L.order      -- two letters each, the whole name when the mouse is on it
    for i, k in ipairs(L.order) do
        local b = K.MakeButton(box, L.short[k] or k:upper(), w, 24, L.now == k); b:SetPoint("TOPLEFT", 366 + (i - 1) * (w + 4), -556); b:SetScript("OnClick", function() L.Choose(k) end); page.lang[k] = b
        b:HookScript("OnEnter", function() if type(GameTooltip) == "table" and GameTooltip.SetOwner then GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:SetText(L.names[k], 1, 1, 1, 1, true); GameTooltip:Show() end end)
        b:HookScript("OnLeave", function() if type(GameTooltip) == "table" and GameTooltip.Hide then GameTooltip:Hide() end end)
    end
    function page.Refresh() for _, b in ipairs(page.cards) do b.mark() end; sk.label:SetText(K.DB().skyOff and "Moving sky: Off" or "Moving sky: On") end
    page:Hide(); return page
end
Ronin.ShowSkins = function() Ronin.OpenPage("skin") end
