--[[
    Kata: your macro, step by step (29 December 2026). A kata is a fixed row of moves that you repeat until it is perfect.
    Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
]]
local _, Ronin = ...
-- one step as people read it: { "Implosion", "Shadow Bolt" }, what a plain press plays, without the spells that hang on Shift, Ctrl or Alt or bring you into your form
local ASIDE = { "[%[,]mod:", "nostance", "noform", "nopet" }
function Ronin.KataStep(text)
    local names, trinket, seen = {}, false, {}
    for line in (text .. "\n"):gmatch("(.-)\n") do
        local cmd, body = line:match("^/(%a+)%s+(.*)$")
        if cmd == "cast" or cmd == "castsequence" or cmd == "use" then
            for c in (body .. ";"):gmatch("([^;]*);") do
                local aside = false; for _, w in ipairs(ASIDE) do if c:find(w) then aside = true end end
                if not aside then
                    local s = c:gsub("%b[]", ""):gsub("reset=%S+", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("^!", "")
                    if cmd == "castsequence" then
                        local once, row = {}, {}
                        for q in s:gmatch("[^,]+") do local p = q:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^!", ""); if p:lower() ~= "null" and not once[p] then once[p] = true; row[#row + 1] = p end end
                        s = table.concat(row, " / ")
                    elseif cmd == "use" and tonumber(s) then trinket = true; s = "" end
                    if s ~= "" and not seen[s] then seen[s] = true; names[#names + 1] = s end
                    break                      -- the first part that fits plays, the others are for another form
                end
            end
        end
    end
    if trinket then names[#names + 1] = "Trinket" end
    return names
end
-- the row of one macro as you play it: every step that looks the same once, how often it comes in one round, and the pictures of its spells
function Ronin.KataRow(key)
    local order, _, raw = Ronin.Play.Texts(key, true); local out, at = {}, {}
    for i, t in ipairs(order) do
        local names = Ronin.KataStep(t); local k = table.concat(names, "|")
        if at[k] then at[k].n = at[k].n + 1
        else
            local ids = {}; for q, x in ipairs(Ronin.KataStep(raw[i])) do for id in x:gmatch("%d+") do ids[#ids + 1] = { id = tonumber(id), name = Ronin.Play.Name(id) } end end
            at[k] = { n = 1, names = names, ids = ids }; out[#out + 1] = at[k]
        end
    end
    return out, #order
end
-- the spells of a macro, the ones that lead most steps first: for the pictures on Home
function Ronin.KataSpells(key, max)
    local n, list = {}, {}
    for i, s in ipairs((Ronin.KataRow(key))) do for q, e in ipairs(s.ids) do if not n[e.id] then n[e.id] = { id = e.id, name = e.name, at = #list, w = 0 }; list[#list + 1] = n[e.id] end; n[e.id].w = n[e.id].w + (q == 1 and s.n * 3 or s.n) end end
    table.sort(list, function(a, b) if a.w ~= b.w then return a.w > b.w end return a.at < b.at end); for i = #list, (max or 8) + 1, -1 do list[i] = nil end; return list
end
---------------------------------------------------------------- one page: on the left the macros of Ronin and yours beneath, on the right the steps
local PER = 9
function Ronin.BuildKata(inner)
    local K = Ronin.Kit; local C, F = K.C, K.Font; local KT = Ronin.Katas
    local big, mid = F("RoninFontKataT", K.F_TITLE, 28, 0.93, 0.95, 1), F("RoninFontKataM", K.F_BOLD, 13, 0.93, 0.95, 1)
    local txt, small = F("RoninFontKataX", K.F_MED, 12, 0.80, 0.85, 0.94), F("RoninFontKataS", K.F_MED, 11, 0.62, 0.69, 0.80)
    local EDGE = { bgFile = K.WHITE, edgeFile = K.WHITE, edgeSize = 1 }
    local page = Ronin.CF("Frame", nil, inner); page:SetAllPoints(inner); page.fade = K.FadeIn(page); Ronin.KataPage = page
    local box = Ronin.CF("Frame", nil, page); box:SetSize(720, 596); box:SetPoint("TOP", page, "TOP", 0, -8); page.box = box; Ronin.Halo(box)
    page.title = box:CreateFontString(nil, "OVERLAY", big); page.title:SetPoint("TOP", 0, -17); page.title:SetText("Kata")
    page.sub = box:CreateFontString(nil, "OVERLAY", small); page.sub:SetPoint("TOP", 0, -53)
    page.tabs, page.rows, page.which, page.from = {}, {}, 1, 1
    local bar = Ronin.TabBar(box, -94); page.bar = bar
    -- left: every macro is one button
    local function Head(t) local f = box:CreateFontString(nil, "OVERLAY", mid); f:SetText(t); f:SetTextColor(0.94, 0.73, 0.36); return f end
    page.headA, page.headB = Head("Ronin"), Head("Yours")
    for i = 1, Ronin.Play.MAX + 1 do
        local b = Ronin.CF("Button", nil, box, "BackdropTemplate"); b:SetSize(186, 40); b:SetBackdrop(EDGE); b.pic = b:CreateTexture(nil, "ARTWORK"); b.pic:SetSize(28, 28); b.pic:SetPoint("LEFT", 7, 0)
        b.label = b:CreateFontString(nil, "OVERLAY", txt); b.label:SetPoint("TOPLEFT", 43, -6); b.label:SetWidth(138); b.label:SetJustifyH("LEFT"); b.label:SetWordWrap(false); b.keyt = b:CreateFontString(nil, "OVERLAY", small); b.keyt:SetPoint("TOPLEFT", 43, -21); b.keyt:SetWidth(138); b.keyt:SetJustifyH("LEFT"); b.keyt:SetWordWrap(false)
        b:SetScript("OnEnter", function() b:SetBackdropBorderColor(unpack(C.gold)) end); b:SetScript("OnLeave", function() b:SetBackdropBorderColor(unpack(b.on and C.gold or C.edge)) end)
        b:SetScript("OnClick", function() page.which, page.from, page.paste = i, 1, nil; page.Refresh() end); page.tabs[i] = b
    end
    local function Took(k, why)
        if not k then page.no = why; return page.Refresh() end
        page.paste, page.no = nil, nil; page.want = k; page.Refresh()
    end
    local nw = K.MakeButton(box, "New Kata", 186, 36, true); nw:SetScript("OnClick", function() Took(KT.New("Kata " .. (#KT.List() + 1))) end); page.new = nw
    local pc = K.MakeButton(box, "Paste a code", 186, 28, false); pc.label:SetFontObject(small); pc:SetScript("OnClick", function() page.paste, page.no = true, nil; page.Refresh() end); page.code = pc

    -- right: the steps of a Ronin macro
    local p = Ronin.CF("Frame", nil, box, "BackdropTemplate"); p:SetSize(520, 34 + PER * 38 + 6); page.panel = p; p:SetBackdrop(EDGE); p:SetBackdropColor(unpack(C.row)); p:SetBackdropBorderColor(unpack(C.edge))
    local note = p:CreateFontString(nil, "OVERLAY", small); note:SetPoint("TOPLEFT", 14, -12); note:SetText("One press is one step, and the first spell leads it.")
    for i = 1, PER do
        local r = Ronin.CF("Frame", nil, p); r:SetSize(492, 37); r:SetPoint("TOPLEFT", 14, -34 - (i - 1) * 38)
        local l = r:CreateTexture(nil, "ARTWORK"); l:SetColorTexture(0.20, 0.29, 0.50, 0.55); l:SetHeight(1); l:SetPoint("TOPLEFT", 0, 0); l:SetPoint("TOPRIGHT", 0, 0)
        r.no = r:CreateFontString(nil, "OVERLAY", mid); r.no:SetPoint("LEFT", 2, 0); r.no:SetTextColor(0.94, 0.73, 0.36)
        r.a = r:CreateFontString(nil, "OVERLAY", mid); r.pics = {}; for q = 1, 4 do local c = Ronin.Pic(r, 28); c:SetPoint("LEFT", 28 + (q - 1) * 31, 0); c:Hide(); r.pics[q] = c end
        r.b = r:CreateFontString(nil, "OVERLAY", txt); r.b:SetPoint("LEFT", r.a, "RIGHT", 10, 0); r.b:SetPoint("RIGHT", r, "RIGHT", -34, 0); r.b:SetJustifyH("LEFT"); r.b:SetWordWrap(false)
        r.n = r:CreateFontString(nil, "OVERLAY", small); r.n:SetPoint("RIGHT", -4, 0); page.rows[i] = r
    end
    page.none = p:CreateFontString(nil, "OVERLAY", txt); page.none:SetPoint("TOPLEFT", 14, -48); page.none:SetWidth(490); page.none:SetJustifyH("LEFT"); page.none:SetText("Nothing to play here on your level yet. It begins by itself with your next spells.")
    page.foot = box:CreateFontString(nil, "OVERLAY", small); page.foot:SetWidth(400); page.foot:SetJustifyH("LEFT")
    local nx = K.MakeButton(box, "More steps", 104, 30, false); nx.label:SetFontObject(small); page.more = nx
    nx:SetScript("OnClick", function() page.from = page.from + PER; if page.from > page.total then page.from = 1 end; page.Refresh() end)
    p:EnableMouseWheel(true); p:SetScript("OnMouseWheel", function(_, d) page.from = math.max(1, math.min(page.from + (d > 0 and -1 or 1), page.total - PER + 1)); page.Refresh() end)
    -- right: a code of a friend
    local q = Ronin.CF("Frame", nil, box, "BackdropTemplate"); q:SetSize(520, 150); q:SetBackdrop(EDGE); q:SetBackdropColor(unpack(C.row)); q:SetBackdropBorderColor(unpack(C.edge)); page.give = q
    local function Line(font, y, t) local f = q:CreateFontString(nil, "OVERLAY", font); f:SetPoint("TOPLEFT", 16, y); f:SetWidth(488); f:SetJustifyH("LEFT"); f:SetText(t); return f end
    Line(mid, -14, "Paste the Kata code of a friend"); page.why = Line(small, -112, "")
    local e = Ronin.CF("EditBox", nil, q, "BackdropTemplate"); e:SetSize(376, 36); e:SetPoint("TOPLEFT", 16, -44); e:SetAutoFocus(false); e:SetFontObject(txt); e:SetTextInsets(10, 10, 0, 0); e:SetBackdrop(EDGE); e:SetBackdropColor(0.04, 0.07, 0.16, 1); e:SetBackdropBorderColor(unpack(C.edge)); e:SetScript("OnEscapePressed", function() e:ClearFocus() end); page.friend = e
    local take = K.MakeButton(q, "Take it", 104, 36, true); take:SetPoint("LEFT", e, "RIGHT", 8, 0); page.take = take
    local function Give() local k, why = KT.Import(e:GetText()); if k then e:SetText("") end; e:ClearFocus(); Took(k, why) end; take:SetScript("OnClick", Give); e:SetScript("OnEnterPressed", Give)
    local bench = Ronin.BuildBench(box, page); page.bench = bench

    function page.Refresh()
        local plan = Ronin.HomePlan(); local rows = Ronin.Play.Rows(plan); local keys, own = Ronin.Play.Keys(), nil
        page.sub:SetText(#rows > 0 and plan.state == "ok" and (Ronin.ClassColour(plan) .. (plan.hero and ", " .. plan.hero or "") .. (plan.retail and ", " .. Ronin.Play.Place() or "")) or "Choose on the first page what you play.")
        local first = (plan.rows[1] or {}).key; if page.own ~= first then local k = page.now and page.now.kata; page.own, page.from = first, 1; page.which = 1; if k then page.want = k end end
        if page.want then for i, r in ipairs(rows) do if r.kata == page.want then page.which = i end end; page.want = nil end
        if page.which > #rows then page.which = 1 end
        local top, y = bar.Refresh(plan) and -150 or -98, nil; y = top; local cur, mine = rows[page.which], 0; page.now = cur
        page.headA:ClearAllPoints(); page.headA:SetPoint("TOPLEFT", 2, y); page.headA:SetShown(#rows > 0 and rows[1].kata == nil); if page.headA:IsShown() then y = y - 20 end
        local headed = false; local function Yours() if headed then return end; headed = true; y = y - (y == top and 0 or 8); page.headB:ClearAllPoints(); page.headB:SetPoint("TOPLEFT", 2, y); y = y - 20 end
        for i, b in ipairs(page.tabs) do
            local r = rows[i]; b:SetShown(r ~= nil)
            if r then
                if r.kata then Yours(); mine = mine + 1 end; b.on = i == page.which and not page.paste; b:ClearAllPoints(); b:SetPoint("TOPLEFT", 0, y); y = y - 43; b.label:SetText(r.label); b.keyt:SetText(keys[r.id] and Ronin.NiceKey(keys[r.id]) or "no key yet"); b.pic:SetTexture(K.MEDIA .. "N_" .. r.kind .. ".tga")
                b:SetBackdropColor(unpack(b.on and { 0.10, 0.19, 0.38, 1 } or C.row)); b:SetBackdropBorderColor(unpack(b.on and C.gold or C.edge)); if b.on then b.label:SetTextColor(0.94, 0.73, 0.36) else b.label:SetTextColor(0.93, 0.93, 0.98) end
            end
        end
        local free = mine < KT.MAX and plan.state ~= "choose"; if free then Yours() end; page.headB:SetShown(headed); nw:SetShown(free); pc:SetShown(free); if not free then page.paste = nil end; nw:ClearAllPoints(); nw:SetPoint("TOPLEFT", 0, y - 1); pc:ClearAllPoints(); pc:SetPoint("TOPLEFT", 0, y - 42)
        own = cur and cur.kata and not page.paste and cur.kata or nil; local view = cur ~= nil and not own and not page.paste
        q:SetShown(page.paste and true or false); q:ClearAllPoints(); q:SetPoint("TOPLEFT", 200, top); page.why:SetText(page.no and "|cffff7a6b" .. page.no .. "|r" or "Ronin takes only spells, items and targets. A code with anything else is refused.")
        -- your own Kata has the whole page for itself
        bench:SetShown(own ~= nil); if own then bar:Hide(); page.headA:Hide(); page.headB:Hide(); nw:Hide(); pc:Hide(); for _, b in ipairs(page.tabs) do b:Hide() end; bench.Place(own); bench.Refresh() end
        local list, presses = {}, 0; if view then list, presses = Ronin.KataRow(cur.key) end
        page.total = #list; p:SetShown(view); p:ClearAllPoints(); p:SetPoint("TOPLEFT", 200, top); page.none:SetShown(#list == 0); note:SetShown(#list > 0); nx:SetShown(view and #list > PER); nx:ClearAllPoints(); nx:SetPoint("TOPRIGHT", p, "BOTTOMRIGHT", 0, -8); page.foot:ClearAllPoints(); page.foot:SetPoint("TOPLEFT", p, "BOTTOMLEFT", 2, -12)
        for i, r in ipairs(page.rows) do
            local s = list[page.from + i - 1]; r:SetShown(s ~= nil)
            if s then
                r.no:SetText(tostring(page.from + i - 1)); for z, c in ipairs(r.pics) do c.Show_(s.ids[z]) end; r.a:ClearAllPoints(); r.a:SetPoint("LEFT", 36 + math.min(#s.ids, 4) * 31, 0); r.a:SetText(s.names[1] or "-"); r.b:SetText(#s.names > 1 and "then " .. table.concat(s.names, ", ", 2) or ""); r.n:SetText(s.n > 1 and "x" .. s.n or "")
            end
        end
        page.foot:SetText(#list > 0 and (#list .. (#list == 1 and " step, " or " steps, ") .. presses .. " presses in one round. Then it starts again.") or "")
    end
    page:Hide(); return page
end
