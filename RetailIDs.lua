-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- Ronin 4.5.1: Retail macros in EVERY client language.
-- GSE translates only between the client's own language and spell IDs: an English spell NAME cannot be read by a
-- Chinese, German, Russian... client. So, like WoW: Forever, every Retail spell goes to GSE as its spell ID and GSE
-- shows and casts it in the player's language. On an English client nothing changes: GSE already stored IDs after
-- an import of English names. The map is game data (tools/retail_ids.py -> talents/retail_ids.json).
local _, Ronin = ...

-- spell names with a comma come first (the comma also separates castsequence spells)
local COMMA = {
    ["Invoke Niuzao, the Black Ox"] = true, ["Invoke Xuen, the White Tiger"] = true,
    ["Invoke Chi-Ji, the Red Crane"] = true, ["Invoke Yu'lon, the Jade Serpent"] = true,
}

local DONE = setmetatable({}, { __mode = "k" })   -- converted once (kept out of the sequence: GSE stores the table)

local function Esc(s) return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end

-- one token between , ; and the brackets: keep the spaces, "reset=..." and "!" around the name
local function Token(tok, map)
    local lead, body, trail = tok:match("^(%s*)(.-)(%s*)$")
    local reset, rest = body:match("^(reset=%S+%s+)(.*)$")
    if reset then body = rest else reset = "" end
    local bang, name = body:match("^(!?)(.*)$")
    local id = map[name]
    if id and name ~= "" then return lead .. reset .. bang .. id .. trail end
    return tok
end

