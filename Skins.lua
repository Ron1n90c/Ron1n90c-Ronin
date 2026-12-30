-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
--[[
    Ronin Skins (26 Dec 2026, Ron1n: some players want it classic, some want it light, not dark). Loads before the windows.
    Every colour of Ronin goes through here: the windows are written once in the Ronin colours, a skin says what each of these colours
    becomes. So a new window gets every skin by itself. Only looks: no click, no macro and no key is touched.
]]
local _, Ronin = ...
local S = { order = { "ronin", "classic", "light" }, now = "ronin" }
Ronin.Skins = S

local function X(h) return { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 } end
-- the Ronin colours by name
local BASE = {
    bg = { 0.027, 0.043, 0.094 }, bg2 = { 0.020, 0.032, 0.074 }, pop = { 0.03, 0.05, 0.12 }, well = { 0.04, 0.07, 0.16 }, row = { 0.059, 0.090, 0.188 },
    btn = { 0.08, 0.13, 0.26 }, btnhi = { 0.10, 0.19, 0.38 }, badge = { 0.10, 0.09, 0.11 },
    gold = { 0.94, 0.73, 0.36 }, goldhi = { 1.00, 0.83, 0.51 }, blue = { 0.27, 0.69, 1.00 }, sky = { 0.55, 0.78, 1.00 }, line = { 0.16, 0.42, 0.70 },
    edge = { 0.20, 0.29, 0.50 }, edge2 = { 0.25, 0.36, 0.60 }, green = { 0.38, 0.86, 0.55 }, live = { 0.20, 0.88, 0.48 }, greenhi = { 0.62, 1.00, 0.78 }, red = { 1.00, 0.48, 0.42 }, violet = { 0.60, 0.49, 0.96 },
    white = { 0.93, 0.93, 0.98 }, pure = { 1, 1, 1 }, soft = { 0.80, 0.85, 0.94 }, mute = { 0.62, 0.69, 0.80 }, grey = { 0.50, 0.55, 0.65 },
}
S.list = {
    ronin = { name = "Ronin", sub = "Night blue and gold", show = { "070b18", "17244a", "f0bb5c" } },
    classic = { name = "Classic", sub = "Like the windows of the game", show = { "1a130c", "8e1b12", "ffd100" }, game = true,
        fill = { bg = "15100b", bg2 = "15100b", pop = "1a130c", well = "0e0a07", row = "251b11", btn = "5e1510", btnhi = "84211a", badge = "2a1e10", gold = "9c1c12", goldhi = "bf2a1c", green = "1f7a30", live = "1f8a34", line = "3a2a18" },
        edge = { gold = "c79c4a", goldhi = "e0b860", blue = "ffd100", line = "7a5c32", edge = "5c452a", edge2 = "7a5c32", green = "57b84a", greenhi = "7fd86a" },
        text = { gold = "ffd100", goldhi = "ffd100", blue = "ffd98a", sky = "ffd98a", white = "ffffff", soft = "ecdfc6", mute = "bba98c", grey = "9c8a70", bg = "ffd100", green = "5fe05a", violet = "c9a6ff" },
        tint = { gold = "ffd100", sky = "ffd98a", blue = "c79c4a", line = "7a5c32", grey = "9c8a70" },
        bar = { gold = "c79c4a", blue = "c79c4a", edge = "5c452a", green = "4fb84a" } },
    light = { name = "Light", sub = "Bright, easy to read by day", show = { "f3f6fc", "dbe6f8", "e0a03a" }, bright = true,
        fill = { bg = "f3f6fc", bg2 = "f7f9fd", pop = "ffffff", well = "f3f7ff", row = "ffffff", btn = "e2eaf8", btnhi = "cfdef6", badge = "fff4dc", gold = "f2b850", goldhi = "f9cb77", green = "5fd694", live = "3fdc88", line = "dbe6f8" },
        edge = { gold = "c98f2c", goldhi = "b87a16", blue = "2f86e0", line = "a9c0e2", edge = "c3d0e6", edge2 = "aebfdd", green = "2e9e62", greenhi = "2e9e62" },
        text = { gold = "8f5a00", goldhi = "8f5a00", blue = "145fb0", sky = "145fb0", white = "14203c", pure = "14203c", soft = "2c3a58", mute = "53628a", grey = "6b789a", green = "13734a", greenhi = "13734a", red = "b0281d", violet = "5c37bd" },
        tint = { gold = "b87a16", sky = "145fb0", blue = "2f86e0", grey = "8a96b4", violet = "8a66e0" },
        bar = { gold = "c98f2c", blue = "2f86e0", edge = "c3d0e6", green = "2e9e62", pure = "14203c" } },
}
for _, k in ipairs(S.order) do local L = S.list[k]; for _, g in ipairs({ "fill", "edge", "text", "tint", "bar" }) do for n, h in pairs(L[g] or {}) do L[g][n] = X(h) end end end

local memo = {}
local function Map(kind, r, g, b)
    local L = S.list[S.now]; local T = L[kind]
    if not T or type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return r, g, b end
    local k = kind .. math.floor(r * 255 + 0.5) .. "," .. math.floor(g * 255 + 0.5) .. "," .. math.floor(b * 255 + 0.5); local m = memo[k]
    if not m then
        local best, name = 0.006, nil
        for n, c in pairs(BASE) do local d = (r - c[1]) ^ 2 + (g - c[2]) ^ 2 + (b - c[3]) ^ 2; if d < best then best, name = d, n end end
        m = name and T[name] or { r, g, b }
        -- a class colour on a bright window: the same colour, dark enough to read
        if L.bright and kind == "text" and not (name and T[name]) then local l = 0.3 * r + 0.59 * g + 0.11 * b; if l > 0.36 then local q = 0.36 / l; m = { r * q, g * q, b * q } end end
        memo[k] = m
    end
    return m[1], m[2], m[3]
