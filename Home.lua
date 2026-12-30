-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
--[[
    Ronin Home (prototype, 25 Dec 2026): one window, one button. The add-on finds your spec by itself, installs or updates your macros,
    shows how to put them on your bar, and measures your press rhythm. Everything the old window had stays under "More".
]]
local addonName, Ronin = ...
Ronin.SIDE = 184   -- the left side of the window
local K, H = Ronin.Kit   -- K = helpers of Ronin.lua (Ronin.Kit, there before this file loads: the report needs it before the window opens), H = this page

local TITLE, BIG, MID, TXT, SMALL
local CLASS_WORD = { DEATHKNIGHT = "Death Knight", DEMONHUNTER = "Demon Hunter", DRUID = "Druid", HUNTER = "Hunter", MAGE = "Mage", MONK = "Monk",
    PALADIN = "Paladin", PRIEST = "Priest", ROGUE = "Rogue", SHAMAN = "Shaman", WARLOCK = "Warlock", WARRIOR = "Warrior" }
-- macros whose hero tree is not in Data_Meta
local HERO_OF = { RoninDPS_DH_Devourer_Annih = "Annihilator", RoninDPS_DH_Dev_Annih_AoE = "Annihilator", RoninDPS_Rogue_Sub_Trickst = "Trickster",
    RoninDPS_Rogue_Sub_Trick_AoE = "Trickster", RoninDPS_Rogue_Sub_Deathst = "Deathstalker", RoninDPS_Rogue_Sub_DS_AoE = "Deathstalker" }
local ROLE = { retail = "Tank", retail_dps = "DPS", retail_heal = "Heal", forever = "Tank", forever_dps = "DPS", forever_heal = "Heal", forever_pvp = "PvP" }

local function ClassTag() return type(UnitClass) == "function" and select(2, UnitClass("player")) or nil end
local function HeroOf(key) local m = Ronin.Meta and Ronin.Meta[key]; return HERO_OF[key] or (m and m.hero) or nil end
local function CharKey()
    local n = type(UnitName) == "function" and UnitName("player") or "?"
    local r = type(GetRealmName) == "function" and GetRealmName() or "?"
    return tostring(n) .. "-" .. tostring(r)
end
-- what you picked yourself is remembered for this character (and spec)
local function Pick(id, value)
    local DB = K.DB(); DB.homePick = DB.homePick or {}
    local k = CharKey() .. "|" .. tostring(id)
    if value ~= nil then DB.homePick[k] = value or nil end
    return DB.homePick[k]
end

local function KindOf(key, role, n)
    if key:find("^RoninFPVP") then return "pvp", "PvP", "For duels and battlegrounds" end
    if key:find("_Wand") then return "wand", "Wand", "For leveling, saves mana" end
    if key:find("_Damage$") then return "st", "Damage", "When nobody needs a heal" end
    if key:find("_AoE$") then
        return "aoe", "AoE", "Three or more enemies"
    end
    if role == "Heal" then return "heal", "Heal", "One friend or the whole group: point at who needs it" end
    if role == "Tank" and n == 1 then return "st", "Rotation", "One button for one target and packs" end
    return "st", "Single target", "Bosses and one enemy"
end

