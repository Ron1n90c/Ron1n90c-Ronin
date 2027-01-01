-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- The window in the language of the player (29 Dec 2026). The add-on speaks English inside; only at the last moment, when a text goes to the screen, it is looked up here.
-- So macros, saved data and the report stay the same in every language, and a text without a translation simply stays English.
local _, Ronin = ...
local L = { data = {}, on = nil, order = { "en", "de", "fr", "es", "it", "pt", "ro" },
    names = { en = "English", de = "Deutsch", fr = "Français", es = "Español", it = "Italiano", pt = "Português", ro = "Română", ru = "Русский", ko = "한국어", zh = "简体中文", ["zh-tw"] = "繁體中文" },
    short = { ru = "РУ", ko = "한", zh = "中", ["zh-tw"] = "中" },
    client = { deDE = "de", frFR = "fr", esES = "es", esMX = "es", itIT = "it", ptBR = "pt", ptPT = "pt", ruRU = "ru", koKR = "ko", zhCN = "zh", zhTW = "zh-tw" } }
L.own = type(GetLocale) == "function" and L.client[GetLocale()] or "en"
if L.short[L.own] then table.insert(L.order, 2, L.own) end      -- Russian, Korean and Chinese have letters only the game in that language knows: nobody else is offered them, nobody else loads them
Ronin.Lang = L
local D, forms, memo, held = nil, {}, {}, 0
local function Trim(t) local a, b, c = t:match("^(%s*)(.-)(%s*)$"); return a, b, c end
-- one piece: as it stands, then with its numbers taken out ("7 steps" is "# steps"), then as a form with open places ("then {1}")
local function Known(t)
    local x = D[t]; if x then return x end
    if t:find("%d") then
        local n = {}; local bare = t:gsub("%d+", function(q) n[#n + 1] = q; return "#" end); x = D[bare]
        if x then local i = 0; return (x:gsub("#(%d?)", function(at) i = i + 1; return n[tonumber(at) or i] or "" end)) end
    end
    for _, f in ipairs(forms) do
        local got = { t:match(f[1]) }
        if got[1] then for i, g in ipairs(got) do got[i] = L.Try(g) or g end; return (f[2]:gsub("{(%d)}", function(i) return got[tonumber(i)] or "" end)) end
    end
end
-- nil when there is nothing to say in this language
function L.Try(t)
    local a, b, c = Trim(t); if b == "" then return nil end; if not b:find("%a") then return t end
    local x = Known(b); if x then return a .. x .. c end
    if b:find("\n", 1, true) then local out, any = {}, false; for line in (b .. "\n"):gmatch("(.-)\n") do local y = L.Try(line); any = any or y ~= nil; out[#out + 1] = y or line end; return any and a .. table.concat(out, "\n") .. c or nil end
    if b:find("|c%x%x%x%x%x%x%x%x") then     -- coloured pieces, each one for itself
        local any = false; local out = ("|r" .. b .. "|c00000000"):gsub("(|r)([^|]*)", function(m, p) local y = L.Try(p); any = any or y ~= nil; return m .. (y or p) end):gsub("(|c%x%x%x%x%x%x%x%x)([^|]+)", function(m, p) local y = L.Try(p); any = any or y ~= nil; return m .. (y or p) end)
        return any and a .. out:sub(3, -11) .. c or nil
    end
    local one, rest = b:match("^(.-[%.%?!]) (.+)$")      -- sentence after sentence, all or nothing
    while one do local x1, x2 = Known(one), L.Try(rest); if x1 and x2 then return a .. x1 .. (x1:byte(-1) < 128 and " " or "") .. x2 .. c end; local more, r2 = rest:match("^(.-[%.%?!]) (.+)$"); if not more then break end; one, rest = one .. " " .. more, r2 end
end
function L.T(t)
    if not D or type(t) ~= "string" then return t end; local x = memo[t]; if x then return x end
    if held > 1500 then memo, held = {}, 0 end; x = L.Try(t) or t; memo[t] = x; held = held + 1; return x
end
-- a longer word in the same button: the letters get a little smaller, never cut
local boxes = setmetatable({}, { __mode = "k" })
local function Size(o)
    if not o.SetTextScale or not o.GetStringWidth then return end; local b = boxes[o]; local room = b and b:GetWidth() - 8 or o.oneLine and o.wide; if not room or room < 10 then return end
    o:SetTextScale(1); local w = o:GetStringWidth() or 0; if type(w) == "number" and w > room then o:SetTextScale(math.max(0.68, room / w)) end
end
function L.Fit(o, b) boxes[o] = b; if D then Size(o) end end
-- every Ronin window is made with Ronin.CF: here its texts learn the language
local real, mine = {}, {}
local function Write(self, t, ...) local f = real[self]; if not D then return f(self, t, ...) end; f(self, L.T(t), ...); Size(self) end
local function OneLine(self, v) self.oneLine = v == false or nil; mine[self].wrap(self, v); if D then if v and self.SetTextScale then self:SetTextScale(1) end; Size(self) end end
local function Wide(self, w) self.wide = w; mine[self].wide(self, w); if D then Size(self) end end
local CF, makers = Ronin.CF, {}
function Ronin.CF(...)
    local f = CF(...); if type(f) ~= "table" or type(f.CreateFontString) ~= "function" then return f end; local g = f.CreateFontString
    makers[g] = makers[g] or function(self, ...) local s = g(self, ...); if type(s) == "table" and s.SetText and not real[s] then real[s] = s.SetText; mine[s] = { wrap = s.SetWordWrap, wide = s.SetWidth }; s.SetText = Write; s.SetWordWrap = OneLine; s.SetWidth = Wide end; return s end
    f.CreateFontString = makers[g]; return f
end
-- when the saved settings are there: the language of the player, or of his game. The others leave the memory
function L.Start(want)
    local own = L.own; L.auto = own; L.now = (want == "en" or L.data[want or ""]) and want or own; D = L.data[L.now] and L.data[L.now](); L.data = {}; L.on = D and true or false; L.latin = L.now == "ro"
    forms, memo, held = {}, {}, 0; if not D then return end; local gone = {}
    for k, v in pairs(D) do if k:find("{%d}") then gone[#gone + 1] = k; local n = 0; forms[#forms + 1] = { "^" .. k:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"):gsub("{%d}", function() n = n + 1; return "(.+)" end) .. "$", v, #k } end end
    for _, k in ipairs(gone) do D[k] = nil end; table.sort(forms, function(a, b) if a[3] ~= b[3] then return a[3] > b[3] end; return a[1] < b[1] end)
end
function L.Choose(k) if k == L.now then return end; Ronin.Kit.DB().lang = k; Ronin.Kit.DB().langBack = true; if type(ReloadUI) == "function" then ReloadUI() elseif C_UI and C_UI.Reload then C_UI.Reload() end end