end
local function Codes(t)
    if type(t) ~= "string" or not S.list[S.now].text or not t:find("|c", 1, true) then return t end
    return (t:gsub("|c(%x%x)(%x%x)(%x%x)(%x%x)", function(a, r, g, b)
        r, g, b = Map("text", tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255)
        return string.format("|c%s%02x%02x%02x", a, math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
    end))
end
local ROUND = "Interface\\AddOns\\Ronin\\Media\\Edge.tga"
local BORDER, TIP = "Interface\\DialogFrame\\UI-DialogBox-Border", "Interface\\Tooltips\\UI-Tooltip-Border"
local function Drop(b)
    if type(b) ~= "table" then return b end
    if not S.list[S.now].game then   -- round corners, our own drawing
        local big = (b.edgeSize or 1) >= 2
        return { bgFile = b.bgFile, edgeFile = ROUND, edgeSize = big and 14 or 9, insets = big and { left = 3, right = 3, top = 3, bottom = 3 } or { left = 2, right = 2, top = 2, bottom = 2 } }
    end
    if (b.edgeSize or 1) >= 2 then return { bgFile = b.bgFile, edgeFile = BORDER, edgeSize = 24, insets = { left = 6, right = 6, top = 6, bottom = 6 } } end
    return { bgFile = b.bgFile, edgeFile = TIP, edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } }
end

-- what every object was told, in the Ronin colours: a skin change says it again. SetBackdrop first, it clears the colours.
local said, objects, made = {}, {}, {}
local ORDER = { "SetFont", "SetBackdrop", "SetBackdropColor", "SetBackdropBorderColor", "SetColorTexture", "SetVertexColor", "SetTextColor", "SetText" }
local KIND = { SetBackdropColor = "fill", SetBackdropBorderColor = "edge", SetColorTexture = "bar", SetVertexColor = "tint", SetTextColor = "text" }
-- A new backdrop makes the game paint the frame white through the frame's own colour functions, and those are ours. Ron1n saw it in game (26 Dec
-- 2026): after a change of skin every box stayed white until the mouse came. So while SetBackdrop runs, nothing is remembered.
local busy
local function Say(o, m, f, a, b, c, d)
    if m == "SetText" then return f(o, Codes(a)) end
    if m == "SetBackdrop" then
        local was = busy; busy = o; local ok, err = pcall(f, o, Drop(a)); busy = was
        if not ok then error(err, 0) end
        return
    end
    if m == "SetFont" then if (S.list[S.now].game or S.list[S.now].font) and type(STANDARD_TEXT_FONT) == "string" and not (Ronin.Lang and Ronin.Lang.latin) then a = STANDARD_TEXT_FONT end return f(o, a, b, c or "") end
    local x, y, z = Map(KIND[m], a, b, c)
    if d == nil then return f(o, x, y, z) end
    return f(o, x, y, z, d)
end
local function Take(o, methods)
    if type(o) ~= "table" or said[o] then return o end
    said[o] = {}; objects[#objects + 1] = o
    for _, m in ipairs(methods) do
        local f = o[m]
        if type(f) == "function" then
            made[m] = made[m] or {}
            local w = made[m][f]
            if not w then w = function(self, a, b, c, d)
                if busy == self then return f(self, a, b, c, d) end   -- the game itself, from inside SetBackdrop: never remember that
                local s = said[self]; if s then s[m] = { f, a, b, c, d } end
                return Say(self, m, f, a, b, c, d)
            end; made[m][f] = w end
            o[m] = w
        end
    end
    return o
end
local TEX, STR, FRM = { "SetColorTexture", "SetVertexColor" }, { "SetTextColor", "SetText" }, { "SetBackdrop", "SetBackdropColor", "SetBackdropBorderColor", "SetTextColor" }
local subs = {}
local function Child(f, m, methods)
    local g = f[m]; if type(g) ~= "function" then return end
    subs[g] = subs[g] or function(self, ...) return Take(g(self, ...), methods) end
    f[m] = subs[g]
end
-- in place of CreateFrame for every Ronin window
function Ronin.CF(...)
    local f = Take(CreateFrame(...), FRM)
    if type(f) == "table" then Child(f, "CreateTexture", TEX); Child(f, "CreateFontString", STR) end
    return f
end
function Ronin.SkinFont(fo) return Take(fo, { "SetFont", "SetTextColor" }) end

function S.Apply(key)
    if not S.list[key] then key = "ronin" end
    if key == S.now then return end
    S.now = key; memo = {}
    for _, o in ipairs(objects) do local s = said[o]; for _, m in ipairs(ORDER) do local a = s[m]; if a then Say(o, m, a[1], a[2], a[3], a[4], a[5]) end end end
    for _, f in ipairs(S.hands()) do f(S.list[key].bright) end
end
function S.Count() return #objects end
-- a picture that needs its own hand in one skin: f(bright) runs now and after every change
local hand = {}
function S.hands() return hand end
function S.Hand(f) hand[#hand + 1] = f; f(S.list[S.now].bright) end