-- Which macros are yours. Returns { state = "ok" | "choose" | "none", title, class, choices = {{label, id}}, rows = {{key, kind, label, sub}} }
function Ronin.HomePlan()
    local retail, tag = K.IsRetail(), ClassTag()
    local word = CLASS_WORD[tag or ""] or "?"
    local plan = { state = "none", class = word, tag = tag, rows = {}, retail = retail }
    local function add(g, role, keys)
        local n = #keys
        for _, key in ipairs(keys) do
            local kind, label, sub = KindOf(key, role, n)
            plan.rows[#plan.rows + 1] = { key = key, kind = kind, label = label, sub = sub }
        end
        plan.title = plan.title or g.name
    end
    if retail then
        local spec, specName = K.PlayerSpec()
        plan.title = specName and (specName .. " " .. word) or word
        if not spec then return plan end
        for _, pk in ipairs({ "retail", "retail_dps", "retail_heal" }) do
            for _, g in ipairs((K.PACKS[pk] or {}).groups or {}) do
                if g.specID == spec then
                    plan.title = g.name
                    local heroes, seen, common = {}, {}, {}
                    for _, key in ipairs(g.seqs) do
                        local h = HeroOf(key)
                        if h then if not seen[h] then seen[h] = {}; heroes[#heroes + 1] = h end; table.insert(seen[h], key) else common[#common + 1] = key end
                    end
                    if #heroes == 0 then add(g, ROLE[pk], common); plan.state = "ok"; return plan end
                    local mine = K.PlayerHero()
                    if mine and seen[mine] then plan.auto = true else mine = Pick(spec) end
                    plan.ask, plan.pickId = "Which hero tree do you play?", spec
                    if not plan.auto and #heroes > 1 then
                        plan.canChange, plan.choices = true, {}
                        for _, h in ipairs(heroes) do plan.choices[#plan.choices + 1] = { label = h, id = h } end
                    end
                    if not (mine and seen[mine]) then
                        if #heroes == 1 then mine = heroes[1] else
                            plan.state = "choose"
                            return plan
                        end
                    end
                    plan.hero = mine
                    local keys = {}
                    for _, k in ipairs(seen[mine]) do keys[#keys + 1] = k end
                    add(g, ROLE[pk], keys); if #common > 0 then add(g, ROLE[pk], common) end
                    plan.state = "ok"
                    return plan
                end
            end
        end
        return plan
    end
    -- WoW: Forever: the talent tree points to the macro; without talents (or with two answers) you choose once
    plan.title = word
    local all, cand = {}, {}
    local _, _, _, tree = K.ForeverTree()
    for _, pk in ipairs({ "forever", "forever_dps", "forever_heal" }) do
        for _, g in ipairs((K.PACKS[pk] or {}).groups or {}) do
            if g.seqs[1] and g.seqs[1]:find(K.ForeverClass(tag) or "?", 1, true) then
                local e = { g = g, role = ROLE[pk], id = g.seqs[1] }
                all[#all + 1] = e
                for k = 2, tree and #tree or 0 do if tree[k] == e.id then cand[#cand + 1] = e end end
            end
        end
    end
    if #all == 0 then return plan end
    local sig = tree and tree[1] or "none"
    local want, use = Pick("forever-" .. sig), nil
    for _, e in ipairs(all) do if e.id == want then use = e end end
    if not use and #cand == 1 then use = cand[1]; plan.auto = true end
    plan.canChange = true
    plan.pickId = "forever-" .. sig
    plan.choices = {}
    for _, e in ipairs(all) do plan.choices[#plan.choices + 1] = { label = e.g.name, id = e.id } end
    plan.ask = "Which one do you play?"
    if not use then plan.state = "choose"; return plan end
    local keys = {}
    for _, k in ipairs(use.g.seqs) do keys[#keys + 1] = k end
    plan.title = nil
    add(use.g, use.role, keys)
    local pvp = Ronin.PVP_OF and Ronin.PVP_OF[use.id] and ("RoninFPVP_" .. Ronin.PVP_OF[use.id])
    if use.id == "RoninFDPS_Paladin_Shock" then pvp = "RoninFPVP_Paladin_Shock" end
    if pvp and Ronin.Sequences[pvp] then
        plan.rows[#plan.rows + 1] = { key = pvp, kind = "pvp", label = "PvP", sub = "For duels and battlegrounds", extra = true }
    end
    plan.state = "ok"
    return plan
end

-- the spell behind Shift, Ctrl and Alt, read from the macro itself (version of your level), in your language
function Ronin.HomeKeys(key)
    local seq = Ronin.Sequences[key]; if not seq then return {} end
    local lvl, v, lo = type(UnitLevel) == "function" and UnitLevel("player") or 60, nil, -1
    for i, x in pairs(Ronin.AllVersions(key)) do
        if type(i) == "number" and type(x) == "table" and not x.Auto then
            local a = tonumber(tostring(x.Label or ""):match("(%d+)%s*%-%s*%d+")) or 0
            if lvl >= a and (a > lo or (a == lo and i < v.i)) then lo = a; v = { i = i, x = x } end
        end
    end
    local n = { shift = {}, ctrl = {}, alt = {} }
    local function walk(t)
        if type(t.macro) == "string" then
            for line in (t.macro .. "\n"):gmatch("(.-)\n") do
                local body = line:match("^%s*/cast%s+(.*)$")
                if body then
                    for part in (body .. ";"):gmatch("(.-);") do
                        local sp = part:gsub("%b[]", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("^!", "")
                        if sp ~= "" then for m, c in pairs(n) do if part:find("[%[,]mod:" .. m) then c[sp] = (c[sp] or 0) + 1 end end end
                    end
                end
            end
        end
        for _, y in pairs(t) do if type(y) == "table" then walk(y) end end
    end
    if v then walk(v.x) end
    local out = {}
    for m, c in pairs(n) do
        local best, cnt = nil, 0
        for sp, k in pairs(c) do if k > cnt or (k == cnt and tostring(sp) < tostring(best)) then best, cnt = sp, k end end
        if best then out[m] = Ronin.LocalText("/cast " .. best):gsub("^/cast ", "") end
        if out[m] and out[m]:match("^%d+$") then out[m] = nil end   -- a spell this client does not know
    end
    return out
end

-- install / update exactly like the old window (in place first, then the import)
function Ronin.HomeInstall(keys)
    if not K.EnsureGSE() then return false, "GSE is not loaded or too old. Install and enable GSE first." end
    if InCombatLockdown() then return false, "Leave combat first, then press it again." end
    local before = K.Snapshot(keys)
    local n, rest = Ronin.ReplaceStored(keys)
    if n > 0 then
        local isRest, done = {}, {}
        for _, k in ipairs(rest) do isRest[k] = true end
        for _, k in ipairs(keys) do if not isRest[k] then done[#done + 1] = k end end
        K.RecordImport(done, before)
        Ronin.needReload = true
    end
    local byReg = {}
    for _, k in ipairs(rest) do local p = K.PACK_OF[k]; local r = p and p.regkey or "Ronin"; byReg[r] = byReg[r] or {}; table.insert(byReg[r], k) end
    for reg, list in pairs(byReg) do
        local ok, err = Ronin.InstallBatch(list, true, reg)
        if not ok then return false, "The import did not work: " .. tostring(err) end
        K.RecordImport(list, before); K.AfterImportCheck(list)
    end
    return true
end

local function StateOf(rows)
    local none, upd = {}, {}
    for _, r in ipairs(rows) do
        local st = Ronin.StatusOf(r.key); r.st = st
        if st == "none" then if not r.extra then none[#none + 1] = r.key end
        elseif st == "old" or st == "level" or st == "present" then upd[#upd + 1] = r.key end
        -- 5.7.2: healers have one Heal macro. Who still has the old AoE one on the bar gets the same macro under that name with Update.
        for old, one in pairs(Ronin.HEAL_ONE or {}) do
            local s = one == r.key and Ronin.StatusOf(old) or "none"
            if s == "old" or s == "level" or s == "present" then upd[#upd + 1] = old end
        end
    end
    return none, upd
end

---------------------------------------------------------------- the small box next to GSE: which macro, how to drag it
function Ronin.ShowBarHelp(key)
    local C = K.C
    local f = H.bar
    if not f then
        f = Ronin.CF("Frame", "RoninBarHelp", UIParent, "BackdropTemplate")
        f:SetSize(330, 236); f:SetPoint("LEFT", UIParent, "LEFT", 24, 60); f:SetFrameStrata("FULLSCREEN_DIALOG")
        f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing)
        f:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 2 })
        f:SetBackdropColor(unpack(C.bg)); f:SetBackdropBorderColor(unpack(C.gold))
        Ronin.Fights(f, 0.16)
        tinsert(UISpecialFrames, "RoninBarHelp")
        local t = f:CreateFontString(nil, "OVERLAY", MID); t:SetPoint("TOPLEFT", 16, -14); t:SetText("Put it on your bar")
        f.name = f:CreateFontString(nil, "OVERLAY", TXT); f.name:SetPoint("TOPLEFT", 16, -42); f.name:SetTextColor(0.27, 0.69, 1)
        f.text = f:CreateFontString(nil, "OVERLAY", TXT); f.text:SetPoint("TOPLEFT", 16, -68); f.text:SetWidth(298); f.text:SetJustifyH("LEFT"); f.text:SetSpacing(4)
        f.text:SetText("|cfff0bb5c1|r  In GSE, on the left: open Sequences, then your class.\n|cfff0bb5c2|r  Drag this macro onto an empty slot of your bar.\n|cfff0bb5c3|r  Press that key again and again in a fight.")
        local x = K.MakeButton(f, "X", 24, 24, false); x:SetPoint("TOPRIGHT", -10, -10); x:SetScript("OnClick", function() f:Hide() end)
        local ok = K.MakeButton(f, "Got it", 130, 30, true); ok:SetPoint("BOTTOMLEFT", 16, 14); ok:SetScript("OnClick", function() f:Hide() end)
        local no = K.MakeButton(f, "Don't show again", 156, 30, false); no:SetPoint("LEFT", ok, "RIGHT", 12, 0)
        no:SetScript("OnClick", function() K.DB().barHelpOff = true; f:Hide() end)
        H.bar = f
    end
    f.key = key
    f.name:SetText(key)
    f:Show()
end
function Ronin.PutOnBar(key)
    if InCombatLockdown() then H.Say("|cffff7a6bNot in combat.|r Try again after the fight."); return "combat" end
    if Ronin.needReload then H.Say("|cfff0bb5cPress the gold button first|r, so GSE reads the new version."); return "reload" end
    if type(SlashCmdList) ~= "table" or type(SlashCmdList.GSE) ~= "function" then H.Say("Type /gse to open GSE, then drag " .. key .. " onto your bar."); return "nogse" end
    local ok = pcall(SlashCmdList.GSE, "")
    if not ok then H.Say("Type /gse to open GSE, then drag " .. key .. " onto your bar."); return "nogse" end
    K.frame():Hide()
    if not K.DB().barHelpOff then Ronin.ShowBarHelp(key) end
    return "ok"
end

---------------------------------------------------------------- RHYTHM: 30 seconds at a dummy
local R = { on = false }
Ronin.Rhythm = R
R.SECONDS = 30
-- presses per second from time stamps: pauses of a second and more are left out, the 10 % shortest and longest gaps too
function R.Rate(ts)
    local g = {}
    for i = 2, #ts do local d = ts[i] - ts[i - 1]; if d < 1.0 then g[#g + 1] = d end end
    if #g < 8 then return nil end
    table.sort(g)
    local a, s, n = math.floor(#g * 0.1) + 1, 0, 0
    for i = a, #g - a + 1 do s = s + g[i]; n = n + 1 end
    return s > 0 and n / s or nil
end
-- zones: { fine from, best from } presses per second, measured with our simulators (Data_Rhythm.lua)
function R.Zone(key) local z = Ronin.RHYTHM and Ronin.RHYTHM[key]; if z then return z[1], z[2], z[3] end return 1.5, 2.5, nil end
function R.Verdict(key, r)
    local ok, best, hi = R.Zone(key)
    if hi and r > hi + 0.2 then return "fast", string.format("A little slower. This macro is best between %.1f and %.1f presses per second.", best, hi) end
    if r >= best then
        if r >= best + 2.5 and not hi then return "good", string.format("Great rhythm. You can relax a little: about %.1f presses per second are enough here.", best) end
        return "good", "Great rhythm. Keep it like this."
    end
    if r >= ok then return "ok", string.format("Good. A little faster is even better: this macro plays at its best from about %.1f presses per second.", best) end
    return "slow", string.format("Press faster. This macro plays at its best from about %.1f presses per second.", best)
end
local SCALE = 8
local function Marker(r) local w = R.f.zone:GetWidth(); R.f.mark:ClearAllPoints(); R.f.mark:SetPoint("CENTER", R.f.zone, "LEFT", math.max(3, math.min(w - 3, w * r / SCALE)), 0); R.f.mark:Show() end
local function Zones(key)
    local f = R.f; local ok, best, hi = R.Zone(key); local w = f.zone:GetWidth()
    f.note:SetText(Ronin.RHYTHM and Ronin.RHYTHM[key] and "Green = the best speed for your macro" or "Green = a good speed for every macro")
    local x1, x2 = w * ok / SCALE, w * best / SCALE
    f.zr:ClearAllPoints(); f.zr:SetPoint("LEFT", f.zone, "LEFT", 0, 0); f.zr:SetSize(math.max(1, x1), 16)
    f.zy:ClearAllPoints(); f.zy:SetPoint("LEFT", f.zone, "LEFT", x1, 0); f.zy:SetSize(math.max(1, x2 - x1), 16)
    f.zg:ClearAllPoints(); f.zg:SetPoint("LEFT", f.zone, "LEFT", x2, 0); f.zg:SetSize(math.max(1, w * (hi or SCALE) / SCALE - x2), 16)
    f.zf:ClearAllPoints(); f.zf:SetPoint("RIGHT", f.zone, "RIGHT", 0, 0); f.zf:SetSize(math.max(1, w * (SCALE - (hi or SCALE)) / SCALE), 16); f.zf:SetShown(hi ~= nil)
end
function R.Press(key)
    if not R.on then return end
    local t = GetTime()
    if not R.key then R.key = key; R.start = t; Zones(key); R.f.name:SetText(key); R.f.say:SetText("Go on, like in a real fight.") end
    if key ~= R.key then return end      -- one macro at a time
    R.ts[#R.ts + 1] = t
end
function R.Stop(done)
    R.on = false
    local f = R.f; f.go.label:SetText("Test again")
    if not done then f.say:SetText("Stopped."); return end
    local r = R.Rate(R.ts)
    if not r then f.num:SetText("-"); f.say:SetText("Too few presses. Press your macro without a break for 30 seconds."); return end
    local v, text = R.Verdict(R.key, r)
    f.num:SetText(string.format("%.1f", r)); Marker(r)
    f.num:SetTextColor(unpack(v == "good" and { 0.38, 0.86, 0.55 } or (v == "ok" or v == "fast") and { 0.94, 0.73, 0.36 } or { 1, 0.48, 0.42 }))
    f.left:SetText("Done"); f.say:SetText(text)
    K.DB().rhythm = { key = R.key, rate = math.floor(r * 10 + 0.5) / 10, presses = #R.ts, when = type(time) == "function" and time() or 0 }
end
function R.Tick()
    if not R.on then return end
    local f, now = R.f, GetTime()
    if not R.start then
        if now - R.armed > 12 then f.say:SetText("No press yet. Use the key where your Ronin macro is on your bar.") end
        return
    end
    local left = R.SECONDS - (now - R.start)
    if left <= 0 then R.Stop(true); return end
    f.left:SetText(string.format("%d s", math.ceil(left)))
    local r = R.Rate(R.ts)
    if r then f.num:SetTextColor(0.93, 0.91, 0.96); f.num:SetText(string.format("%.1f", r)); Marker(r) end
end
function R.Start()
    if Ronin.LogHookButtons then pcall(Ronin.LogHookButtons, true) end
    R.on, R.key, R.start, R.ts, R.armed = true, nil, nil, {}, GetTime()
    local f = R.f
    f.num:SetTextColor(0.93, 0.91, 0.96); f.num:SetText("0.0"); f.mark:Hide(); f.left:SetText("30 s"); f.name:SetText("")
    f.go.label:SetText("Stop"); f.say:SetText("Attack a training dummy and press your macro. The test starts with your first press.")
end
function R.Show()
    local C = K.C
    local f = R.f
    if not f then
        f = Ronin.CF("Frame", "RoninRhythm", UIParent, "BackdropTemplate")
        f:SetSize(460, 268); f:SetPoint("TOP", UIParent, "TOP", 0, -90); f:SetFrameStrata("DIALOG")
        f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing)
        f:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 2 })
        f:SetBackdropColor(unpack(C.bg)); f:SetBackdropBorderColor(unpack(C.gold))
        Ronin.Fights(f, 0.16)
        local t = f:CreateFontString(nil, "OVERLAY", MID); t:SetPoint("TOPLEFT", 18, -14); t:SetText("Rhythm")
        f.name = f:CreateFontString(nil, "OVERLAY", SMALL); f.name:SetPoint("LEFT", t, "RIGHT", 12, 0); f.name:SetTextColor(0.27, 0.69, 1)
        local x = K.MakeButton(f, "X", 24, 24, false); x:SetPoint("TOPRIGHT", -10, -10); x:SetScript("OnClick", function() R.on = false; f:Hide() end)
        f.num = f:CreateFontString(nil, "OVERLAY", TITLE); f.num:SetPoint("TOPLEFT", 18, -46); f.num:SetText("0.0")
        local u = f:CreateFontString(nil, "OVERLAY", TXT); u:SetPoint("TOPLEFT", 78, -60); u:SetText("presses per second"); u:SetTextColor(0.62, 0.69, 0.80)
        f.left = f:CreateFontString(nil, "OVERLAY", MID); f.left:SetPoint("TOPRIGHT", -18, -56); f.left:SetText("30 s")
        local z = Ronin.CF("Frame", nil, f); z:SetSize(424, 16); z:SetPoint("TOPLEFT", 18, -96); f.zone = z
        local function bar(r, g, b) local a = z:CreateTexture(nil, "ARTWORK"); a:SetColorTexture(r, g, b, 0.75); return a end
        f.zr, f.zy, f.zg, f.zf = bar(0.62, 0.22, 0.20), bar(0.72, 0.53, 0.20), bar(0.20, 0.52, 0.32), bar(0.72, 0.53, 0.20)
        f.mark = z:CreateTexture(nil, "OVERLAY"); f.mark:SetColorTexture(1, 1, 1, 1); f.mark:SetSize(4, 26); f.mark:Hide()
        for i, lab in ipairs({ "0", "2", "4", "6", "8" }) do
            local n = f:CreateFontString(nil, "OVERLAY", SMALL); n:SetTextColor(0.62, 0.69, 0.80); n:SetText(lab)
            n:SetPoint("TOP", z, "BOTTOMLEFT", 424 * (i - 1) / 4 + (i == 1 and 4 or i == 5 and -4 or 0), -6)
        end
        f.say = f:CreateFontString(nil, "OVERLAY", TXT); f.say:SetPoint("TOPLEFT", 18, -146); f.say:SetWidth(424); f.say:SetJustifyH("LEFT"); f.say:SetSpacing(3)
        f.go = K.MakeButton(f, "Start", 150, 34, true); f.go:SetPoint("BOTTOMLEFT", 18, 16)
        f.go:SetScript("OnClick", function() if R.on then R.Stop(false) else R.Start() end end)
        local note = f:CreateFontString(nil, "OVERLAY", SMALL); note:SetPoint("LEFT", f.go, "RIGHT", 14, 0); note:SetTextColor(0.62, 0.69, 0.80)
        f.note = note
        f:SetScript("OnUpdate", function(_, dt) R.acc = (R.acc or 0) + (dt or 0); if R.acc >= 0.1 then R.acc = 0; R.Tick() end end)
        R.f = f
    end
    local plan = Ronin.HomePlan()
    Zones(plan.rows[1] and plan.rows[1].key or "")
    if not R.on then f.say:SetText("Go to a training dummy and press Start. Then press your macro for 30 seconds, like in a real fight.") end
    f:Show()
end
function R.ReportLine()
    local DB = K.DB(); local d = type(DB) == "table" and DB.rhythm
    if type(d) ~= "table" or not d.rate then return "Rhythm: not tested" end
    return "Rhythm: " .. tostring(d.rate) .. " presses per second (" .. tostring(d.key) .. ", " .. tostring(d.presses) .. " presses in 30 s)"
end

---------------------------------------------------------------- COMBAT LOG: on by itself after every login (Ron1n, 25 Dec 2026)
-- LoggingCombat(new) turns the log file of the game on or off, LoggingCombat() asks. The game answers nil when it was asked too often
-- (5 times in 10 seconds, all add-ons together): then we wait and ask again.
local L = { said = false, run = 0 }
Ronin.CombatLog = L
function L.Wanted() local DB = Ronin.Kit.DB(); return not (type(DB) == "table" and DB.autoCombatLog == false) end
local function Tell(t) Ronin.Kit.Print(t) end
local function Label()
    local b = Ronin.SideLog; if not b then return end
    local on = L.Wanted(); b.label:SetText(on and "Combat log: On" or "Combat log: Off"); if on then b.dot:SetVertexColor(0.38, 0.86, 0.55, 1) else b.dot:SetVertexColor(0.50, 0.55, 0.65, 1) end
end
function L.Set(want, tries, run)
    if type(LoggingCombat) ~= "function" then return end
    if run ~= L.run then return end                       -- a newer wish came in between
    local now = LoggingCombat()
    if now ~= nil and now ~= want then now = LoggingCombat(want) end
    if now == want then
        L.state = want
        if want and not L.said then L.said = true; Tell("Combat log is on. You do not need to type /combatlog.") end
        if not want then Tell("Combat log is off.") end
        return
    end
    if tries > 0 and type(C_Timer) == "table" and C_Timer.After then
        C_Timer.After(12, function() L.Set(want, tries - 1, run) end)
    elseif want then Tell("The game did not turn the combat log on. Type /combatlog once.") end
end
function L.Start(want) L.run = L.run + 1; L.Set(want, 5, L.run) end
function L.Toggle()
    local DB, on = Ronin.Kit.DB(), not L.Wanted()
    DB.autoCombatLog = on; L.said = false; L.Start(on); Label()
end
function L.ReportLine() return "Combat log: " .. (L.Wanted() and "starts by itself" or "off in Ronin") .. (L.state and ", running" or "") end
local lf = Ronin.CF("Frame")
lf:RegisterEvent("PLAYER_ENTERING_WORLD")
lf:SetScript("OnEvent", function()                         -- also after a loading screen: something else may have turned it off
    if type(C_Timer) ~= "table" or not C_Timer.After then return end
    C_Timer.After(5, function()
        if L.Wanted() then L.Start(true) return end
        -- 5.7.2 (Ron1n, 28 Dec 2026): who turned it off reads it once a day, so nobody believes the fights are sent
        local DB, day = Ronin.Kit.DB(), type(date) == "function" and date("%Y-%m-%d") or nil
        if type(DB) == "table" and day and DB.logOffDay ~= day then DB.logOffDay = day; Tell("Combat log is off, so your fights are not saved. Turn it on: /ronin combatlog") end
    end)
end)

---------------------------------------------------------------- REPORT FOR THE RONIN CLIENT (Ron1n, 25 Dec 2026)
-- An add-on cannot send anything. It only leaves the /ronin report in its own saved file when you log out, and only when you
-- pressed a Ronin macro. The Ronin Client on your computer sends it after WoW is closed, if you said yes there.
local O = { at = 0 }
Ronin.Outbox = O
local function Presses()
    local n, DB = 0, Ronin.Kit.DB()
    for _, b in pairs(type(DB) == "table" and type(DB.log) == "table" and DB.log or {}) do n = n + (type(b) == "table" and tonumber(b.presses) or 0) end
    return n
end
local function Text()
    local ok, t = pcall(Ronin.ReportText)
    if not ok or type(t) ~= "string" or t:find("Character: ?", 1, true) or t:find("Character: nil", 1, true) then return nil end
    return (t:gsub("\nWhich version %b(): *\nWhat happens: *$", "")) .. "\nSent by: Ronin Client, automatic"
end
local function Spec() local f = K and K.PlayerSpec or Ronin.Kit.PlayerSpec; return f and select(1, f()) or 0 end
-- While logging out the game no longer knows the spec, talents and macros (first real report, 25 Dec 2026: "Death Knight  (0)").
-- So who you are comes from the copy made while you play; the counters come fresh.
local WHO = { "Character: ", "Talents: ", "Forever talents: ", "Ronin sequences: ", "Check: ", "Length (" }
local function Who(line) for _, w in ipairs(WHO) do if line:sub(1, #w) == w then return w end end end
function O.Copy() local t = Text(); if t then O.text, O.spec = t, Spec() end end
function O.Merge(new, old)
    if not new or not old then return new or old end
    local keep, out = {}, {}
    for l in old:gmatch("[^\n]+") do local w = Who(l); if w then keep[w] = l end end
    for l in new:gmatch("[^\n]+") do local w = Who(l); out[#out + 1] = w and keep[w] or l end
    return table.concat(out, "\n")
end
function O.Save()
    local DB = Ronin.Kit.DB()
    if type(DB) ~= "table" or not O.base then return end
    local n = Presses() - O.base
    if n <= 0 then return end
    local text = O.Merge(Text(), O.text)
    if not text then return end
    if type(DB.outbox) ~= "table" then DB.outbox = {} end
    local spec = O.spec or Spec()
    DB.outbox[tostring(ClassTag()) .. "|" .. tostring(spec or 0)] = { text = text, when = type(time) == "function" and time() or 0, presses = n }
    local old, c = nil, 0                                    -- ten characters are enough, the oldest goes
    for k, v in pairs(DB.outbox) do c = c + 1; if not old or (v.when or 0) < (DB.outbox[old].when or 0) then old = k end end
    if c > 10 then DB.outbox[old] = nil end
end
local of = Ronin.CF("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_REGEN_ENABLED", "PLAYER_LOGOUT", "PLAYER_SPECIALIZATION_CHANGED" }) do pcall(of.RegisterEvent, of, e) end
local function Later(s) if type(C_Timer) == "table" and C_Timer.After then C_Timer.After(s, function() if not InCombatLockdown() then O.Copy() end end) end end
of:SetScript("OnEvent", function(_, e, unit)
    if e == "PLAYER_LOGIN" then O.base = Presses(); Later(12)
    elseif e == "PLAYER_LOGOUT" then pcall(O.Save)
    elseif e == "PLAYER_SPECIALIZATION_CHANGED" then if unit == nil or unit == "player" then Later(3) end
    elseif not O.spec or GetTime() - O.at > 300 then O.at = GetTime(); Later(2) end
end)

---------------------------------------------------------------- the page
local function Icon(parent, name, size, r, g, b)
    local t = parent:CreateTexture(nil, "ARTWORK"); t:SetTexture(K.MEDIA .. "H_" .. name .. ".tga"); t:SetSize(size, size)
    t:SetVertexColor(r or 0.94, g or 0.73, b or 0.36, 1); return t
end
local function BigStyle(b, mode)
    b.mode = mode
    local gold = mode ~= "done"
    b:SetBackdropColor(unpack(gold and { 0.94, 0.73, 0.36, 1 } or { 0.20, 0.88, 0.48, 1 }))
    b:SetBackdropBorderColor(unpack(gold and { 1.00, 0.85, 0.54, 1 } or { 0.62, 1.00, 0.78, 1 }))
    b.label:SetTextColor(0.027, 0.043, 0.094)   -- 26 Dec 2026 (Ron1n): the old green was too dark, now it shines like the gold
end

---------------------------------------------------------------- the left side and the sky (26 Dec 2026, the same as in the Ronin Client)
-- The sky is one picture that the game itself turns: no script runs for it. It stands still while the window is closed.
local skies = {}
function Ronin.SkyRun()
    local off = K.DB().skyOff
    for _, a in ipairs(skies) do if off then a:Stop() elseif type(a.IsPlaying) ~= "function" or not a:IsPlaying() then a:Play() end end
end
function Ronin.Sky(f)
    K = Ronin.Kit
    local clip = Ronin.CF("Frame", nil, f); clip:SetPoint("TOPLEFT", 1, -1); clip:SetPoint("BOTTOMRIGHT", -1, 1); clip:SetFrameLevel(f:GetFrameLevel()); if clip.SetClipsChildren then clip:SetClipsChildren(true) end
    for i, e in ipairs({ { 1180, 480, 0.55 }, { 860, -760, 0.22 } }) do   -- Ron1n chose this one, 26 Dec 2026
        local t = clip:CreateTexture(nil, "BACKGROUND", nil, i); t:SetTexture(K.MEDIA .. "Sky.tga"); t:SetSize(e[1], e[1]); t:SetPoint("CENTER", clip, "CENTER", 90, -20)
        Ronin.Skins.Hand(function(bright)
            t:SetBlendMode(bright and "BLEND" or "ADD"); t:SetAlpha(bright and e[3] * 0.55 or e[3])
            if t.SetDesaturated then t:SetDesaturated(Ronin.Skins.now == "classic") end
            if Ronin.Skins.now == "classic" then t:SetVertexColor(1, 0.72, 0.30, 1) elseif bright then t:SetVertexColor(0.55, 0.70, 0.95, 1) else t:SetVertexColor(1, 1, 1, 1) end
        end)
        local ag = t:CreateAnimationGroup()
        if type(ag) == "table" then
            ag:SetLooping("REPEAT"); local r = ag:CreateAnimation("Rotation")
            if type(r) == "table" and r.SetDegrees then r:SetDegrees(e[2] > 0 and -360 or 360); r:SetDuration(math.abs(e[2])); skies[#skies + 1] = ag end
        end
    end
    clip:SetScript("OnShow", Ronin.SkyRun); clip:SetScript("OnHide", function() for _, a in ipairs(skies) do a:Stop() end end)
end

local marks = {}
function Ronin.SideMark(name)
    local at = (name == "home" or name == "links" or name == "guide") and name or "all"
    for k, b in pairs(marks) do b.on = (k == at); b.paint() end
end
function Ronin.BuildSide(f, go)
    K = Ronin.Kit
    local F = K.Font
    local bold, med, small = F("RoninFontSideB", K.F_BOLD, 13, 0.93, 0.95, 1), F("RoninFontSide", K.F_MED, 13, 0.80, 0.85, 0.94), F("RoninFontSideS", K.F_MED, 11, 0.62, 0.69, 0.80)
    local name = F("RoninFontSideN", K.F_BOLD, 17, 0.93, 0.95, 1)
    local s = Ronin.CF("Frame", nil, f, "BackdropTemplate"); s:SetPoint("TOPLEFT", 1, -1); s:SetPoint("BOTTOMLEFT", 1, 1); s:SetWidth(Ronin.SIDE - 2); s:SetFrameLevel(f:GetFrameLevel() + 2)
    local bg = s:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(s); bg:SetTexture(K.WHITE); Ronin.Skins.Hand(function(b) if b then bg:SetVertexColor(1, 1, 1, 0.88) elseif Ronin.Skins.now == "classic" then bg:SetVertexColor(0.04, 0.025, 0.015, 0.80) else bg:SetVertexColor(0.024, 0.040, 0.094, 0.78) end end)
    local ln = s:CreateTexture(nil, "ARTWORK"); ln:SetPoint("TOPRIGHT"); ln:SetPoint("BOTTOMRIGHT"); ln:SetWidth(1); ln:SetColorTexture(0.20, 0.29, 0.50, 0.9)
    local logo = s:CreateTexture(nil, "ARTWORK"); logo:SetTexture(K.MEDIA .. "Icon.tga"); logo:SetSize(46, 46); logo:SetPoint("TOPLEFT", 16, -18)
    local a = s:CreateFontString(nil, "OVERLAY", name); a:SetPoint("TOPLEFT", 72, -23); a:SetText("RONIN")
    local b = s:CreateFontString(nil, "OVERLAY", small); b:SetPoint("TOPLEFT", 73, -44); b:SetText(K.IsRetail() and "Retail" or "WoW: Forever"); b:SetTextColor(0.55, 0.78, 1)
    local function hideFrame() K.frame():Hide() end
    local function talents()
        local plan = Ronin.HomePlan(); if not plan.retail then Ronin.ShowCheck(); return end
        local keys = {}; for _, r in ipairs(plan.rows) do keys[#keys + 1] = r.key end
        if #keys == 0 then SlashCmdList["RONIN"]("talents") else Ronin.ShowTalents(keys, "Talents for " .. tostring(plan.title)) end
    end
    local list = {
        { "home", "home", "Home", function() go("home") end }, { "all", "all", "All classes", function() go("welcome") end },
        { "tal", "tal", K.IsRetail() and "Talents" or "Check", talents }, { "guide", "guide", "Class Guide", function() go("guide") end },
        { "rhythm", "rhythm", "Rhythm", function() hideFrame(); Ronin.Rhythm.Show() end }, { "log", "log", "How it ran", function() Ronin.ShowLog() end },
        { "rep", "rep", "Report", function() Ronin.ShowReportPanel() end }, { "skin", "skin", "Skins", function() go("home"); Ronin.ShowSkins() end },
        { "news", "news", "News", function() Ronin.ShowNews() end }, { "links", "link", "Links", function() Ronin.ShowLinks() end },
    }
    s.items = {}
    for i, e in ipairs(list) do
        local n = Ronin.CF("Button", nil, s); n:SetSize(Ronin.SIDE - 3, 38); n:SetPoint("TOPLEFT", 0, -84 - (i - 1) * 40); n:SetFrameLevel(s:GetFrameLevel() + 2)
        local lit = n:CreateTexture(nil, "BACKGROUND"); lit:SetAllPoints(n); lit:SetColorTexture(0.94, 0.73, 0.36, 0.16); lit:Hide()
        local bar = n:CreateTexture(nil, "ARTWORK"); bar:SetPoint("TOPLEFT"); bar:SetPoint("BOTTOMLEFT"); bar:SetWidth(3); bar:SetColorTexture(0.94, 0.73, 0.36, 1); bar:Hide()
        local ic = Icon(n, e[2], 20, 0.62, 0.69, 0.80); ic:SetPoint("LEFT", 18, 0)
        local t = n:CreateFontString(nil, "OVERLAY", med); t:SetPoint("LEFT", 50, 0); t:SetText(e[3]); n.label = t
        function n.paint(over)
            local on = n.on or over
            if on then lit:Show() else lit:Hide() end; if n.on then bar:Show() else bar:Hide() end
            lit:SetAlpha(n.on and 1 or 0.55); t:SetFontObject(n.on and bold or med)
            if on then ic:SetVertexColor(0.94, 0.73, 0.36, 1) else ic:SetVertexColor(0.62, 0.69, 0.80, 1) end
        end
        n:SetScript("OnEnter", function() n.paint(true) end); n:SetScript("OnLeave", function() n.paint() end); n:SetScript("OnClick", e[4])
        if e[1] == "news" then n.new = n:CreateFontString(nil, "OVERLAY", small); n.new:SetPoint("RIGHT", -16, 0); n.new:SetText("|cfff0bb5cNEW|r"); n.new:Hide() end
        s.items[e[1]] = n; if e[1] == "home" or e[1] == "all" or e[1] == "links" or e[1] == "guide" then marks[e[1]] = n end
    end
    -- how it stands: the combat log, and which version this is
    local c = Ronin.CF("Button", nil, s); c:SetSize(Ronin.SIDE - 3, 30); c:SetPoint("BOTTOMLEFT", 0, 34); c:SetFrameLevel(s:GetFrameLevel() + 2)
    local d = Icon(c, "dot", 26, 0.38, 0.86, 0.55); d:SetPoint("LEFT", 13, 0)
    c.label = c:CreateFontString(nil, "OVERLAY", med); c.label:SetPoint("LEFT", 44, 0); c.label:SetText("Combat log: On"); c.dot = d
    c:SetScript("OnClick", function() L.Toggle() end); s.logBtn = c; Ronin.SideLog = c
    local v = s:CreateFontString(nil, "OVERLAY", small); v:SetPoint("BOTTOMLEFT", 18, 16); v:SetText("V" .. K.VERSION)
    Ronin.Side = s; if Ronin.NewsBadge then Ronin.NewsBadge() end
    return s
end

-- Links: a picture and a box for each. A click marks the text, then Ctrl+C.
function Ronin.BuildLinks(inner)
    K = Ronin.Kit
    local C, F = K.C, K.Font
    local big, head = F("RoninFontLinkT", K.F_BOLD, 28, 0.93, 0.95, 1), F("RoninFontLinkH", K.F_BOLD, 15, 0.93, 0.95, 1)
    local small, edit = F("RoninFontLinkS", K.F_MED, 12, 0.62, 0.69, 0.80), F("RoninFontLinkE", K.F_MED, 13, 0.93, 0.95, 1)
    local page = Ronin.CF("Frame", nil, inner); page:SetAllPoints(inner); page.fade = K.FadeIn(page); Ronin.LinksPage = page
    local box = Ronin.CF("Frame", nil, page); box:SetSize(660, 560); box:SetPoint("TOP", page, "TOP", 0, -8)
    local t = box:CreateFontString(nil, "OVERLAY", big); t:SetPoint("TOP", 0, -40); t:SetText("Links")
    local note = box:CreateFontString(nil, "OVERLAY", small); note:SetPoint("TOP", 0, -82); page.note = note
    page.cards = {}
    for n, e in ipairs(Ronin.LINKS) do
        local c = Ronin.CF("Button", nil, box, "BackdropTemplate"); c:SetSize(620, 66); c:SetPoint("TOP", 0, -110 - (n - 1) * 72)
        c:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }); c:SetBackdropColor(unpack(C.row)); c:SetBackdropBorderColor(unpack(C.edge))
        local i = c:CreateTexture(nil, "ARTWORK"); i:SetTexture(K.MEDIA .. e.pic .. ".tga"); i:SetSize(44, 44); i:SetPoint("LEFT", 13, 0)
        local a = c:CreateFontString(nil, "OVERLAY", head); a:SetPoint("LEFT", 74, 0); a:SetText(e.name)
        local q = Ronin.CF("EditBox", nil, c, "BackdropTemplate"); q:SetSize(410, 36); q:SetPoint("RIGHT", -14, 0); q:SetAutoFocus(false); q:SetFontObject(edit); q:SetTextInsets(12, 12, 0, 0)
        q:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }); q:SetBackdropColor(0.04, 0.07, 0.16, 1); q:SetBackdropBorderColor(unpack(C.gold))
        q:SetText(e.link); if q.SetCursorPosition then q:SetCursorPosition(0) end
        local function mark() q:HighlightText(); note:SetText("|cfff0bb5c" .. e.name .. "|r is marked. Press Ctrl+C.") end
        q:SetScript("OnEditFocusGained", mark); q:SetScript("OnEditFocusLost", function() q:HighlightText(0, 0) end); q:SetScript("OnEscapePressed", function() q:ClearFocus() end)
        q:SetScript("OnTextChanged", function(self, user) if user then self:SetText(e.link); self:HighlightText() end end)
        c:SetScript("OnClick", function() q:SetFocus(); mark() end); c:SetScript("OnEnter", function() c:SetBackdropColor(0.08, 0.13, 0.26, 1); c:SetBackdropBorderColor(unpack(C.gold)) end); c:SetScript("OnLeave", function() c:SetBackdropColor(unpack(C.row)); c:SetBackdropBorderColor(unpack(C.edge)) end)
        c.link = q; page.cards[n] = c
    end
    function page.Refresh() note:SetText("Click a link, then press Ctrl+C.") end
    page.Refresh(); page:Hide()
    return page
end

-- Class Guide (Ron1n, 28 Dec 2026): one page for your spec. How it plays, your keys, tips and what is hard. The words come
-- from Guide.lua (made by tools/class_guide.py, the website reads the same ones); the keys are read from the macro itself.
function Ronin.ClassColour(plan)   -- "Balance Druid" with the class in its own colour
    local cc = type(RAID_CLASS_COLORS) == "table" and RAID_CLASS_COLORS[plan.tag or ""] or nil
    local hex = cc and string.format("|cff%02x%02x%02x", math.floor(cc.r * 255), math.floor(cc.g * 255), math.floor(cc.b * 255)) or "|cfff0bb5c"
    local a, z = (plan.title or ""):find(plan.class, 1, true)
    return a and (plan.title:sub(1, a - 1) .. hex .. plan.class .. "|r" .. plan.title:sub(z + 1)) or (plan.title or "Ronin")
end
function Ronin.BuildGuide(inner)
    K = Ronin.Kit
    local C, F = K.C, K.Font
    local big, head = F("RoninFontGuideT", K.F_BOLD, 28, 0.93, 0.95, 1), F("RoninFontGuideH", K.F_BOLD, 14, 0.94, 0.73, 0.36)
    local txt, small = F("RoninFontGuideX", K.F_MED, 13, 0.80, 0.85, 0.94), F("RoninFontGuideS", K.F_MED, 11, 0.62, 0.69, 0.80)
    local bold = F("RoninFontGuideB", K.F_BOLD, 13, 0.93, 0.95, 1)
    local page = Ronin.CF("Frame", nil, inner); page:SetAllPoints(inner); page.fade = K.FadeIn(page); Ronin.GuidePage = page
    local box = Ronin.CF("Frame", nil, page); box:SetSize(720, 596); box:SetPoint("TOP", page, "TOP", 0, -8)
    local function Panel(w, h, gold)
        local p = Ronin.CF("Frame", nil, box, "BackdropTemplate"); p:SetSize(w, h)
        p:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }); p:SetBackdropColor(unpack(C.row)); p:SetBackdropBorderColor(unpack(gold and C.gold or C.edge)); return p
    end
    local function Text(p, font, x, y, w, words)
        local t = p:CreateFontString(nil, "OVERLAY", font); t:SetPoint("TOPLEFT", x, y); if w then t:SetWidth(w); t:SetJustifyH("LEFT"); t:SetJustifyV("TOP") end
        if t.SetSpacing then t:SetSpacing(3) end; if words then t:SetText(words) end; return t
    end
    page.title = box:CreateFontString(nil, "OVERLAY", big); page.title:SetPoint("TOP", 0, -24)
    page.how = box:CreateFontString(nil, "OVERLAY", txt); page.how:SetPoint("TOP", 0, -66); page.how:SetWidth(680); if page.how.SetSpacing then page.how:SetSpacing(3) end
    local k = Panel(300, 198); k:SetPoint("TOPLEFT", 0, -116); Text(k, head, 16, -12, nil, "Your keys"); page.keys = {}
    for i, e in ipairs({ { "Your key", "The whole rotation" }, { "Shift" }, { "Ctrl" }, { "Alt" } }) do
        local c = Ronin.CF("Frame", nil, k, "BackdropTemplate"); c:SetSize(66, 26); c:SetPoint("TOPLEFT", 16, -38 - (i - 1) * 32)
        c:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }); c:SetBackdropColor(0.08, 0.13, 0.26, 1); c:SetBackdropBorderColor(unpack(C.edge))
        local n = c:CreateFontString(nil, "OVERLAY", small); n:SetPoint("CENTER"); n:SetText(e[1]); n:SetTextColor(0.94, 0.73, 0.36)
        local t = k:CreateFontString(nil, "OVERLAY", bold); t:SetPoint("LEFT", c, "RIGHT", 11, 0); t:SetText(e[2] or ""); page.keys[i] = t
    end
    Text(k, small, 16, -172, 270, "One key is enough. The rest is your choice.")
    local t = Panel(410, 198); t:SetPoint("TOPLEFT", 310, -116); Text(t, head, 16, -12, nil, "Tips"); page.tips = {}
    for i = 1, 4 do
        local q = Text(t, txt, 32, 0, 362); local d = t:CreateTexture(nil, "ARTWORK"); d:SetColorTexture(0.94, 0.73, 0.36, 1); d:SetSize(5, 5); d:SetPoint("TOPLEFT", q, "TOPLEFT", -14, -5); q.dot = d; page.tips[i] = q
    end
    local g = Panel(720, 92, true); g:SetPoint("TOP", 0, -326); Text(g, head, 16, -12, nil, "Good to know"); page.note = Text(g, txt, 16, -34, 688); page.good = g
    local b = K.MakeButton(box, "Back to my macros", 200, 36, true); b:SetPoint("BOTTOMRIGHT", 0, 4); b:SetScript("OnClick", function() K.ShowPage("home") end)
    local f = K.MakeButton(box, "First steps with Ronin", 200, 36, false); f:SetPoint("BOTTOMLEFT", 0, 4); f:SetScript("OnClick", function() Ronin.ShowGuide(1) end)
    function page.Refresh()
        local plan = Ronin.HomePlan(); local key = plan.rows[1] and plan.rows[1].key; local e = key and Ronin.GUIDE_OF[key]; page.guide = e
        page.title:SetText(Ronin.ClassColour(plan))
        for _, x in ipairs({ k, t }) do x:SetShown(e ~= nil) end; g:SetShown(e ~= nil and e.note ~= nil)
        if not e then page.how:SetText(plan.state == "choose" and "Choose on the first page what you play. Then your guide is here." or "Ronin has no macro for this one yet."); return end
        page.how:SetText(e.how)
        local hk = Ronin.HomeKeys(key)
        for i, m in ipairs({ "shift", "ctrl", "alt" }) do page.keys[i + 1]:SetText(hk[m] or "-") end
        local y = -38
        for i, q in ipairs(page.tips) do
            local w = e.tips[i]; q:SetShown(w ~= nil); q.dot:SetShown(w ~= nil)
            if w then q:ClearAllPoints(); q:SetPoint("TOPLEFT", 32, y); q:SetText(w); local h = q.GetStringHeight and q:GetStringHeight() or 0; if type(h) ~= "number" or h < 10 then h = #w > 58 and 31 or 14 end; y = y - h - 9 end
        end
        page.note:SetText(e.note or "")
    end
    page:Hide(); return page
end
function Ronin.ShowClassGuide() if K.frame():IsShown() then K.ShowPage("guide") end end

function Ronin.BuildHome(inner)
    K = Ronin.Kit
    local C, F = K.C, K.Font
    TITLE = F("RoninFontHomeTitle", K.F_BOLD, 28, 0.93, 0.95, 1)
    BIG   = F("RoninFontHomeBig", K.F_BOLD, 19, 0.027, 0.043, 0.094)
    MID   = F("RoninFontHomeMid", K.F_BOLD, 14, 0.93, 0.95, 1)
    TXT   = F("RoninFontHomeText", K.F_MED, 12, 0.80, 0.85, 0.94)
    SMALL = F("RoninFontHomeSmall", K.F_MED, 11, 0.62, 0.69, 0.80)
    local page = Ronin.CF("Frame", nil, inner); page:SetAllPoints(inner)
    H = page; Ronin.HomePage = page
    page.fade = K.FadeIn(page)
    local box = Ronin.CF("Frame", nil, page); box:SetSize(720, 596); box:SetPoint("TOP", page, "TOP", 0, -8); page.box = box
    -- Ron1n, 25 Dec 2026: the first GSE add-on with its own simulator, written in Rust. It stands where everybody sees it.
    local ru = Ronin.CF("Frame", nil, box, "BackdropTemplate"); ru:SetSize(136, 28); ru:SetPoint("TOPRIGHT", 0, -12); page.rust = ru
    ru:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }); ru:SetBackdropColor(0.10, 0.09, 0.11, 1); ru:SetBackdropBorderColor(0.94, 0.73, 0.36, 0.75)
    local rt = ru:CreateFontString(nil, "OVERLAY", SMALL); rt:SetPoint("CENTER", 0, 0); rt:SetText("Powered by Rust"); rt:SetTextColor(0.94, 0.73, 0.36)
    ru:EnableMouse(true)
    ru:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT"); GameTooltip:SetText("Ronin Simulation", 0.94, 0.73, 0.36)
        GameTooltip:AddLine("The first GSE add-on with its own simulator, written in Rust. Our macros are tested there before you get them.", 0.80, 0.85, 0.94, true); GameTooltip:Show()
    end)
    ru:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    page.title = box:CreateFontString(nil, "OVERLAY", TITLE); page.title:SetPoint("TOP", 0, -44)
    page.sub = box:CreateFontString(nil, "OVERLAY", SMALL); page.sub:SetPoint("TOP", 0, -84)
    local ch = Ronin.CF("Button", nil, box); ch:SetSize(70, 22); ch:SetPoint("LEFT", page.sub, "RIGHT", 6, 0)
    ch.label = ch:CreateFontString(nil, "OVERLAY", SMALL); ch.label:SetPoint("LEFT", 0, 0); ch.label:SetText("Change"); ch.label:SetTextColor(0.27, 0.69, 1)
    ch:SetScript("OnClick", function() page.choosing = true; page.Refresh() end); page.change = ch
    local go = K.MakeButton(box, "Install my macros", 380, 54, true); go:SetPoint("TOP", 0, -112); go.label:SetFontObject(BIG); page.go = go
    go:SetScript("OnEnter", nil); go:SetScript("OnLeave", nil)
    page.say = box:CreateFontString(nil, "OVERLAY", TXT); page.say:SetPoint("TOP", 0, -174); page.say:SetWidth(700)
    H.Say = function(t) page.say:SetText(t or "") end
    page.lines, page.pick = {}, {}
    for i = 1, 5 do
        local r = Ronin.CF("Frame", nil, box, "BackdropTemplate"); r:SetSize(720, 58); r:SetPoint("TOP", 0, -204 - (i - 1) * 65)
        r:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }); r:SetBackdropColor(unpack(C.row)); r:SetBackdropBorderColor(unpack(C.edge))
        local ib = Ronin.CF("Frame", nil, r, "BackdropTemplate"); ib:SetSize(42, 42); ib:SetPoint("LEFT", 9, 0)
        ib:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }); ib:SetBackdropColor(0.04, 0.07, 0.16, 1); ib:SetBackdropBorderColor(unpack(C.gold)); r.ib = ib
        r.icon = Icon(ib, "st", 28); r.icon:SetPoint("CENTER")
        r.t = r:CreateFontString(nil, "OVERLAY", MID); r.t:SetPoint("TOPLEFT", 64, -11)
        r.s = r:CreateFontString(nil, "OVERLAY", SMALL); r.s:SetPoint("TOPLEFT", 64, -32)
        r.b = K.MakeButton(r, "Put on my bar", 150, 34, true); r.b:SetPoint("RIGHT", -12, 0)
        r.b:SetScript("OnClick", function() page.RowClick(r) end)
        r:Hide(); page.lines[i] = r
    end
    for i = 1, 10 do
        local b = K.MakeButton(box, "", 340, 42, false); b.label:SetFontObject(MID)
        b:SetPoint("TOPLEFT", ((i - 1) % 2) * 360 + 10, -130 - math.floor((i - 1) / 2) * 52)
        b:Hide(); page.pick[i] = b
    end
    -- Class Guide: under your macros (Ron1n, 28 Dec 2026). The keys stand there now, this page stays calm.
    local gr = Ronin.CF("Button", nil, box, "BackdropTemplate"); gr:SetSize(720, 58); page.guide = gr
    gr:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 })
    local function lit(on) gr:SetBackdropColor(unpack(on and { 0.08, 0.13, 0.26, 1 } or C.row)); gr:SetBackdropBorderColor(unpack(C.gold)) end; lit()
    local gi = Icon(gr, "guide", 30); gi:SetPoint("LEFT", 15, 0)
    local g1 = gr:CreateFontString(nil, "OVERLAY", MID); g1:SetPoint("TOPLEFT", 64, -11); g1:SetText("Class Guide")
    local g2 = gr:CreateFontString(nil, "OVERLAY", SMALL); g2:SetPoint("TOPLEFT", 64, -32); g2:SetText("How it plays, your keys and tips for your spec")
    local g3 = gr:CreateFontString(nil, "OVERLAY", MID); g3:SetPoint("RIGHT", -20, 0); g3:SetText("Open"); g3:SetTextColor(0.94, 0.73, 0.36)
    gr:SetScript("OnEnter", function() lit(true) end); gr:SetScript("OnLeave", function() lit() end); gr:SetScript("OnClick", function() K.ShowPage("guide") end)
    -- Skins: one click, the whole of Ronin changes at once
    function Ronin.ShowSkins()
        local p = page.skins
        if not p then
            p = Ronin.CF("Frame", nil, box, "BackdropTemplate"); p:SetSize(380, 344); p:SetPoint("TOP", box, "TOP", 0, -112); p:SetFrameLevel(box:GetFrameLevel() + 32); p:EnableMouse(true); page.skins = p
            p:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }); p:SetBackdropColor(0.03, 0.05, 0.12, 1); p:SetBackdropBorderColor(unpack(C.gold))
            local t = p:CreateFontString(nil, "OVERLAY", MID); t:SetPoint("TOP", 0, -16); t:SetText("Choose your skin"); p.skinRows = {}
            for i, key in ipairs(Ronin.Skins.order) do
                local d = Ronin.Skins.list[key]; local b = K.MakeButton(p, d.name, 348, 56, false); b:SetPoint("TOP", 0, -44 - (i - 1) * 62); b.key = key
                b.label:SetFontObject(MID); b.label:ClearAllPoints(); b.label:SetPoint("TOPLEFT", 14, -11); b:SetScript("OnMouseDown", nil); b:SetScript("OnMouseUp", nil)
                local s = b:CreateFontString(nil, "OVERLAY", SMALL); s:SetPoint("TOPLEFT", 14, -32); s:SetText(d.sub)
                for j, hex in ipairs(d.show) do   -- its own colours, the same in every skin
                    local q = CreateFrame("Frame", nil, b, "BackdropTemplate"); q:SetSize(22, 22); q:SetPoint("RIGHT", -14 - (3 - j) * 26, 0); q:SetBackdrop({ bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 })
                    q:SetBackdropColor(tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255, 1); q:SetBackdropBorderColor(0.55, 0.60, 0.70, 1)
                end
                local function mark() if K.DB().skin == key or (not K.DB().skin and key == "ronin") then b:SetBackdropBorderColor(unpack(C.gold)) else b:SetBackdropBorderColor(unpack(C.edge)) end end
                b.mark = mark; if b.HookScript then b:HookScript("OnLeave", mark) end
                b:SetScript("OnClick", function() K.DB().skin = key; Ronin.Skins.Apply(key); for _, r in ipairs(p.skinRows) do r.mark() end
                    if type(page.fade) == "table" and page.fade.Play then page.fade:Stop(); page.fade:Play() end   -- the new colours come in softly
                end); p.skinRows[i] = b
            end
            local sk = K.MakeButton(p, "", 348, 34, false); sk:SetPoint("TOP", 0, -234); page.skyBtn = sk
            local function word() sk.label:SetText(K.DB().skyOff and "Moving sky: Off" or "Moving sky: On") end; word()
            sk:SetScript("OnClick", function() K.DB().skyOff = not K.DB().skyOff or nil; word(); Ronin.SkyRun() end)
            local x = K.MakeButton(p, "Close", 120, 34, true); x:SetPoint("BOTTOM", 0, 18); x:SetScript("OnClick", function() p:Hide() end); p:Hide()
        end
        for _, r in ipairs(p.skinRows) do r.mark() end
        if p:IsShown() then p:Hide() else p:Show() end
    end
    page.news = box:CreateFontString(nil, "OVERLAY", SMALL); page.news:SetPoint("BOTTOMLEFT", 0, 16)
    -- Ron1n, 27 Dec 2026: one quiet button for the Ronin Client, only here in our own window: no chat line, no pop-up
    local cl = K.MakeButton(box, "Best experience with Ronin Client", 292, 36, false); cl:SetPoint("BOTTOMRIGHT", 0, 4); cl.label:SetFontObject(TXT); cl.label:ClearAllPoints(); cl.label:SetPoint("LEFT", 44, 0); cl.label:SetTextColor(0.94, 0.73, 0.36)
    local ci = cl:CreateTexture(nil, "ARTWORK"); ci:SetTexture(K.MEDIA .. "H_rep.tga"); ci:SetSize(20, 20); ci:SetPoint("LEFT", 14, 0); ci:SetVertexColor(0.94, 0.73, 0.36, 1); page.client = cl
    cl:SetScript("OnClick", function() Ronin.ShowCopy("Ronin Client", "Free, for Windows and Linux. It sends your fights after you play, without names, and tells you when we answer. Ctrl+C copies the link.", "https://ron1n.cc/client.html") end)

    function page.RowClick(r)
        if r.act == "add" then
            local ok, err = Ronin.HomeInstall({ r.key }); page.Refresh(); if ok then page.Later() end
            if not ok then H.Say("|cffff7a6b" .. err .. "|r") end
        elseif r.act == "bar" then Ronin.PutOnBar(r.key) end
    end
    function page.Later()   -- GSE imports a moment later: look again
        if type(C_Timer) ~= "table" or not C_Timer.After then return end
        -- GSE saves new macros in its own queue, every 7 seconds as it comes (up to 60 in its options): look until they are there
        page.run = (page.run or 0) + 1; local run, n = page.run, 0; page.wait = true; page.Refresh()
        local function look()
            if run ~= page.run then return end
            n = n + 1
            local none = StateOf(Ronin.HomePlan().rows or {})
            if #none == 0 or n >= 130 then page.wait = nil else C_Timer.After(0.5, look) end
            if not page.wait and page:IsShown() then page.Refresh() end
        end
        C_Timer.After(0.5, look)
    end
    go:SetScript("OnClick", function()
        if go.mode == "done" or not page.todo then return end
        if go.mode == "reload" then if type(ReloadUI) == "function" then ReloadUI() end return end
        local ok, err = Ronin.HomeInstall(page.todo)
        page.Refresh(); if ok then page.Later() end
        if not ok then H.Say("|cffff7a6b" .. err .. "|r") end
    end)
    function page.Refresh()
        local gse = K.EnsureGSE()
        local plan = Ronin.HomePlan(); page.plan = plan
        Label(); if Ronin.NewsBadge then Ronin.NewsBadge() end
        page.title:SetText(Ronin.ClassColour(plan))
        local N = Ronin.NEWS
        page.news:SetText(N and ("|cfff0bb5cNew|r  " .. tostring(N.headline or "")) or "")
        for _, r in ipairs(page.lines) do r:Hide() end
        for _, b in ipairs(page.pick) do b:Hide() end
        if page.skins then page.skins:Hide() end; page.change:Hide(); page.guide:Hide(); go:Show(); page.todo = nil
        if plan.state == "none" then
            page.sub:SetText(plan.retail and "Ronin has no macro for this specialization yet" or "Ronin has no macro for your class here yet")
            BigStyle(go, "other"); go.label:SetText("All classes and specs"); H.Say("")
            go.mode = "done"; go:Hide(); return
        end
        if plan.state == "choose" or (page.choosing and plan.choices) then
            page.sub:SetText(plan.ask); go:Hide(); H.Say("")
            for i, c in ipairs(plan.choices) do
                local b = page.pick[i]
                if b then
                    b.label:SetText(c.label); b:Show()
                    b:SetScript("OnClick", function() Pick(plan.pickId, c.id); page.choosing = nil; page.Refresh() end)
                end
            end
            return
        end
        page.sub:SetText(plan.auto and ("Found automatically" .. (plan.hero and (": " .. plan.hero) or "")) or (plan.hero or "Your choice"))
        page.change:SetShown(plan.canChange and plan.choices ~= nil and #plan.choices > 1)
        local none, upd = StateOf(plan.rows)
        if not gse then
            BigStyle(go, "done"); go.label:SetText("GSE is missing"); H.Say("Ronin needs the free add-on GSE. Install it, then type /ronin again.")
        elseif Ronin.needReload then
            BigStyle(go, "reload"); page.todo = {}; go.label:SetText("Reload to finish"); H.Say("One reload and GSE plays the new version. Your keys stay the same.")
        elseif #none > 0 and page.wait then
            BigStyle(go, "done"); go.label:SetText("Installing"); H.Say("GSE saves your macro. This takes a few seconds, the window updates itself.")
        elseif #none > 0 then
            BigStyle(go, "install"); page.todo = {}
            for _, k in ipairs(none) do table.insert(page.todo, k) end
            for _, k in ipairs(upd) do table.insert(page.todo, k) end
            go.label:SetText("Install my macros"); H.Say(#none .. (#none == 1 and " macro" or " macros") .. " for you. One click.")
        elseif #upd > 0 then
            BigStyle(go, "update"); page.todo = upd; go.label:SetText("Update"); H.Say("A new Ronin version is here. Your keys stay the same.")
        else
            BigStyle(go, "done"); go.label:SetText("All good"); H.Say("Your macros are installed. Put them on your bar and play.")
        end
        page.guide:ClearAllPoints(); page.guide:SetPoint("TOP", 0, -204 - #plan.rows * 65 - 8); page.guide:SetShown(#plan.rows <= 4 and Ronin.GUIDE_OF[plan.rows[1].key] ~= nil)
        for i, e in ipairs(plan.rows) do
            local r = page.lines[i]
            if r then
                local on = e.st ~= "none"
                r.key = e.key; r.icon:SetTexture(K.MEDIA .. "H_" .. e.kind .. ".tga"); r.t:SetText(e.label); r.s:SetText(e.sub)
                r.act = on and "bar" or (#none == 0 or e.extra) and gse and "add" or nil
                r.b.label:SetText(on and "Put on my bar" or r.act and "Add" or page.wait and "One moment" or "After install")
                -- colours, never SetAlpha: the game kept the old see-through look until the window was opened again (Ron1n, 25 Dec 2026)
                r.b:EnableMouse(r.act ~= nil)
                r.b:SetBackdropColor(unpack(r.act and { 0.94, 0.73, 0.36, 1 } or { 0.08, 0.13, 0.26, 1 })); r.b:SetBackdropBorderColor(unpack(r.act and C.gold or C.edge))
                r.b.label:SetTextColor(unpack(r.act and { 0.027, 0.043, 0.094 } or { 0.62, 0.69, 0.80 }))
                if on then r.icon:SetVertexColor(0.94, 0.73, 0.36, 1) else r.icon:SetVertexColor(0.50, 0.55, 0.65, 1) end
                r:Show()
            end
        end
    end
    -- GSE imports in its own time, and spec or talents can change while the window is open
    local ev = Ronin.CF("Frame")
    for _, e in ipairs({ "PLAYER_SPECIALIZATION_CHANGED", "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED" }) do pcall(ev.RegisterEvent, ev, e) end
    ev:SetScript("OnEvent", function() if page:IsShown() and K.frame():IsShown() then page.Refresh() end end)
    return page
end