-- one macro line: only /cast, /castsequence and /use lines; bracket contents stay as they are
local function Line(line, map)
    local cmd, rest = line:match("^(%s*/cast%S*%s+)(.*)$")
    if not cmd then cmd, rest = line:match("^(%s*/use%s+)(.*)$") end
    if not cmd then return line end
    for name in pairs(COMMA) do
        if rest:find(name, 1, true) and map[name] then rest = rest:gsub(Esc(name), tostring(map[name])) end
    end
    local out, tok, depth = {}, {}, 0
    for i = 1, #rest do
        local c = rest:sub(i, i)
        if depth > 0 then
            out[#out + 1] = c
            if c == "]" then depth = depth - 1 end
        elseif c == "[" then
            out[#out + 1] = Token(table.concat(tok), map); tok = {}
            out[#out + 1] = c; depth = 1
        elseif c == "," or c == ";" then
            out[#out + 1] = Token(table.concat(tok), map); tok = {}
            out[#out + 1] = c
        else
            tok[#tok + 1] = c
        end
    end
    out[#out + 1] = Token(table.concat(tok), map)
    return cmd .. table.concat(out)
end

function Ronin.MacroToIDs(text, map)
    map = map or Ronin.RETAIL_IDS
    if type(text) ~= "string" or type(map) ~= "table" then return text end
    local lines = {}
    for line in (text .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = Line(line, map) end
    return table.concat(lines, "\n")
end

local function Walk(actions, map)
    if type(actions) ~= "table" then return 0 end
    local n = 0
    for _, a in pairs(actions) do
        if type(a) == "table" then
            if type(a.macro) == "string" then
                local t = Ronin.MacroToIDs(a.macro, map)
                if t ~= a.macro then a.macro = t; n = n + 1 end
            end
            n = n + Walk(a, map)
        end
    end
    return n
end

-- every Retail sequence (not RoninF...): spell names -> IDs, once; returns how many steps changed
function Ronin.RetailToIDs(seqs)
    if type(seqs) ~= "table" or type(Ronin.RETAIL_IDS) ~= "table" then return 0 end
    local n = 0
    for key, seq in pairs(seqs) do
        if type(key) == "string" and not key:find("^RoninF") and type(seq) == "table" and not DONE[seq] then
            for _, v in pairs(seq.Versions or {}) do
                if type(v) == "table" then n = n + Walk(v.Actions, Ronin.RETAIL_IDS) end
            end
            DONE[seq] = true
        end
    end
    return n
end

Ronin.RETAIL_IDS = {
    ["Adrenaline Rush"] = 13750,
    ["Agony"] = 980,
    ["Aimed Shot"] = 19434,
    ["Ancestral Swiftness"] = 448861,
    ["Anti-Magic Shell"] = 48707,
    ["Arcane Barrage"] = 44425,
    ["Arcane Blast"] = 30451,
    ["Arcane Explosion"] = 1449,
    ["Arcane Missiles"] = 5143,
    ["Arcane Orb"] = 153626,
    ["Arcane Shot"] = 185358,
    ["Arcane Surge"] = 365350,
    ["Ardent Defender"] = 31850,
    ["Army of the Dead"] = 42650,
    ["Ascendance"] = 114050,
    ["Asphyxiate"] = 221562,
    ["Astral Shift"] = 108271,
    ["Avatar"] = 107574,
    ["Avenger's Shield"] = 31935,
    ["Avenging Wrath"] = 384376,
    ["Backstab"] = 53,
    ["Barbed Shot"] = 217200,
    ["Barkskin"] = 22812,
    ["Bear Form"] = 5487,
    ["Berserk"] = 343223,
    ["Bestial Wrath"] = 19574,
    ["Between the Eyes"] = 315341,
    ["Binding Shot"] = 109248,
    ["Black Arrow"] = 466932,
    ["Black Powder"] = 319175,
    ["Blackout Kick"] = 100784,
    ["Blade Dance"] = 188499,
    ["Blade Flurry"] = 13877,
    ["Blade Rush"] = 271877,
    ["Blade of Justice"] = 184575,
    ["Bladestorm"] = 227847,
    ["Blazing Barrier"] = 235313,
    ["Blessed Hammer"] = 204019,
    ["Blizzard"] = 190356,
    ["Blood Boil"] = 50842,
    ["Bloodthirst"] = 23881,
    ["Blur"] = 198589,
    ["Boomstick"] = 1261193,
    ["Breath of Fire"] = 115181,
    ["Breath of Sindragosa"] = 1249658,
    ["Call Dreadstalkers"] = 104316,
    ["Call Pet 1"] = 883,
    ["Capacitor Totem"] = 192058,
    ["Cat Form"] = 768,
    ["Cataclysm"] = 152108,
    ["Celestial Alignment"] = 395022,
    ["Celestial Brew"] = 322507,
    ["Celestial Conduit"] = 443028,
    ["Celestial Infusion"] = 1241059,
    ["Chain Heal"] = 1064,
    ["Chain Lightning"] = 188443,
    ["Chaos Bolt"] = 116858,
    ["Chaos Nova"] = 179057,
    ["Chaos Strike"] = 344862,
    ["Chi Burst"] = 123986,
    ["Chomp"] = 1244258,
    ["Cleave"] = 845,
    ["Cobra Shot"] = 193455,
    ["Collapsing Star"] = 1221167,
    ["Colossus Smash"] = 167105,
    ["Combustion"] = 190319,
    ["Comet Storm"] = 1247777,
    ["Conflagrate"] = 17962,
    ["Consecration"] = 26573,
    ["Consume"] = 473662,
    ["Convoke the Spirits"] = 391528,
    ["Corruption"] = 172,
    ["Crash Lightning"] = 187874,
    ["Crimson Tempest"] = 1247227,
    ["Crimson Vial"] = 185311,
    ["Crusader Strike"] = 35395,
    ["Cull"] = 1245453,
    ["Dancing Rune Weapon"] = 49028,
    ["Dark Harvest"] = 1257052,
    ["Dark Transformation"] = 325554,
    ["Death Coil"] = 47541,
    ["Death Strike"] = 49998,
    ["Death and Decay"] = 43265,
    ["Deathmark"] = 360194,
    ["Demolish"] = 436358,
    ["Demon Spikes"] = 203720,
    ["Demon's Bite"] = 344859,
    ["Demonbolt"] = 264178,
    ["Demoralizing Shout"] = 1160,
    ["Devastate"] = 20243,
    ["Die by the Sword"] = 118038,
    ["Dispatch"] = 2098,
    ["Disrupt"] = 183752,
    ["Divine Protection"] = 498,
    ["Divine Storm"] = 53385,
    ["Divine Toll"] = 375576,
    ["Dominion of Argus"] = 1276163,
    ["Doom Winds"] = 384352,
    ["Drain Life"] = 234153,
    ["Drain Soul"] = 388667,
    ["Earth Shock"] = 8042,
    ["Earthquake"] = 462620,
    ["Efflorescence"] = 145205,
    ["Elemental Blast"] = 117014,
    ["Empower Rune Weapon"] = 47568,
    ["Enraged Regeneration"] = 184364,
    ["Enveloping Mist"] = 124682,
    ["Envenom"] = 32645,
    ["Epidemic"] = 207317,
    ["Eradicate"] = 1226033,
    ["Essence Break"] = 258860,
    ["Eternal Flame"] = 156322,
    ["Evasion"] = 5277,
    ["Eviscerate"] = 196819,
    ["Execute"] = 163201,
    ["Execution Sentence"] = 343527,
    ["Exhilaration"] = 109304,
    ["Exploding Keg"] = 325153,
    ["Explosive Shot"] = 212431,
    ["Eye Beam"] = 198013,
    ["Fan of Knives"] = 51723,
    ["Fel Devastation"] = 320639,
    ["Felblade"] = 232893,
    ["Feral Frenzy"] = 274837,
    ["Ferocious Bite"] = 22568,
    ["Festering Scythe"] = 455397,
    ["Festering Strike"] = 85948,
    ["Fiery Brand"] = 320962,
    ["Final Verdict"] = 383328,
    ["Fire Blast"] = 319836,
    ["Fire Elemental"] = 188592,
    ["Fireball"] = 133,
    ["Fists of Fury"] = 113656,
    ["Flame Shock"] = 470411,
    ["Flamestrike"] = 2120,
    ["Flash of Light"] = 19750,
    ["Flurry"] = 382888,
    ["Force of Nature"] = 205636,
    ["Fortifying Brew"] = 388917,
    ["Fracture"] = 263642,
    ["Frantic Frenzy"] = 1243807,
    ["Frenzied Regeneration"] = 22842,
    ["Frost Nova"] = 122,
    ["Frost Strike"] = 49143,
    ["Frostbolt"] = 116,
    ["Frostfire Bolt"] = 431044,
    ["Frostscythe"] = 207230,
    ["Frostwyrm's Fury"] = 279302,
    ["Frozen Orb"] = 84714,
    ["Fury of Elune"] = 202770,
    ["Garrote"] = 703,
    ["Glacial Advance"] = 194913,
    ["Glacial Spike"] = 199786,
    ["Goremaw's Bite"] = 426591,
    ["Grimoire: Fel Ravager"] = 1276467,
    ["Grimoire: Imp Lord"] = 1276452,
    ["Hammer of Justice"] = 853,
    ["Hammer of Light"] = 427441,
    ["Hammer of Wrath"] = 1241288,
    ["Hammer of the Righteous"] = 53595,
    ["Hand of Gul'dan"] = 1250273,
    ["Haunt"] = 48181,
    ["Healing Rain"] = 73920,
    ["Healing Stream Totem"] = 392915,
    ["Healing Surge"] = 8004,
    ["Healing Wave"] = 77472,
    ["Heart Strike"] = 206930,
    ["Heart of the Wild"] = 1261867,
    ["Heroic Strike"] = 1269383,
    ["Holy Armaments"] = 1289728,
    ["Holy Bulwark"] = 432459,
    ["Holy Light"] = 82326,
    ["Holy Shock"] = 289941,
    ["Howling Blast"] = 49184,
    ["Hungering Slash"] = 1239519,
    ["Hunter's Mark"] = 257284,
    ["Ice Barrier"] = 11426,
    ["Ice Lance"] = 30455,
    ["Ignore Pain"] = 1277297,
    ["Immolate"] = 348,
    ["Immolation Aura"] = 258920,
    ["Impending Victory"] = 202168,
    ["Implosion"] = 196277,
    ["Incarnation: Avatar of Ashamane"] = 102543,
    ["Incarnation: Chosen of Elune"] = 394013,
    ["Incinerate"] = 29722,
    ["Intimidation"] = 19577,
    ["Invoke Chi-Ji, the Red Crane"] = 325197,
    ["Invoke Niuzao, the Black Ox"] = 132578,
    ["Invoke Xuen, the White Tiger"] = 123904,
    ["Invoke Yu'lon, the Jade Serpent"] = 322118,
    ["Ironfur"] = 192081,
    ["Judgment"] = 20271,
    ["Keep It Rolling"] = 381989,
    ["Keg Smash"] = 121253,
    ["Kidney Shot"] = 408,
    ["Kill Command"] = 259489,
    ["Kill Shot"] = 53351,
    ["Killing Spree"] = 51690,
    ["Kingsbane"] = 385627,
    ["Lava Burst"] = 51505,
    ["Lava Lash"] = 60103,
    ["Leg Sweep"] = 119381,
    ["Lifebloom"] = 33763,
    ["Light of Dawn"] = 85222,
    ["Lightning Bolt"] = 188196,
    ["Lunar Beam"] = 204066,
    ["Lunar Eclipse"] = 1233272,
    ["Malefic Grasp"] = 1261149,
    ["Malevolence"] = 430014,
    ["Mana Tea"] = 115869,
    ["Mangle"] = 33917,
    ["Marrowrend"] = 195182,
    ["Maul"] = 6807,
    ["Metamorphosis"] = 191427,
    ["Meteor"] = 153561,
    ["Mighty Bash"] = 5211,
    ["Mirror Image"] = 55342,
    ["Moonfire"] = 8921,
    ["Moonkin Form"] = 24858,
    ["Moonlight Chakram"] = 1264902,
    ["Mortal Coil"] = 6789,
    ["Mortal Strike"] = 12294,
    ["Multi-Shot"] = 257620,
    ["Mutilate"] = 1329,
    ["Nature's Swiftness"] = 378081,
    ["Necrotic Coil"] = 1242172,
    ["Obliterate"] = 49020,
    ["Odyn's Fury"] = 385059,
    ["Outbreak"] = 77575,
    ["Overpower"] = 7384,
    ["Pierce the Veil"] = 1245483,
    ["Pillar of Frost"] = 51271,
    ["Pistol Shot"] = 185763,
    ["Power Siphon"] = 264130,
    ["Predator's Wake"] = 1259431,
    ["Preparation"] = 1277933,
    ["Primal Wrath"] = 285381,
    ["Primordial Storm"] = 1218047,
    ["Prismatic Barrier"] = 235450,
    ["Prismatic Bolt"] = 1295923,
    ["Purifying Brew"] = 119582,
    ["Putrefy"] = 1247378,
    ["Pyroblast"] = 11366,
    ["Raging Blow"] = 85288,
    ["Rain of Fire"] = 5740,
    ["Raise Dead"] = 46584,
    ["Rake"] = 1822,
    ["Rallying Cry"] = 97462,
    ["Rampage"] = 184367,
    ["Rapid Fire"] = 257044,
    ["Raptor Strike"] = 186270,
    ["Raptor Swipe"] = 1259003,
    ["Ravage"] = 441583,
    ["Ravager"] = 228920,
    ["Ray of Frost"] = 205021,
    ["Raze"] = 400254,
    ["Reap"] = 1226019,
    ["Reaper's Mark"] = 439843,
    ["Reaper's Toll"] = 1245470,
    ["Reaver's Glaive"] = 442294,
    ["Recklessness"] = 1719,
    ["Red Moon"] = 1252871,
    ["Regrowth"] = 8936,
    ["Rejuvenation"] = 774,
    ["Remorseless Winter"] = 196770,
    ["Rend"] = 772,
    ["Renewing Mist"] = 115151,
    ["Revenge"] = 6572,
    ["Revive Pet"] = 982,
    ["Rip"] = 1079,
    ["Riptide"] = 61295,
    ["Rising Sun Kick"] = 107428,
    ["Roll the Bones"] = 1214909,
    ["Ruination"] = 428522,
    ["Rupture"] = 1943,
    ["Rushing Wind Kick"] = 467307,
    ["Sacred Weapon"] = 432472,
    ["Scorch"] = 2948,
    ["Scourge Strike"] = 55090,
    ["Secret Technique"] = 280719,
    ["Seed of Corruption"] = 27243,
    ["Shadow Blades"] = 121471,
    ["Shadow Bolt"] = 686,
    ["Shadow Dance"] = 185313,
    ["Shadowburn"] = 17877,
    ["Shadowfury"] = 30283,
    ["Shadowstrike"] = 185438,
    ["Sheilun's Gift"] = 399491,
    ["Shield Block"] = 2565,
    ["Shield Charge"] = 385952,
    ["Shield Slam"] = 23922,
    ["Shield Wall"] = 871,
    ["Shield of Vengeance"] = 1261562,
    ["Shield of the Righteous"] = 53600,
    ["Shiv"] = 5938,
    ["Shockwave"] = 46968,
    ["Shred"] = 5221,
    ["Shuriken Storm"] = 197835,
    ["Sigil of Flame"] = 204596,
    ["Sigil of Misery"] = 207684,
    ["Sigil of Spite"] = 390163,
    ["Sinister Strike"] = 1752,
    ["Slam"] = 1464,
    ["Solar Eclipse"] = 1233346,
    ["Soul Carver"] = 207407,
    ["Soul Cleave"] = 228477,
    ["Soul Fire"] = 6353,
    ["Soul Immolation"] = 1241937,
    ["Soul Reaper"] = 343294,
    ["Spinning Crane Kick"] = 101546,
    ["Spirit Bomb"] = 247454,
    ["Starfall"] = 191034,
    ["Starfire"] = 194153,
    ["Starsurge"] = 197626,
    ["Steady Shot"] = 56641,
    ["Storm Bolt"] = 107570,
    ["Stormkeeper"] = 191634,
    ["Stormstrike"] = 17364,
    ["Strike of the Windlord"] = 392983,
    ["Summon Darkglare"] = 205180,
    ["Summon Demonic Tyrant"] = 265187,
    ["Summon Felguard"] = 30146,
    ["Summon Felhunter"] = 691,
    ["Summon Gargoyle"] = 1242147,
    ["Summon Imp"] = 688,
    ["Summon Infernal"] = 1122,
    ["Summon Vilefiend"] = 1251778,
    ["Sundering"] = 197214,
    ["Sunfire"] = 93402,
    ["Surging Totem"] = 455630,
    ["Survival of the Fittest"] = 264735,
    ["Sweeping Strikes"] = 260708,
    ["Swiftmend"] = 18562,
    ["Swipe"] = 213764,
    ["Takedown"] = 1250646,
    ["Templar Slash"] = 406647,
    ["Templar Strike"] = 407480,
    ["The Hunt"] = 370965,
    ["Thistle Tea"] = 469779,
    ["Thrash"] = 77758,
    ["Throw Glaive"] = 185123,
    ["Thunder Blast"] = 435607,
    ["Thunder Clap"] = 6343,
    ["Thunder Focus Tea"] = 116680,
    ["Tiger Palm"] = 100780,
    ["Tiger's Fury"] = 5217,
    ["Touch of Death"] = 322109,
    ["Touch of Karma"] = 122470,
    ["Touch of the Magi"] = 321507,
    ["Trueshot"] = 288613,
    ["Unending Resolve"] = 104773,
    ["Unleash Life"] = 73685,
    ["Unstable Affliction"] = 1259790,
    ["Vampiric Blood"] = 55233,
    ["Vampiric Strike"] = 433901,
    ["Vivify"] = 116670,
    ["Void Metamorphosis"] = 1217605,
    ["Void Ray"] = 473728,
    ["Voidblade"] = 1245412,
    ["Volley"] = 260243,
    ["Voltaic Blaze"] = 470057,
    ["Wailing Arrow"] = 354831,
    ["Wake of Ashes"] = 255937,
    ["Warbreaker"] = 209577,
    ["Whirling Dragon Punch"] = 152175,
    ["Whirlwind"] = 1680,
    ["Wild Growth"] = 48438,
    ["Wild Thrash"] = 1264359,
    ["Wildfire Bomb"] = 259495,
    ["Wither"] = 445465,
    ["Word of Glory"] = 85673,
    ["Wrath"] = 5176,
    ["Zenith"] = 1249625,
    ["Zenith Stomp"] = 1272694,
}
