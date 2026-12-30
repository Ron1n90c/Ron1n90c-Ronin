-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
--[[
    Ronin - one add-on for both worlds (Retail + WoW: Forever)
    Ronin - GSE SUITE: Tank, DPS and Heal macros for GSE. Type /ronin to open the installer.
    Welcome screen -> pick Retail or Forever -> installer -> thank-you panel.
    Resizable: drag the bottom-right corner.
]]

local addonName, Ronin = ...

-- WoW loads SavedVariables AFTER this file runs, so DB is bound to RoninDB on ADDON_LOADED.
local DB = {}
do
    local f = Ronin.CF("Frame")
    f:RegisterEvent("ADDON_LOADED")
    f:SetScript("OnEvent", function(self, event, name)
        if name ~= addonName then return end
        if type(RoninDB) ~= "table" then RoninDB = {} end
        for k, v in pairs(DB) do
            if k == "imported" and type(RoninDB.imported) == "table" then
                for kk, vv in pairs(v) do RoninDB.imported[kk] = vv end
            elseif RoninDB[k] == nil then
                RoninDB[k] = v
            end
        end
        DB = RoninDB
        if Ronin.Skins then Ronin.Skins.Apply(DB.skin or "ronin") end
        self:UnregisterEvent("ADDON_LOADED")
    end)
end

local ADDON_VERSION = "5.7.2"
local MEDIA = "Interface\\AddOns\\Ronin\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8x8"

-- 4.4.3 Ronin style = the official logo (same as ron1n.cc): royal navy panels, light blue accent, warm gold, soft green / red.
local ACCENT = "|cff45b1ff"
local GOLD   = "|cfff0bb5c"
local GREEN  = "|cff62dc8c"
local RED    = "|cffff7a6b"
local DIM    = "|cff9fb0cc"
local VIOLET = "|cff9a7cf6"
local WHITE_T = "|cffece9f6"

-- Ronin fonts: Poppins (SIL Open Font License, Media\Fonts\OFL.txt) for Latin-script clients; Russian, Chinese and
-- Korean clients keep the game font (Poppins has no glyphs for them).
local FONT_DIR = MEDIA .. "Fonts\\"
local LATIN = { enUS = true, enGB = true, deDE = true, frFR = true, esES = true, esMX = true, itIT = true, ptBR = true, ptPT = true }
local USE_RONIN_FONT = LATIN[(type(GetLocale) == "function" and GetLocale()) or "enUS"] and true or false
local GAME_FONT = type(STANDARD_TEXT_FONT) == "string" and STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local F_BOLD = USE_RONIN_FONT and (FONT_DIR .. "Poppins-Bold.ttf") or GAME_FONT
local F_MED  = USE_RONIN_FONT and (FONT_DIR .. "Poppins-Medium.ttf") or GAME_FONT
local function RoninFont(name, file, size, r, g, b)
    if type(CreateFont) ~= "function" then return "GameFontNormal" end
    local fo = Ronin.SkinFont(_G[name] or CreateFont(name))
    fo:SetFont(file, size, "")
    if r then fo:SetTextColor(r, g, b) end
    return name
end
local FONT_TITLE   = RoninFont("RoninFontTitle", F_BOLD, 15, 0.94, 0.73, 0.36)
local FONT_NORMAL  = RoninFont("RoninFontNormal", F_MED, USE_RONIN_FONT and 11 or 12, 0.94, 0.73, 0.36)
local FONT_TEXT    = RoninFont("RoninFontText", F_MED, USE_RONIN_FONT and 11 or 12, 0.93, 0.91, 0.96)
local FONT_SMALL   = RoninFont("RoninFontSmall", F_MED, 10, 0.94, 0.73, 0.36)
local FONT_SMALLTX = RoninFont("RoninFontSmallText", F_MED, 10, 0.93, 0.91, 0.96)
local FONT_EDIT    = RoninFont("RoninFontEdit", F_MED, 12, 1, 1, 1)
local function IconTex(name, size) return "|T" .. MEDIA .. name .. ".tga:" .. (size or 16) .. "|t " end
-- a short coloured bar in front of a log line (texture escape with vertex colour)
local LOG_BAR = "|T" .. WHITE .. ":14:3:0:0:8:8:0:8:0:8:255:122:107|t  "

local C = {
    bg     = { 0.027, 0.043, 0.094, 0.985 },
    row    = { 0.059, 0.090, 0.188, 0.95 },
    gold   = { 0.94, 0.73, 0.36, 1 },
    cyanDim= { 0.16, 0.42, 0.70, 0.60 },
    edge   = { 0.20, 0.29, 0.50, 1 },
}

local LINKS = {
    { "CurseForge", "https://www.curseforge.com/wow/addons/ronin" },
    { "Website", "https://ron1n.cc" },
}

local THANKS = "|cfff0bb5cHi, I'm Ron1n. Thank you for playing Ronin!|r\n"
    .. "Ronin started with one tank who wanted to give his best in every fight. Then I thought: why keep this to myself? "
    .. "So I shared it, step by step: tanks, DPS, healers. It all came from one wish: to help.\n\n"
    .. "|cfff0bb5cPowered by Rust.|r\n"
    .. "Ronin has its own simulator. Every macro plays thousands of fights before it reaches you, with real "
    .. "cooldowns, rage, energy and mana, so it feels smooth and natural when you press it.\n"
    .. "Mechanics and positioning stay yours, and that is where you shine.\n\n"
    .. "|cfff0bb5cAlways free, for everyone.|r\n"
    .. "No paywall, no locked macros. If Ronin helps you, share it with your friends.\n\n"
    .. "|cff45b1ffP.S.|r In real life I work as a nurse in a hospital operating room. Helping people is simply part of who I am."

local KEYS_RETAIL = "|cff45b1ffYour keys (Retail)|r\n"
    .. "|cfff0bb5cShift|r  heal / self-sustain\n"
    .. "|cfff0bb5cCtrl|r  interrupt (healers: dispel)\n"
    .. "|cfff0bb5cAlt|r  crowd control\n"
    .. "DPS: every spec also has a separate AoE macro. Heal: one Heal macro and one Damage macro.\n"
    .. "Versions: Mythic+ = cooldowns at the pull, Raid = keeps your target (Heal: big cooldowns are yours), Delve = solo + one defensive.\n"
    .. "Heal: hover a frame and hold the key, it heals the friend under your mouse, otherwise you. Emergency cooldowns stay in your hands.\n"
    .. "The macros are made for max level.\n\n"
    .. "Hold the button: the Priority list picks the spell."
local KEYS_FOREVER = "|cff45b1ffYour keys (WoW: Forever)|r\n"
    .. "|cfff0bb5cShift|r  heal (Rogue: opener from Stealth)\n"
    .. "|cfff0bb5cCtrl|r  interrupt (Paladin: Hammer of Justice, Warrior: Shield Bash / Pummel, Bear: Bash, Rogue: Kick)\n"
    .. "|cfff0bb5cAlt|r  class extra (Consecration, Swipe for packs, totems, Concussion Blow, Rain of Fire, Frost Nova, Rogue: Evasion)\n"
    .. "|cfff0bb5cTrinkets|r  damage macros use your lower trinket from level 40. The upper slot is yours: Insignia there.\n"
    .. "|cfff0bb5cPvP|r  its own macro for every damage spec: bind it to a third key, for battlegrounds and duels.\n"
    .. "Tank and DPS for every class, Heal for Paladin, Druid, Shaman and Priest (hover a frame and hold the key, it heals the friend under your mouse, otherwise you). "
    .. "Every macro plays |cfff0bb5cAll levels (auto)|r: GSE switches to the steps of your level by itself, out of combat "
    .. "(level 10 and 40, new stances and forms). One version, from level 1 to 60."
local BLESS = "|cfff0bb5cFrom one tank to another:|r\nmay Azeroth watch over you, may your cooldowns be ready\nand may every pull end with the whole group standing.\n\n"
local THANKS_BY = {
    retail  = BLESS .. KEYS_RETAIL,
    forever = BLESS .. KEYS_FOREVER,
}

local function Print(msg)
    print(ACCENT .. "[Ronin]|r " .. tostring(msg))
end

local function IsRetailClient()
    if WOW_PROJECT_ID and WOW_PROJECT_MAINLINE then
        return WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
    end
    return (tonumber((select(4, GetBuildInfo()))) or 0) >= 100000
end

-- ---------------------------------------------------------------------------
-- The two packs
-- ---------------------------------------------------------------------------

local PACKS = {
    retail = {
        key = "retail", world = "retail", name = "Retail", version = "7.19.1",
        sub = "Midnight 12.0",
        seqs = Ronin.RetailSequences or {},
        regkey = "RoninRetail",
        art = "W",
        groups = {
            { name = "Protection Warrior", color = "|cffc69b6d", sub = "Mountain Thane  |  Colossus", seqs = { "RoninWarrior_Thane", "RoninWarrior_Colossus" }, specID = 73 },
            { name = "Protection Paladin", color = "|cfff48cba", sub = "Lightsmith  |  Templar", seqs = { "RoninPaladin_Lightsmith", "RoninPaladin_Templar" }, specID = 66 },
            { name = "Guardian Druid", color = "|cffff7c0a", sub = "Elune's Chosen  |  Druid of the Claw", seqs = { "RoninDruid_Elune", "RoninDruid_Claw" }, specID = 104 },
            { name = "Brewmaster Monk", color = "|cff00ff98", sub = "Master of Harmony  |  Shado-Pan", seqs = { "RoninBrewmaster_Harmony", "RoninBrewmaster_ShadoPan" }, specID = 268 },
            { name = "Vengeance Demon Hunter", color = "|cffa330c9", sub = "Aldrachi Reaver  |  Annihilator", seqs = { "RoninDH_Vengeance_Aldrachi", "RoninDH_Vengeance_Annihil" }, specID = 581 },
            { name = "Blood Death Knight", color = "|cffc41e3a", sub = "Deathbringer  |  San'layn", seqs = { "RoninDK_Blood_Deathbringer", "RoninDK_Blood_Sanlayn" }, specID = 250 },
        },
    },
    forever = {
        key = "forever", world = "forever", name = "Forever", version = "5.6.1",
        sub = "WoW: Forever",
        seqs = Ronin.ForeverSequences or {},
        regkey = "RoninForever",
        art = "infinity",
        groups = {
            { name = "Protection Warrior", color = "|cffc69b6d", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninForever_Warrior", "RoninForever_Warrior_AoE" }, icon = "Interface\\Icons\\Ability_Warrior_DefensiveStance" },
            { name = "Protection Paladin", color = "|cfff48cba", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninForever_Paladin", "RoninForever_Paladin_AoE" }, icon = "Interface\\Icons\\Spell_Holy_DevotionAura" },
            { name = "Feral Druid (Bear)", color = "|cffff7c0a", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninForever_Druid", "RoninForever_Druid_AoE" }, icon = "Interface\\Icons\\Ability_Racial_BearForm" },
        },
    },
}

local SUBPACKS = {}
local function SubPack(base, role, label, seqs, groups)
    local sp = {
        key = base.key .. "_" .. role, world = base.key,
        name = base.name .. " " .. label, sub = label .. " macros",
        version = base.version, seqs = seqs or {}, regkey = base.regkey .. "_" .. role,
        art = base.art, groups = groups,
    }
    SUBPACKS[sp.key] = sp
    PACKS[sp.key] = sp
end
SubPack(PACKS.retail, "dps", "DPS", Ronin.RetailDPSSequences, {
            { name = "Unholy Death Knight", color = "|cffc41e3a", sub = "Rider  |  San'layn  (+ AoE)", seqs = { "RoninDPS_DK_Unholy_Rider", "RoninDPS_DK_Unh_Rider_AoE", "RoninDPS_DK_Unholy_Sanlayn", "RoninDPS_DK_Unh_Sanlayn_AoE" }, specID = 252 },
            { name = "Frost Death Knight", color = "|cffc41e3a", sub = "Deathbringer  |  Rider  (+ AoE)", seqs = { "RoninDPS_DK_Frost_Deathbr", "RoninDPS_DK_Frost_Dbr_AoE", "RoninDPS_DK_Frost_Rider", "RoninDPS_DK_Frost_Rider_AoE" }, specID = 251 },
            { name = "Havoc Demon Hunter", color = "|cffa330c9", sub = "Aldrachi Reaver  |  Fel-Scarred  (+ AoE)", seqs = { "RoninDPS_DH_Havoc_Aldrachi", "RoninDPS_DH_Hav_Aldr_AoE", "RoninDPS_DH_Havoc_FelScarred", "RoninDPS_DH_Hav_Fel_AoE" }, specID = 577 },
            { name = "Devourer Demon Hunter", color = "|cffa330c9", sub = "Annihilator  |  Void-Scarred  (+ AoE)", seqs = { "RoninDPS_DH_Devourer_Annih", "RoninDPS_DH_Dev_Annih_AoE", "RoninDPS_DH_Dev_VoidScar", "RoninDPS_DH_Dev_VScar_AoE" }, specID = 1480 },
            { name = "Feral Druid", color = "|cffff7c0a", sub = "Druid of the Claw  |  Wildstalker  (+ AoE)", seqs = { "RoninDPS_Feral_Claw", "RoninDPS_Feral_Claw_AoE", "RoninDPS_Feral_Wildstalker", "RoninDPS_Feral_Wild_AoE" }, specID = 103 },
            { name = "Balance Druid", color = "|cffff7c0a", sub = "Keeper of the Grove  |  Elune's Chosen  (+ AoE)", seqs = { "RoninDPS_Balance_Keeper", "RoninDPS_Bal_Keeper_AoE", "RoninDPS_Balance_Elune", "RoninDPS_Bal_Elune_AoE" }, specID = 102 },
            { name = "Beast Mastery Hunter", color = "|cffaad372", sub = "Pack Leader  |  Dark Ranger  (+ AoE)", seqs = { "RoninDPS_BM_PackLeader", "RoninDPS_BM_PackLeader_AoE", "RoninDPS_BM_DarkRanger", "RoninDPS_BM_DarkRanger_AoE" }, specID = 253 },
            { name = "Marksmanship Hunter", color = "|cffaad372", sub = "Dark Ranger  |  Sentinel  (+ AoE)", seqs = { "RoninDPS_MM_DarkRanger", "RoninDPS_MM_DarkRanger_AoE", "RoninDPS_MM_Sentinel", "RoninDPS_MM_Sentinel_AoE" }, specID = 254 },
            { name = "Survival Hunter", color = "|cffaad372", sub = "Pack Leader  |  Sentinel  (+ AoE)", seqs = { "RoninDPS_SV_PackLeader", "RoninDPS_SV_PackLeader_AoE", "RoninDPS_SV_Sentinel", "RoninDPS_SV_Sentinel_AoE" }, specID = 255 },
            { name = "Arcane Mage", color = "|cff3fc7eb", sub = "Spellslinger  |  Sunfury  (+ AoE)", seqs = { "RoninDPS_Arc_Spellslinger", "RoninDPS_Arc_Spell_AoE", "RoninDPS_Arc_Sunfury", "RoninDPS_Arc_Sun_AoE" }, specID = 62 },
            { name = "Fire Mage", color = "|cff3fc7eb", sub = "Frostfire  |  Sunfury  (+ AoE)", seqs = { "RoninDPS_Fire_Frostfire", "RoninDPS_Fire_FF_AoE", "RoninDPS_Fire_Sunfury", "RoninDPS_Fire_Sun_AoE" }, specID = 63 },
            { name = "Frost Mage", color = "|cff3fc7eb", sub = "Spellslinger  |  Frostfire  (+ AoE)", seqs = { "RoninDPS_Frost_Spellslinger", "RoninDPS_Frost_Spell_AoE", "RoninDPS_Frost_Frostfire", "RoninDPS_Frost_FF_AoE" }, specID = 64 },
            { name = "Windwalker Monk", color = "|cff00ff98", sub = "Shado-Pan  |  Conduit  (+ AoE)", seqs = { "RoninDPS_Monk_WW_ShadoPan", "RoninDPS_Monk_WW_SPan_AoE", "RoninDPS_Monk_WW_Conduit", "RoninDPS_Monk_WW_Cond_AoE" }, specID = 269 },
            { name = "Retribution Paladin", color = "|cfff48cba", sub = "Herald of the Sun  |  Templar  (+ AoE)", seqs = { "RoninDPS_Paladin_Ret_Herald", "RoninDPS_Pal_Ret_Herald_AoE", "RoninDPS_Paladin_Ret_Templar", "RoninDPS_Pal_Ret_Templar_AoE" }, specID = 70 },
            { name = "Assassination Rogue", color = "|cfffff468", sub = "Fatebound  (+ AoE)", seqs = { "RoninDPS_Rogue_Assa_Fateb", "RoninDPS_Rogue_Assa_FB_AoE" }, specID = 259 },
            { name = "Outlaw Rogue", color = "|cfffff468", sub = "Trickster  (+ AoE)", seqs = { "RoninDPS_Rogue_Out_Trickst", "RoninDPS_Rogue_Out_Trick_AoE" }, specID = 260 },
            { name = "Subtlety Rogue", color = "|cfffff468", sub = "Trickster  |  Deathstalker  (+ AoE)", seqs = { "RoninDPS_Rogue_Sub_Trickst", "RoninDPS_Rogue_Sub_Trick_AoE", "RoninDPS_Rogue_Sub_Deathst", "RoninDPS_Rogue_Sub_DS_AoE" }, specID = 261 },
            { name = "Elemental Shaman", color = "|cff0070dd", sub = "Farseer  |  Stormbringer  (+ AoE)", seqs = { "RoninDPS_Ele_Farseer", "RoninDPS_Ele_Farseer_AoE", "RoninDPS_Ele_Stormbringer", "RoninDPS_Ele_Storm_AoE" }, specID = 262 },
            { name = "Enhancement Shaman", color = "|cff0070dd", sub = "Stormbringer  |  Totemic  (+ AoE)", seqs = { "RoninDPS_Enh_Stormbringer", "RoninDPS_Enh_Storm_AoE", "RoninDPS_Enh_Totemic", "RoninDPS_Enh_Totemic_AoE" }, specID = 263 },
            { name = "Affliction Warlock", color = "|cff8788ee", sub = "Hellcaller  |  Soul Harvester  (+ AoE)", seqs = { "RoninDPS_Aff_Hellcaller", "RoninDPS_Aff_Hellcaller_AoE", "RoninDPS_Aff_SoulHarvester", "RoninDPS_Aff_SoulHarv_AoE" }, specID = 265 },
            { name = "Demonology Warlock", color = "|cff8788ee", sub = "Diabolist  |  Soul Harvester  (+ AoE)", seqs = { "RoninDPS_Demo_Diabolist", "RoninDPS_Demo_Diab_AoE", "RoninDPS_Demo_SoulHarvester", "RoninDPS_Demo_SoulH_AoE" }, specID = 266 },
            { name = "Destruction Warlock", color = "|cff8788ee", sub = "Hellcaller  |  Diabolist  (+ AoE)", seqs = { "RoninDPS_Destro_Hellcaller", "RoninDPS_Destro_Hell_AoE", "RoninDPS_Destro_Diabolist", "RoninDPS_Destro_Diab_AoE" }, specID = 267 },
            { name = "Fury Warrior", color = "|cffc69b6d", sub = "Slayer  |  Mountain Thane  (+ AoE)", seqs = { "RoninDPS_Fury_Slayer", "RoninDPS_Fury_Slayer_AoE", "RoninDPS_Fury_Thane", "RoninDPS_Fury_Thane_AoE" }, specID = 72 },
            { name = "Arms Warrior", color = "|cffc69b6d", sub = "Slayer  |  Colossus  (+ AoE)", seqs = { "RoninDPS_Arms_Slayer", "RoninDPS_Arms_Slayer_AoE", "RoninDPS_Arms_Colossus", "RoninDPS_Arms_Colossus_AoE" }, specID = 71 },
})
SubPack(PACKS.retail, "heal", "Heal", Ronin.RetailHealSequences, {
            { name = "Restoration Druid", color = "|cffff7c0a", sub = "Keeper of the Grove  |  Wildstalker  (+ Damage)", seqs = { "RoninHeal_Resto_Keeper", "RoninHeal_Resto_Wildstalk", "RoninHeal_Resto_Damage" }, specID = 105 },
            { name = "Mistweaver Monk", color = "|cff00ff98", sub = "Conduit  |  Harmony  (+ Damage)", seqs = { "RoninHeal_Mist_Conduit", "RoninHeal_Mist_Harmony", "RoninHeal_Mist_Damage" }, specID = 270 },
            { name = "Holy Paladin", color = "|cfff48cba", sub = "Herald of the Sun  |  Lightsmith  (+ Damage)", seqs = { "RoninHeal_Holy_Herald", "RoninHeal_Holy_Lightsmith", "RoninHeal_Holy_Damage" }, specID = 65 },
            { name = "Restoration Shaman", color = "|cff0070dd", sub = "Farseer  |  Totemic  (+ Damage)", seqs = { "RoninHeal_RShaman_Farseer", "RoninHeal_RShaman_Totemic", "RoninHeal_RShaman_Damage" }, specID = 264 },
})
SubPack(PACKS.forever, "dps", "DPS", Ronin.ForeverDPSSequences, {
            { name = "Feral Druid (Cat)", color = "|cffff7c0a", sub = "All levels, 1 to 60  (+ AoE in Bear)", seqs = { "RoninFDPS_Druid_Cat", "RoninForever_Druid_AoE" }, icon = "Interface\\Icons\\Ability_Druid_CatForm" },
            { name = "Balance Druid", color = "|cffff7c0a", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Druid_Balance", "RoninFDPS_Druid_Balance_AoE" }, icon = "Interface\\Icons\\Spell_Nature_StarFall" },
            { name = "Beast Mastery Hunter", color = "|cffaad372", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Hunter", "RoninFDPS_Hunter_AoE" }, icon = "Interface\\Icons\\Ability_Hunter_BeastTaming" },
            { name = "Marksmanship Hunter", color = "|cffaad372", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Hunter_MM", "RoninFDPS_Hunter_MM_AoE" }, icon = "Interface\\Icons\\Ability_Marksmanship" },
            { name = "Survival Hunter", color = "|cffaad372", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Hunter_Surv", "RoninFDPS_Hunter_Surv_AoE" }, icon = "Interface\\Icons\\Ability_Hunter_SwiftStrike" },
            { name = "Arcane Mage", color = "|cff3fc7eb", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Mage_Arcane", "RoninFDPS_Mage_Arcane_AoE" }, icon = "Interface\\Icons\\Spell_Holy_MagicalSentry" },
            { name = "Fire Mage", color = "|cff3fc7eb", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Mage_Fire", "RoninFDPS_Mage_Fire_AoE" }, icon = "Interface\\Icons\\Spell_Fire_FlameBolt" },
            { name = "Frost Mage", color = "|cff3fc7eb", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Mage_Frost", "RoninFDPS_Mage_Frost_AoE" }, icon = "Interface\\Icons\\Spell_Frost_FrostBolt02" },
            { name = "Mage Wand (any tree)", color = "|cff3fc7eb", sub = "All levels, 1 to 60  (leveling, saves mana)", seqs = { "RoninFDPS_Mage_Wand" }, icon = "Interface\\Icons\\Spell_Frost_FrostBolt02" },
            { name = "Retribution Paladin", color = "|cfff48cba", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Paladin_Ret", "RoninFDPS_Paladin_Ret_AoE" }, icon = "Interface\\Icons\\Spell_Holy_AuraOfLight" },
            { name = "Shockadin Paladin", color = "|cfff48cba", sub = "All In  |  All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Paladin_Shock", "RoninFDPS_Paladin_Shock_AoE" }, icon = "Interface\\Icons\\Spell_Holy_SearingLight" },
            { name = "Priest (Damage)", color = "|cffffffff", sub = "All levels, 1 to 60", seqs = { "RoninFDPS_Priest" }, icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain" },
            { name = "Assassination Rogue", color = "|cfffff468", sub = "All levels, 1 to 60", seqs = { "RoninFDPS_Rogue_Assassin" }, icon = "Interface\\Icons\\Ability_Rogue_Eviscerate" },
            { name = "Combat Rogue", color = "|cfffff468", sub = "All levels, 1 to 60", seqs = { "RoninFDPS_Rogue_Combat" }, icon = "Interface\\Icons\\Ability_BackStab" },
            { name = "Subtlety Rogue", color = "|cfffff468", sub = "All levels, 1 to 60", seqs = { "RoninFDPS_Rogue_Subtlety" }, icon = "Interface\\Icons\\Ability_Stealth" },
            { name = "Enhancement Shaman", color = "|cff0070dd", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Shaman_Enh", "RoninFDPS_Shaman_Enh_AoE" }, icon = "Interface\\Icons\\Spell_Nature_LightningShield" },
            { name = "Elemental Shaman", color = "|cff0070dd", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Shaman_Ele", "RoninFDPS_Shaman_Ele_AoE" }, icon = "Interface\\Icons\\Spell_Nature_Lightning" },
            { name = "Affliction Warlock", color = "|cff8788ee", sub = "All levels, 1 to 60  (+ AoE, + Wand)", seqs = { "RoninFDPS_Warlock_Aff", "RoninFDPS_Warlock_Aff_AoE", "RoninFDPS_Warlock_Aff_Wand" }, icon = "Interface\\Icons\\Spell_Shadow_DeathCoil" },
            { name = "Demonology Warlock", color = "|cff8788ee", sub = "All levels, 1 to 60  (+ AoE, + Wand)", seqs = { "RoninFDPS_Warlock_Demo", "RoninFDPS_Warlock_Demo_AoE", "RoninFDPS_Warlock_Demo_Wand" }, icon = "Interface\\Icons\\Spell_Shadow_Metamorphosis" },
            { name = "Destruction Warlock", color = "|cff8788ee", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Warlock_Destro", "RoninFDPS_Warlock_Destro_AoE" }, icon = "Interface\\Icons\\Spell_Shadow_RainOfFire" },
            { name = "Arms Warrior", color = "|cffc69b6d", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Warrior", "RoninFDPS_Warrior_AoE" }, icon = "Interface\\Icons\\Ability_Warrior_OffensiveStance" },
            { name = "Fury Warrior", color = "|cffc69b6d", sub = "All levels, 1 to 60  (+ AoE)", seqs = { "RoninFDPS_Warrior_Fury", "RoninFDPS_Warrior_Fury_AoE" }, icon = "Interface\\Icons\\Ability_Warrior_InnerRage" },
})
SubPack(PACKS.forever, "heal", "Heal", Ronin.ForeverHealSequences, {
            { name = "Restoration Druid", color = "|cffff7c0a", sub = "All levels, 1 to 60  (+ Damage)", seqs = { "RoninFHeal_Druid", "RoninFHeal_Druid_Damage" }, icon = "Interface\\Icons\\Spell_Nature_HealingTouch" },
            { name = "Holy Paladin", color = "|cfff48cba", sub = "All levels, 1 to 60  (+ Damage)", seqs = { "RoninFHeal_Paladin", "RoninFHeal_Paladin_Damage" }, icon = "Interface\\Icons\\Spell_Holy_HolyBolt" },
            { name = "Holy / Discipline Priest", color = "|cffffffff", sub = "All levels, 1 to 60  (+ Damage)", seqs = { "RoninFHeal_Priest", "RoninFHeal_Priest_Damage" }, icon = "Interface\\Icons\\Spell_Holy_FlashHeal" },
            { name = "Restoration Shaman", color = "|cff0070dd", sub = "All levels, 1 to 60  (+ Damage)", seqs = { "RoninFHeal_Shaman", "RoninFHeal_Shaman_Damage" }, icon = "Interface\\Icons\\Spell_Nature_HealingWaveGreater" },
})
SubPack(PACKS.forever, "pvp", "PvP", Ronin.ForeverPvPSequences, {   -- 5.6: one PvP macro per damage spec
            { name = "Feral Druid (Cat)", color = "|cffff7c0a", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Druid_Cat" }, icon = "Interface\\Icons\\Ability_Druid_CatForm" },
            { name = "Balance Druid", color = "|cffff7c0a", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Druid_Balance" }, icon = "Interface\\Icons\\Spell_Nature_StarFall" },
            { name = "Beast Mastery Hunter", color = "|cffaad372", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Hunter_BM" }, icon = "Interface\\Icons\\Ability_Hunter_BeastTaming" },
            { name = "Marksmanship Hunter", color = "|cffaad372", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Hunter_MM" }, icon = "Interface\\Icons\\Ability_Marksmanship" },
            { name = "Survival Hunter", color = "|cffaad372", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Hunter_Surv" }, icon = "Interface\\Icons\\Ability_Hunter_SwiftStrike" },
            { name = "Arcane Mage", color = "|cff3fc7eb", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Mage_Arcane" }, icon = "Interface\\Icons\\Spell_Holy_MagicalSentry" },
            { name = "Fire Mage", color = "|cff3fc7eb", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Mage_Fire" }, icon = "Interface\\Icons\\Spell_Fire_FlameBolt" },
            { name = "Frost Mage", color = "|cff3fc7eb", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Mage_Frost" }, icon = "Interface\\Icons\\Spell_Frost_FrostBolt02" },
            { name = "Retribution Paladin", color = "|cfff48cba", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Paladin_Ret" }, icon = "Interface\\Icons\\Spell_Holy_AuraOfLight" },
            { name = "Shockadin Paladin", color = "|cfff48cba", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Paladin_Shock" }, icon = "Interface\\Icons\\Spell_Holy_SearingLight" },
            { name = "Shadow Priest", color = "|cffffffff", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Priest_Shadow" }, icon = "Interface\\Icons\\Spell_Shadow_ShadowWordPain" },
            { name = "Assassination Rogue", color = "|cfffff468", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Rogue_Assassin" }, icon = "Interface\\Icons\\Ability_Rogue_Eviscerate" },
            { name = "Combat Rogue", color = "|cfffff468", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Rogue_Combat" }, icon = "Interface\\Icons\\Ability_BackStab" },
            { name = "Subtlety Rogue", color = "|cfffff468", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Rogue_Subtlety" }, icon = "Interface\\Icons\\Ability_Stealth" },
            { name = "Enhancement Shaman", color = "|cff0070dd", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Shaman_Enh" }, icon = "Interface\\Icons\\Spell_Nature_LightningShield" },
            { name = "Elemental Shaman", color = "|cff0070dd", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Shaman_Ele" }, icon = "Interface\\Icons\\Spell_Nature_Lightning" },
            { name = "Affliction Warlock", color = "|cff8788ee", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Warlock_Aff" }, icon = "Interface\\Icons\\Spell_Shadow_DeathCoil" },
            { name = "Demonology Warlock", color = "|cff8788ee", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Warlock_Demo" }, icon = "Interface\\Icons\\Spell_Shadow_Metamorphosis" },
            { name = "Destruction Warlock", color = "|cff8788ee", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Warlock_Destro" }, icon = "Interface\\Icons\\Spell_Shadow_RainOfFire" },
            { name = "Arms Warrior", color = "|cffc69b6d", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Warrior_Arms" }, icon = "Interface\\Icons\\Ability_Warrior_OffensiveStance" },
            { name = "Fury Warrior", color = "|cffc69b6d", sub = "PvP, level 10-60  |  first version", seqs = { "RoninFPVP_Warrior_Fury" }, icon = "Interface\\Icons\\Ability_Warrior_InnerRage" },
})

Ronin.Sequences = {}
local PACK_OF = {}
for pk, pack in pairs(PACKS) do
    for name, seq in pairs(pack.seqs) do
        Ronin.Sequences[name] = seq
        PACK_OF[name] = pack
    end
end
-- 4.4.5 pilot (Auto.lua): one version for every level, GSE picks the steps with If blocks (out of combat)
if type(Ronin.ApplyLayouts) == "function" then Ronin.ApplyLayouts(Ronin.Sequences) end   -- 4.7.1: GSE structure per version
if type(Ronin.RetailToIDs) == "function" then Ronin.RetailToIDs(Ronin.Sequences) end   -- 4.5.1: every client language
if type(Ronin.AddAutoVersions) == "function" then Ronin.AddAutoVersions(Ronin.Sequences) end
if type(Ronin.TrimVersions) == "function" then Ronin.TrimVersions(Ronin.Sequences) end   -- 5.7: one version on WoW: Forever, three on Retail

-- ---------------------------------------------------------------------------
-- Finding what GSE already has (GSE changed how it stores sequences, so every
-- way we know is tried; a probe that is missing is never a "not installed")
-- ---------------------------------------------------------------------------

local function EnsureGSE()
    return type(GSE) == "table"
        and (type(GSE.ImportSerialisedSequence) == "function" or type(GSE.RegisterAddon) == "function")
end

-- 4.4.3: the GSE 3.3.x proxy has no VersionString: read the version from the add-on metadata,
-- and say "not loaded" only when neither GSE nor its SavedVariable GSEStore is there
local function GSEVersionText()
    if type(GSE) == "table" and (GSE.VersionString or GSE.VersionNumber) then
        return tostring(GSE.VersionString or GSE.VersionNumber)
    end
    local v
    if type(C_AddOns) == "table" and type(C_AddOns.GetAddOnMetadata) == "function" then
        local ok, r = pcall(C_AddOns.GetAddOnMetadata, "GSE", "Version"); if ok then v = r end
    end
    if (v == nil or v == "") and type(GetAddOnMetadata) == "function" then
        local ok, r = pcall(GetAddOnMetadata, "GSE", "Version"); if ok then v = r end
    end
    if type(v) == "string" and v ~= "" then return v end
    if type(GSE) == "table" or type(GSEStore) == "table" then return "loaded (version unknown)" end
    return "not loaded"
end
Ronin.GSEVersionText = GSEVersionText

-- returns found (true / false / nil = no way to look), sequence table (or nil)
local function Lookup(name)
    if type(GSE) ~= "table" then return nil end
    local probed = false

    if type(GSE.FindSequenceId) == "function" then
        probed = true
        -- GSE cuts names to 28 characters, so a long name is also tried cut
        local ok, id, cid = pcall(GSE.FindSequenceId, name, nil, true)
        if ok and id == nil and #name > 28 then
            ok, id, cid = pcall(GSE.FindSequenceId, name:sub(1, 28), nil, true)
        end
        if ok and id ~= nil then
            local seq
            if type(GSE.GetSequence) == "function" then
                local ok2, s = pcall(GSE.GetSequence, id, cid)
                if ok2 and type(s) == "table" then seq = s end
            end
            if not seq and cid ~= nil and type(GSE.Library) == "table" and type(GSE.Library[cid]) == "table" then
                seq = GSE.Library[cid][id]
            end
            return true, seq
        end
    end

    if type(GSE.Library) == "table" then
        probed = true
        for _, t in pairs(GSE.Library) do
            if type(t) == "table" and type(t[name]) == "table" then return true, t[name] end
        end
    end

    if type(GSEStore) == "table" and type(GSEStore.sequence) == "table" then
        probed = true
        for _, envs in pairs(GSEStore.sequence) do
            if type(envs) == "table" then
                for _, env in pairs(envs) do
                    if type(env) == "table" and env.Name == name then return true, nil end
                end
            end
        end
    end

    if type(GSESequences) == "table" then
        probed = true
        for _, t in pairs(GSESequences) do
            if type(t) == "table" and t[name] ~= nil then
                local v = t[name]
                return true, type(v) == "table" and v or nil
            end
        end
    end

    if probed then return false end
    return nil
end

-- Fingerprint of a sequence = hash of all macro texts in order
local function Collect(node, out, depth)
    if type(node) ~= "table" or depth > 14 then return end
    if type(node.macro) == "string" then out[#out + 1] = node.macro end
    local keys = {}
    for k in pairs(node) do
        if type(k) == "number" then keys[#keys + 1] = k end
    end
    table.sort(keys)
    for _, k in ipairs(keys) do Collect(node[k], out, depth + 1) end
end

local function Fingerprint(seq)
    if type(seq) ~= "table" or type(seq.Versions) ~= "table" then return nil end
    local vk, out = {}, {}
    for k in pairs(seq.Versions) do
        if type(k) == "number" then vk[#vk + 1] = k end
    end
    table.sort(vk)
    for _, k in ipairs(vk) do
        out[#out + 1] = "V" .. k
        local v = seq.Versions[k]
        if type(v) == "table" then Collect(v.Actions, out, 0) end
    end
    if #out == 0 then return nil end
    local str = table.concat(out, "\n")
    local h = 5381
    for i = 1, #str do h = (h * 33 + str:byte(i)) % 4294967296 end
    return string.format("%08x", h) .. ":" .. #str
end

-- GSE stores an import later, from its out-of-combat queue (about 7 s, longer in combat).
-- So an import is first "pending": we keep what GSE had before, and the first time GSE shows
-- something different we take that as the stored Ronin version (rec.lib). Records from before
-- this (no rec.s) never mark a sequence as "edited", because their rec.lib may be too early.
local REC_SCHEMA = 2
local PENDING_MAX = 1800   -- seconds; after that a pending import is taken as stored

local function Settle(rec, cur)
    if not rec.pending then return end
    local now = type(time) == "function" and time() or 0
    if cur and cur ~= rec.old then
        rec.lib, rec.pending, rec.old = cur, nil, nil
    elseif cur and now - (rec.t or now) > PENDING_MAX then
        rec.lib, rec.pending, rec.old = cur, nil, nil
    end
end

-- 4.4.0: Ronin's WoW: Forever packs before Forever 4.1.4 used wrong SpecIDs, so GSE filed some of them under another
-- class (Hunter under Druid, Mage under Hunter ...). Now they carry the spec id GSE knows; a copy that still sits in a wrong
-- class is reported "old" (Update replaces it) and is removed from that class before the new copy is imported.
local SPEC_CLASS = { [62]=8, [63]=8, [64]=8, [65]=2, [66]=2, [70]=2, [71]=1, [72]=1, [73]=1, [102]=11, [103]=11, [104]=11, [105]=11,
    [253]=3, [254]=3, [255]=3, [256]=5, [257]=5, [258]=5, [259]=4, [260]=4, [261]=4, [262]=7, [263]=7, [264]=7,
    [265]=9, [266]=9, [267]=9 }
local function MisfiledCopies(key)
    local src = Ronin.Sequences[key]
    if type(key) ~= "string" or not key:find("^RoninF") or type(src) ~= "table" or type(GSE) ~= "table" then return nil end
    local want = SPEC_CLASS[tonumber(src.MetaData and src.MetaData.SpecID) or -1]
    if not want then return nil end
    local out = {}
    for c = 1, 13 do
        if c ~= want then
            if type(GSE.FindSequenceId) == "function" then
                local ok, id, cid = pcall(GSE.FindSequenceId, key, c)
                if ok and id ~= nil and (cid == nil or cid == c) then out[#out + 1] = { c, id } end
            elseif type(GSE.Library) == "table" and type(GSE.Library[c]) == "table" and GSE.Library[c][key] ~= nil then
                out[#out + 1] = { c, key }
            end
        end
    end
    if #out > 0 then return out end
    return nil
end
Ronin.MisfiledCopies = MisfiledCopies

local function RemoveMisfiled(key)
    local list = MisfiledCopies(key)
    if not list or type(GSE.DeleteSequence) ~= "function" then return 0 end
    if type(InCombatLockdown) == "function" and InCombatLockdown() then return 0 end
    local n = 0
    for _, e in ipairs(list) do
        if pcall(GSE.DeleteSequence, e[1], e[2]) then n = n + 1 end
    end
    return n
end

-- 4.4.1: WoW: Forever versions are level ranges ("Level 10-40"). Ronin sets GSE's Default to the range of your level at
-- import, so nobody has to edit it in GSE (GSE greys out Save when a step is over 255 letters in the client language,
-- e.g. German names), and no context value (Dungeon, Raid ...) keeps level 1-10 in a dungeon.
local LEVEL_CTX = { "MythicPlus", "Heroic", "Dungeon", "Timewalking", "Mythic", "PVP", "Raid", "Scenario", "Arena", "Party" }
-- 4.4.4: the level range belongs to the character that is logged in. GSE keeps sequences per CLASS for the whole
-- account, so only the WoW: Forever macros of YOUR class follow your level (Ron1n, 3 Dec: a level 10 druid's Update
-- switched the Warrior and Paladin macros to 10-40 too).
local LEVEL_CLASS_WORD = { WARRIOR = "Warrior", PALADIN = "Paladin", DRUID = "Druid", SHAMAN = "Shaman", WARLOCK = "Warlock",
    MAGE = "Mage", HUNTER = "Hunter", PRIEST = "Priest", ROGUE = "Rogue" }
local function MyLevelSeq(key)
    if type(key) ~= "string" or not key:find("^RoninF") then return false end
    local tag = type(UnitClass) == "function" and select(2, UnitClass("player"))
    local word = LEVEL_CLASS_WORD[tag or ""]
    return word ~= nil and key:find("_" .. word, 1, true) ~= nil
end
Ronin.MyLevelSeq = MyLevelSeq

-- 4.4.4 (Ron1n, 3 Dec): a range whose form spell you have not learned yet stays on the range before it. WoW: Forever
-- Bear Form is a quest at level 10: a level 10 druid without it gets 1-10 (caster), not 10-40 (Bear).
local LEVEL_NEED = {
    RoninForever_Druid     = { [2] = 5487, [3] = 9634 },   -- Bear Form (10-40), Dire Bear Form (40-60)
    RoninForever_Druid_AoE = { [2] = 5487, [3] = 9634 },
}
local function NeedKnown(id)
    -- no spell API (old client / tests without it): never hold a range back
    if type(IsPlayerSpell) ~= "function" and type(IsSpellKnown) ~= "function" then return true end
    if type(IsPlayerSpell) == "function" then
        local ok, v = pcall(IsPlayerSpell, id); if ok and v then return true end
    end
    if type(IsSpellKnown) == "function" then
        local ok, v = pcall(IsSpellKnown, id); if ok and v then return true end
    end
    return false
end
local SEQ_KEY
local function LevelVersion(seq)
    if type(seq) ~= "table" or type(seq.Versions) ~= "table" then return nil end
    -- 4.4.5 pilot: a sequence with an auto version always plays it (GSE chooses the steps by what you know)
    for i, v in pairs(seq.Versions) do
        if type(i) == "number" and type(v) == "table" and v.Auto then return i end
    end
    local lvl = (type(UnitLevel) == "function" and UnitLevel("player")) or 60
    local ranges = {}
    for i, v in pairs(seq.Versions) do
        if type(i) == "number" and type(v) == "table" then
            local lo = tonumber(tostring(v.Label or ""):match("(%d+)%s*%-%s*%d+"))
            if lo and lvl >= lo then ranges[#ranges + 1] = { i = i, lo = lo } end
        end
    end
    if #ranges == 0 then return nil end
    table.sort(ranges, function(a, b) return a.lo > b.lo end)
    if not SEQ_KEY then
        SEQ_KEY = {}
        for k, sq in pairs(Ronin.Sequences or {}) do SEQ_KEY[sq] = k end
    end
    local need = LEVEL_NEED[SEQ_KEY[seq] or (type(seq.MetaData) == "table" and seq.MetaData.Name) or ""]
    for n, r in ipairs(ranges) do
        local id = need and need[r.i]
        if not id or NeedKnown(id) or n == #ranges then return r.i end
    end
end
Ronin.LevelVersion = LevelVersion

local function LevelLabel(seq, i)
    local v = type(seq) == "table" and type(seq.Versions) == "table" and seq.Versions[i]
    return type(v) == "table" and tostring(v.Label or i) or tostring(i)
end

-- true when the copy GSE has plays the version of your level everywhere
local function LevelOK(lib, want)
    local m = type(lib) == "table" and lib.MetaData
    if type(m) ~= "table" then return true end            -- cannot see it: never nag
    if tonumber(m.Default or 1) ~= want then return false end
    for _, k in ipairs(LEVEL_CTX) do
        if m[k] ~= nil and tonumber(m[k]) ~= want then return false end
    end
    return true
end

-- 4.4.3: what GSE REALLY stored. GSE 3.3.x keeps its Library private; the account-wide SavedVariable GSEStore holds
-- sequence[classid][id] = { Name, Body } with Body = "!GSE3!" .. base64(compress(CBOR({ name, sequence }))) (GSE
-- Serialisation EncodeMessage / DecodeMessage, same C_EncodingUtil calls). A Druid macro imported before (another
-- druid, an older Ronin, a higher level) keeps ITS Default: GSE merges an import into an existing sequence or asks,
-- so the stored Default can differ from the one Ronin sent. Ronin reads it here and fixes it (FixLevel).
local function StoreEnv(name)
    if type(GSEStore) ~= "table" or type(GSEStore.sequence) ~= "table" or type(name) ~= "string" then return nil end
    local short = #name > 28 and name:sub(1, 28) or name
    for _, envs in pairs(GSEStore.sequence) do
        if type(envs) == "table" then
            for id, env in pairs(envs) do
                if type(env) == "table" and (env.Name == name or env.Name == short) then return env, id end
            end
        end
    end
end
local function DecodeBody(body)
    local E = C_EncodingUtil
    if type(body) ~= "string" or type(E) ~= "table" or body:sub(1, 7) == "!GSE3!+" or body:sub(1, 6) ~= "!GSE3!" then return nil end
    local ok, t = pcall(function() return E.DeserializeCBOR(E.DecompressString(E.DecodeBase64(body:sub(6, #body)))) end)
    if ok and type(t) == "table" then return t end
end
local function EncodeBody(t)
    local E = C_EncodingUtil
    if type(E) ~= "table" then return nil end
    local ok, out = pcall(function() return "!GSE3!" .. E.EncodeBase64(E.CompressString(E.SerializeCBOR(t))) end)
    if ok and type(out) == "string" then return out end
end
-- MetaData of the stored copy (nil when it cannot be read: then Ronin never nags)
local function StoredMeta(name)
    local env = StoreEnv(name)
    local t = env and DecodeBody(env.Body)
    local seq = t and type(t[2]) == "table" and t[2] or nil
    if seq and type(seq.MetaData) == "table" then return seq.MetaData, seq, env, t end
end
Ronin.StoredMeta = StoredMeta

-- "none" | "current" | "present" | "old" | "modified" | "mineold" | "other" | "level"
local StatusCore
local function StatusOf(key)
    local st, v = StatusCore(key)
    if st == "current" and MyLevelSeq(key) then
        local want = LevelVersion(Ronin.Sequences[key])
        local rec = DB.imported and DB.imported[key]
        if want then
            local meta = StoredMeta(key)
            if meta then
                -- the stored copy decides; a range you picked yourself AFTER Ronin verified its own import stays yours
                if not (rec and rec.def == want and rec.lvok) and not LevelOK({ MetaData = meta }, want) then
                    return "level", want
                end
            elseif not (rec and rec.def == want) then
                local _, lib = Lookup(key)
                if not LevelOK(lib, want) then return "level", want end
            end
        end
    end
    return st, v
end

-- 4.4.3: set the stored Default of WoW: Forever macros to the level range of THIS character (out of combat).
-- Writes GSE's own stored copy (same id: binds stay); GSE reads it after /reload. Returns fixed, keys it could not fix.
function Ronin.FixLevel(keys)
    local fixed, rest = 0, {}
    if type(InCombatLockdown) == "function" and InCombatLockdown() then return 0, keys end
    for _, key in ipairs(keys or {}) do
        local want = MyLevelSeq(key) and LevelVersion(Ronin.Sequences[key])
        local meta, seq, env, t = StoredMeta(key)
        local body
        if want and meta then
            meta.Default = want
            for _, k in ipairs(LEVEL_CTX) do meta[k] = nil end
            body = EncodeBody(t)
        end
        if body then
            env.Body = body
            fixed = fixed + 1
            DB.imported = DB.imported or {}
            local rec = DB.imported[key]
            if rec then rec.def, rec.lvok = want, true end
        else
            rest[#rest + 1] = key
        end
    end
    if fixed > 0 then
        Ronin.needReload = true
        Print(GOLD .. fixed .. " WoW: Forever macro(s) set to your level range.|r Type |cffffffff/reload|r: GSE reads it after a reload. Your binds stay the same.")
    end
    return fixed, rest
end

-- after an import: GSE may have merged into an older copy and kept its Default; check the stored copy and fix it
function Ronin.VerifyLevelAfterImport(keys)
    local list = {}
    for _, key in ipairs(keys or {}) do
        if MyLevelSeq(key) then
            local want = LevelVersion(Ronin.Sequences[key])
            local meta = StoredMeta(key)
            local rec = DB.imported and DB.imported[key]
            if want and meta then
                if LevelOK({ MetaData = meta }, want) then
                    if rec and rec.def == want then rec.lvok = true end
                else
                    list[#list + 1] = key
                end
            end
        end
    end
    if #list > 0 then Ronin.FixLevel(list) end
    return #list
end
local function AfterImportCheck(keys)
    if type(C_Timer) ~= "table" or not C_Timer.After then return end
    local copy = {}
    for i, k in ipairs(keys) do copy[i] = k end
    C_Timer.After(10, function() Ronin.VerifyLevelAfterImport(copy) end)
    C_Timer.After(25, function() Ronin.VerifyLevelAfterImport(copy) end)
end

StatusCore = function(key)
    local found, lib = Lookup(key)
    if found ~= false and MisfiledCopies(key) then
        local rec = DB.imported and DB.imported[key]
        return "old", rec and rec.v
    end
    if found == false then return "none" end
    local pkg = Fingerprint(Ronin.Sequences[key])
    local rec = DB.imported and DB.imported[key]
    local cur = Fingerprint(lib)
    if rec then Settle(rec, cur) end
    local trusted = rec and rec.s == REC_SCHEMA and not rec.pending and rec.lib ~= nil
    local edited = trusted and cur ~= nil and cur ~= rec.lib
    if cur and pkg and cur == pkg then return "current" end
    -- 4.6: GSE's merge left the old and the new versions side by side (4.5.1 "every macro twice"): Update repairs it
    local src = Ronin.Sequences[key]
    if type(lib) == "table" and type(lib.Versions) == "table" and type(src) == "table" and type(src.Versions) == "table"
        and #src.Versions > 0 and #lib.Versions >= 2 * #src.Versions then
        return "old", rec and rec.v
    end
    if rec and pkg and rec.fp == pkg then
        if edited then return "modified" end
        return "current"
    end
    if found == nil and not rec then return "none" end
    if rec then
        if edited then return "mineold", rec.v end   -- you changed it and Ronin has a new version: yours stays
        return "old", rec.v
    end
    if cur then return "other" end
    return "present"
end
Ronin.StatusOf = StatusOf

-- what GSE has right now (taken BEFORE an import)
local function Snapshot(keys)
    local before = {}
    for _, key in ipairs(keys) do
        local _, lib = Lookup(key)
        before[key] = Fingerprint(lib) or "none"
    end
    return before
end

local function RecordImport(keys, before)
    DB.imported = DB.imported or {}
    local now = type(time) == "function" and time() or 0
    for _, key in ipairs(keys) do
        local rec = {
            v = PACK_OF[key] and PACK_OF[key].version or ADDON_VERSION,
            fp = Fingerprint(Ronin.Sequences[key]),
            old = before and before[key] or "none",
            pending = true, t = now, s = REC_SCHEMA,
            def = MyLevelSeq(key) and LevelVersion(Ronin.Sequences[key]) or nil,
        }
        local _, lib = Lookup(key)
        Settle(rec, Fingerprint(lib))   -- GSE may already have stored it
        DB.imported[key] = rec
    end
end

-- ---------------------------------------------------------------------------
-- Import logic
-- ---------------------------------------------------------------------------

local function DeepCopy(t)
    if type(t) ~= "table" then return t end
    local c = {}
    for k, v in pairs(t) do c[k] = DeepCopy(v) end
    return c
end

function Ronin.Sign(name)
    local h1, h2 = 5381, 52711
    local str = "Ron1n90c|RONIN-GSE-SUITE|" .. tostring(name)
    for i = 1, #str do
        local c = string.byte(str, i)
        h1 = (h1 * 33 + c) % 4294967296
        h2 = (h2 * 31 + c * i) % 4294967296
    end
    return string.format("R1N-%08X%08X", h1, h2)
end

-- the copy of a Ronin sequence that goes to GSE (import or in-place update)
local function Prepare(key)
    local src = Ronin.Sequences[key]
    if not src then return nil end
    local seq = DeepCopy(src)
    if type(Ronin.FitLocale) == "function" then pcall(Ronin.FitLocale, seq) end   -- 5.5: every step fits in your language
    if MyLevelSeq(key) then   -- 4.4.4: another class keeps the shipped Default (its own login sets it)
        local d = LevelVersion(seq)
        if d then
            seq.MetaData.Default = d
            for _, k in ipairs(LEVEL_CTX) do seq.MetaData[k] = nil end
        end
    end
    seq.MetaData.GSEVersion = tonumber(type(GSE) == "table" and GSE.VersionNumber) or 3400
    seq.MetaData.TOC = tonumber((select(4, GetBuildInfo())))
    -- authorship mark (invisible in game, does not change the macro)
    local sig = Ronin.Sign(key)
    seq.MetaData.RoninSig = sig
    if type(seq.Versions) == "table" then
        for _, ver in pairs(seq.Versions) do
            if type(ver) == "table" then ver.RoninSig = sig end
        end
    end
    return seq
end
Ronin.Prepare = Prepare
Ronin.CopySeq = DeepCopy

-- 4.6: UPDATE WITHOUT A CLEAN INSTALL. An import onto a sequence GSE already has goes to GSE's compare window, and its
-- default answer MERGE adds the new versions next to the old ones (4.5.1: every macro twice). So Update writes the new
-- Ronin sequence straight into GSE's own stored copy - same id (binds stay), same name - the way Ronin already sets the
-- level range (FixLevel). GSE reads it after /reload. Stamps GSE put in the stored MetaData (ids, origin) are kept.
-- Only unsealed copies Ronin can read; anything else (new, unreadable) still goes through the normal import.
-- Returns replaced count, keys it could not replace.
function Ronin.ReplaceStored(keys)
    local done, rest = 0, {}
    if type(InCombatLockdown) == "function" and InCombatLockdown() then return 0, keys end
    for _, key in ipairs(keys or {}) do
        local meta, old, env, t = StoredMeta(key)
        local seq = meta and Prepare(key)
        local body
        if seq then
            for k, v in pairs(meta) do
                if seq.MetaData[k] == nil and k ~= "Default" and k ~= "MythicPlus" and k ~= "Raid" and k ~= "Scenario"
                    and k ~= "Dungeon" and k ~= "Heroic" and k ~= "Mythic" and k ~= "Party" and k ~= "PVP" and k ~= "Arena"
                    and k ~= "Timewalking" then
                    seq.MetaData[k] = v
                end
            end
            seq.MetaData.Name = (type(t[1]) == "string" and t[1]) or seq.MetaData.Name or key
            t[2] = seq
            body = EncodeBody(t)
        end
        if body then
            env.Body = body
            done = done + 1
        else
            rest[#rest + 1] = key
        end
    end
    if done > 0 then Ronin.needReload = true end
    return done, rest
end

function Ronin.InstallBatch(keys, overwrite, regkey)
    local members, names = {}, {}
    for _, key in ipairs(keys) do
        local seq = Prepare(key)
        if seq then
            members[key] = seq
            names[#names + 1] = key
        end
    end
    if #names == 0 then
        return false, "no matching sequences"
    end
    for _, key in ipairs(names) do RemoveMisfiled(key) end

    local collection = { type = "COLLECTION", payload = { Sequences = members } }

    if type(GSE.ImportSerialisedSequence) == "function" then
        local ok, err = pcall(GSE.ImportSerialisedSequence, collection, overwrite and true or false)
        if not ok then return false, err end
        return true
    end

    local ok, res = pcall(GSE.RegisterAddon, regkey, ADDON_VERSION .. "-" .. tostring(time()), names, { collection })
    if not ok then return false, res end
    return true
end

-- ---------------------------------------------------------------------------
-- UI helpers (every call that might not exist on one client is wrapped)
-- ---------------------------------------------------------------------------

local function clamp(v, lo, hi)
    if v < lo then return lo elseif v > hi then return hi end
    return v
end

local function NewGroup(region, looping)
    local ok, ag = pcall(region.CreateAnimationGroup, region)
    if not ok or not ag then return nil end
    if looping then pcall(ag.SetLooping, ag, looping) end
    return ag
end

local function AddAnim(ag, kind, order, duration, setup)
    if not ag then return nil end
    local ok, a = pcall(ag.CreateAnimation, ag, kind)
    if not ok or not a then return nil end
    pcall(a.SetOrder, a, order)
    pcall(a.SetDuration, a, duration)
    if setup then pcall(setup, a) end
    return a
end

local function PlayGroup(ag) if ag then pcall(ag.Play, ag) end end

local function Pulse(region, from, to, dur)
    local ag = NewGroup(region, "BOUNCE")
    AddAnim(ag, "Alpha", 1, dur, function(a)
        a:SetFromAlpha(from); a:SetToAlpha(to); a:SetSmoothing("IN_OUT")
    end)
    PlayGroup(ag)
    return ag
end

local function Float(region, dy, dur)
    local ag = NewGroup(region, "BOUNCE")
    AddAnim(ag, "Translation", 1, dur, function(a)
        a:SetOffset(0, dy); a:SetSmoothing("IN_OUT")
    end)
    PlayGroup(ag)
    return ag
end

local function Spin(region, seconds)
    local ag = NewGroup(region, "REPEAT")
    AddAnim(ag, "Rotation", 1, seconds, function(a)
        a:SetDegrees(-360); a:SetOrigin("CENTER", 0, 0)
    end)
    PlayGroup(ag)
    return ag
end

local function FadeIn(frame)
    local ag = NewGroup(frame)
    AddAnim(ag, "Alpha", 1, 0.30, function(a)
        a:SetFromAlpha(0); a:SetToAlpha(1); a:SetSmoothing("OUT")
    end)
    return ag
end

-- 5.4 (Ron1n, 22 Dec 2026: "a revamp of the whole UI"): one look for every window. Fights.tga = simulated fights as thin blue
-- lines, the best one is gold (the picture of ron1n.cc); Sheen.tga = soft light on buttons and cards. Textures only: no
-- clicks, no layout, nothing that can break an import.
function Ronin.Sheen(f)
    local t = f:CreateTexture(nil, "BORDER")
    t:SetTexture(MEDIA .. "Sheen.tga")
    t:SetPoint("TOPLEFT", 1, -1)
    t:SetPoint("BOTTOMRIGHT", -1, 1)
    Ronin.Skins.Hand(function(bright) t:SetAlpha(bright and 0.35 or 1) end)
    return t
end
function Ronin.Fights(f, alpha)
    local t = f:CreateTexture(nil, "BORDER")
    t:SetTexture(MEDIA .. "Fights.tga")
    t:SetPoint("TOPLEFT", 2, -2)
    t:SetPoint("BOTTOMRIGHT", -2, 2)
    t:SetAlpha(alpha or 0.18)
    return t
end

local function MakeButton(parent, text, w, h, primary)
    local b = Ronin.CF("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    b:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    local base  = primary and { 0.94, 0.73, 0.36, 1 } or { 0.08, 0.13, 0.26, 1 }
    local hover = primary and { 1.00, 0.82, 0.48, 1 } or { 0.10, 0.19, 0.38, 1 }
    local edge  = primary and C.gold or C.cyanDim
    b:SetBackdropColor(unpack(base))
    b:SetBackdropBorderColor(unpack(edge))
    local fs = b:CreateFontString(nil, "OVERLAY", FONT_NORMAL)
    fs:SetPoint("CENTER", 0, 0)
    fs:SetText(text)
    fs:SetTextColor(primary and 0.027 or 0.93, primary and 0.043 or 0.91, primary and 0.094 or 0.96)
    b.label = fs
    Ronin.Sheen(b)
    local lit = b:CreateTexture(nil, "ARTWORK")   -- soft glow under the mouse
    lit:SetTexture(MEDIA .. "Spark.tga")
    lit:SetBlendMode("ADD")
    lit:SetVertexColor(0.27, 0.69, 1.00, primary and 0.20 or 0.32)
    lit:SetPoint("TOPLEFT", 1, -1)
    lit:SetPoint("BOTTOMRIGHT", -1, 1)
    lit:Hide()
    b:SetScript("OnEnter", function(self)
        lit:Show()
        self:SetBackdropColor(unpack(hover))
        self:SetBackdropBorderColor(0.27, 0.69, 1.00, 1)
    end)
    b:SetScript("OnLeave", function(self)
        lit:Hide()
        self:SetBackdropColor(unpack(base))
        self:SetBackdropBorderColor(unpack(edge))
    end)
    b:SetScript("OnMouseDown", function(self) self.label:SetPoint("CENTER", 0, -1) end)
    b:SetScript("OnMouseUp", function(self) self.label:SetPoint("CENTER", 0, 0) end)
    return b
end

local function GroupIcon(g)
    if g.specID and type(GetSpecializationInfoByID) == "function" then
        local ok, _, _, _, icon = pcall(GetSpecializationInfoByID, g.specID)
        if ok and icon then return icon end
    end
    return g.icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end

-- the art of a world: Retail = violet W, Forever = glowing infinity (additive, black = transparent)
local function MakeArt(parent, pack, layer)
    local t = parent:CreateTexture(nil, layer or "ARTWORK")
    t:SetBlendMode("ADD")
    if pack.art == "W" then
        t:SetTexture(MEDIA .. "W.tga")
        t.ratio = 1
    else
        t:SetTexture(MEDIA .. "Infinity.tga")
        t.ratio = 2
    end
    local night = parent:CreateTexture(nil, "BORDER"); night:SetTexture(WHITE); night:SetVertexColor(0.03, 0.05, 0.11, 1); night:SetAllPoints(t)   -- light needs a night behind it
    Ronin.Skins.Hand(function(bright) night:SetShown(bright and true or false) end)
    return t
end

local function MakeHalo(parent, pack)
    local h = parent:CreateTexture(nil, "BACKGROUND")
    h:SetTexture(MEDIA .. "Spark.tga")
    h:SetBlendMode("ADD")
    if pack.art == "W" then h:SetVertexColor(0.60, 0.49, 0.96, 0.55) else h:SetVertexColor(0.27, 0.69, 1.00, 0.45) end
    return h
end

-- ---------------------------------------------------------------------------
-- UI
-- ---------------------------------------------------------------------------

local frame, UI = nil, { pages = {} }
local overwrite = true
local owButtons = {}

local function SetMsg(page, text)
    if page and page.msg then page.msg:SetText(text or "") end
end

-- A sequence "needs an update" when what Ronin ships is different from what you have in GSE.
-- A sequence you changed yourself in GSE (and Ronin did not change) is "Edited by you": Update leaves it alone.
local function UpdatableKeys(keys)
    local out = {}
    for _, key in ipairs(keys) do
        local st = StatusOf(key)
        if st == "old" or st == "other" or st == "present" or st == "level" then out[#out + 1] = key end
    end
    return out
end
Ronin.UpdatableKeys = UpdatableKeys

local function RefreshStatus(page)
    local pack = page.pack
    local needs = 0
    page.updKeys = {}
    for _, r in ipairs(page.rows) do
        local n = #r.group.seqs
        local cur, present, upd, none, old, mine, mineold, lvl, lvlName = 0, 0, 0, 0, nil, 0, 0, 0, nil
        for _, key in ipairs(r.group.seqs) do
            local st, v = StatusOf(key)
            if st == "current" then cur = cur + 1
            elseif st == "present" then present = present + 1; upd = upd + 1; page.updKeys[#page.updKeys + 1] = key
            elseif st == "none" then none = none + 1
            elseif st == "modified" then mine = mine + 1
            elseif st == "mineold" then mineold = mineold + 1
            elseif st == "level" then
                upd = upd + 1; lvl = lvl + 1; page.updKeys[#page.updKeys + 1] = key
                lvlName = lvlName or LevelLabel(Ronin.Sequences[key], v)
            else upd = upd + 1; old = old or v; page.updKeys[#page.updKeys + 1] = key end
        end
        if cur == n then
            r.status:SetText(GREEN .. "Up to date|r  |TInterface\\Buttons\\UI-CheckBox-Check:16:16|t")
        elseif upd == 0 and none == 0 and mineold > 0 then
            r.status:SetText(ACCENT .. "Edited by you|r" .. DIM .. "\nnew Ronin version: Overwrite ON + Import|r")
        elseif upd == 0 and none == 0 and mine > 0 then
            r.status:SetText(ACCENT .. "Edited by you|r" .. DIM .. "\nUpdate keeps your changes|r")
        elseif upd > 0 and upd == lvl then
            needs = needs + 1
            r.status:SetText(GOLD .. "New level range|r" .. DIM .. "\nUpdate switches to " .. tostring(lvlName) .. "|r")
        elseif upd > 0 then
            needs = needs + 1
            r.status:SetText(GOLD .. "Update available|r" .. (old and (DIM .. "\nyou have V" .. tostring(old) .. "|r") or (DIM .. "\ndifferent version|r")))
        elseif none == n then
            needs = needs + 1
            r.status:SetText(DIM .. "Not installed|r")
        elseif none > 0 then
            needs = needs + 1
            r.status:SetText(GOLD .. "Incomplete|r" .. DIM .. "\nimport to finish|r")
        else
            r.status:SetText(GREEN .. "Installed|r  |TInterface\\Buttons\\UI-CheckBox-Check:16:16|t" .. DIM .. "\nimport to refresh|r")
        end
    end
    if page.updBtn then
        local u = #page.updKeys
        page.updBtn.label:SetText(u > 0 and (GOLD .. "Update (" .. u .. ")|r") or (DIM .. "Up to date|r"))
        page.updBtn:SetAlpha(u > 0 and 1 or 0.55)
    end
    return needs
end

local MarkForYouRef
local function ShowPage(name)
    for _, p in pairs(UI.pages) do p:Hide() end
    local p = UI.pages[name]
    if not p then return end
    p:Show()
    if Ronin.SideMark then Ronin.SideMark(name) end
    PlayGroup(p.fade)
    if p.Refresh then p.Refresh() end
    if p.pack then
        if p.SetScroll then p.scrollPos = 0; p.SetScroll(0) end
        DB.last = p.pack.key
        local needs = RefreshStatus(p)
        local mineRow = MarkForYouRef and MarkForYouRef(p)
        if mineRow and p.rows[mineRow] and p.rows[mineRow].y and p.SetScroll then p.SetScroll(p.rows[mineRow].y) end
        local wrongWorld = ((p.pack.world or p.pack.key) == "retail") ~= IsRetailClient()
        if not EnsureGSE() then
            SetMsg(p, RED .. "GSE is not loaded or too old. Install/enable GSE first.|r")
        elseif wrongWorld then
            SetMsg(p, GOLD .. "Note: this pack is for " .. p.pack.name .. " but you are not playing it.|r")
        elseif #(p.updKeys or {}) > 0 then
            SetMsg(p, GOLD .. #p.updKeys .. " sequence(s) have an update.|r " .. DIM .. "Press Update: it replaces only those, nothing else.|r")
        elseif needs > 0 then
            SetMsg(p, GOLD .. needs .. " row(s) can be installed.|r " .. DIM .. "Tick them and press Import Selected.|r")
        else
            SetMsg(p, GREEN .. "Everything here is up to date. Have fun!|r")
        end
        if p.pack.key == "forever_pvp" and not wrongWorld and Ronin.TrinketIssue() then SetMsg(p, GOLD .. Ronin.TrinketIssue() .. "|r") end
    end
end

local SPARKS = {
    { -0.30, -0.28, 0.0 }, { 0.32, -0.18, 0.6 }, { -0.42, 0.10, 1.3 }, { 0.40, 0.22, 1.9 },
    { -0.10, 0.40, 2.5 }, { 0.12, -0.42, 3.1 }, { -0.36, -0.40, 3.8 }, { 0.46, -0.02, 4.4 },
}

local function BuildLogo(parent)
    local box = Ronin.CF("Frame", nil, parent)
    box:SetSize(200, 200)

    local halo = box:CreateTexture(nil, "BACKGROUND", nil, 0)
    halo:SetTexture(MEDIA .. "Spark.tga")
    halo:SetBlendMode("ADD")
    halo:SetVertexColor(0.94, 0.73, 0.36, 0.50)
    halo:SetPoint("CENTER")
    box.halo = halo
    Pulse(halo, 0.35, 0.9, 2.4)

    local logo = box:CreateTexture(nil, "ARTWORK")
    logo:SetTexture(MEDIA .. "Logo.tga")
    logo:SetAllPoints(box)

    local glow = box:CreateTexture(nil, "OVERLAY")
    glow:SetTexture(MEDIA .. "Logo.tga")
    glow:SetBlendMode("ADD")
    glow:SetAllPoints(box)
    Pulse(glow, 0.0, 0.38, 1.9)

    box.sparks = {}
    Float(box, 7, 2.6)
    return box
end

local function LayoutBox(box, size)
    box:SetSize(size, size)
    box.halo:SetSize(size * 1.9, size * 1.9)
    for _, s in ipairs(box.sparks) do
        s.tex:ClearAllPoints()
        s.tex:SetPoint("CENTER", box, "CENTER", s.fx * size, s.fy * size)
    end
end

-- a clickable card on the welcome screen: art + name + version
local function MakeWorldCard(parent, pack)
    local b = Ronin.CF("Button", nil, parent, "BackdropTemplate")
    b:SetSize(230, 104)
    b:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    b:SetBackdropColor(unpack(C.row))
    b:SetBackdropBorderColor(0.25, 0.36, 0.60, 1)
    Ronin.Sheen(b)

    local halo = MakeHalo(b, pack)
    halo:SetSize(130, 130)
    halo:SetPoint("CENTER", b, "LEFT", 54, 0)
    Pulse(halo, 0.4, 1.0, 2.2)

    local art = MakeArt(b, pack, "ARTWORK")
    if pack.art == "W" then
        art:SetSize(62, 62)
        art:SetPoint("CENTER", b, "LEFT", 54, 0)
    else
        art:SetSize(92, 46)
        art:SetPoint("CENTER", b, "LEFT", 54, 0)
    end
    Pulse(art, 0.65, 1.0, 1.8)

    local name = b:CreateFontString(nil, "OVERLAY", FONT_TITLE)
    name:SetPoint("LEFT", b, "LEFT", 112, 10)
    name:SetText((pack.art == "W" and VIOLET or ACCENT) .. pack.name .. "|r")
    local sub = b:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    sub:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -3)
    sub:SetText(DIM .. pack.sub .. "|r")
    local ver = b:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    ver:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -2)
    ver:SetText(DIM .. "V" .. pack.version .. "|r")

    b:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(0.27, 0.69, 1.00, 1)
        self:SetBackdropColor(0.08, 0.13, 0.26, 1)
    end)
    b:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(0.25, 0.36, 0.60, 1)
        self:SetBackdropColor(unpack(C.row))
    end)
    b:SetScript("OnClick", function() ShowPage("roles_" .. pack.key) end)
    return b
end


-- ---------------------------------------------------------------------------
-- Role page: Tank / DPS / Heal (shown after you choose a world)
-- ---------------------------------------------------------------------------

local ROLES = {
    { key = "tank", name = "Tank", role = "TANK",    color = { 0.25, 0.60, 1.00 }, hex = "|cff4da6ff",
      icon = "Interface\\Icons\\Ability_Warrior_DefensiveStance", coords = { 0.0, 0.296875, 0.296875, 0.59375 } },
    { key = "dps",  name = "DPS",  role = "DAMAGER", color = { 1.00, 0.35, 0.30 }, hex = "|cffff7a6b",
      icon = "Interface\\Icons\\Ability_DualWield", coords = { 0.296875, 0.59375, 0.296875, 0.59375 } },
    { key = "heal", name = "Heal", role = "HEALER",  color = { 0.30, 1.00, 0.55 }, hex = "|cff62dc8c",
      icon = "Interface\\Icons\\Spell_Holy_FlashHeal", coords = { 0.296875, 0.59375, 0.0, 0.296875 } },
    -- 5.6: PvP, own picture (two crossed swords, Media\\Swords.tga); WoW: Forever only until the Retail macros exist
    { key = "pvp",  name = "PvP",  color = { 1.00, 0.74, 0.30 }, hex = "|cfff6c469", own = "Swords", world = "forever" },
}

local function RoleReady(pack, role)
    if role.key == "tank" then return true end
    local sp = SUBPACKS[pack.key .. "_" .. role.key]
    return sp ~= nil and next(sp.seqs) ~= nil
end

local function SetRoleIcon(tex, role)
    if role.own then tex:SetTexture(MEDIA .. role.own .. ".tga"); return end
    local ok = false
    if type(GetTexCoordsForRole) == "function" then
        local good, l, r, tp, b = pcall(GetTexCoordsForRole, role.role)
        if good and l then
            tex:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-ROLES")
            tex:SetTexCoord(l, r, tp, b)
            ok = true
        end
    end
    if not ok then
        tex:SetTexture(role.icon)
        tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
end

local function MakeRoleCard(parent, pack, role, page)
    local ready = RoleReady(pack, role)
    local b = Ronin.CF("Button", nil, parent, "BackdropTemplate")
    b:SetSize(200, 236)
    b:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    b:SetBackdropColor(unpack(C.row))
    local r, g, bl = unpack(role.color)
    b.baseBorder = { r * 0.35, g * 0.35, bl * 0.35, 1 }
    b:SetBackdropBorderColor(unpack(b.baseBorder))
    Ronin.Sheen(b)

    local halo = b:CreateTexture(nil, "BACKGROUND")
    halo:SetTexture(MEDIA .. "Spark.tga")
    halo:SetBlendMode("ADD")
    halo:SetVertexColor(r, g, bl, ready and 0.60 or 0.22)
    halo:SetSize(190, 190)
    halo:SetPoint("CENTER", b, "TOP", 0, -86)
    if ready then Pulse(halo, 0.45, 1.0, 2.2) end

    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(92, 92)
    icon:SetPoint("CENTER", b, "TOP", 0, -86)
    SetRoleIcon(icon, role)
    if not ready then
        pcall(icon.SetDesaturated, icon, true)
        icon:SetAlpha(0.55)
    else
        Pulse(icon, 0.80, 1.0, 2.0)
    end

    local name = b:CreateFontString(nil, "OVERLAY", FONT_TITLE)
    name:SetPoint("TOP", b, "TOP", 0, -150)
    name:SetText((ready and role.hex or DIM) .. role.name .. "|r")
    local sub = b:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    sub:SetPoint("TOP", name, "BOTTOM", 0, -6)
    if ready then
        sub:SetText(DIM .. (role.key == "tank" and "Hold the line" or (role.key == "dps" and "Bring the damage" or role.key == "pvp" and "New: battlegrounds, duels" or "Keep them standing")) .. "|r")
    else
        sub:SetText(GOLD .. "More to come|r")
    end

    b:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(r, g, bl, ready and 1 or 0.5)
        if ready then self:SetBackdropColor(0.08, 0.13, 0.26, 1) end
    end)
    b:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(unpack(self.baseBorder))
        self:SetBackdropColor(unpack(C.row))
    end)
    b:SetScript("OnClick", function()
        if ready then
            local target = (role.key == "tank") and pack.key or (pack.key .. "_" .. role.key)
            if UI.pages[target] then ShowPage(target); return end
        end
        page.msg:SetText(GOLD .. role.name .. " macros for " .. pack.name .. " are in the works.|r " .. DIM .. "More to come!|r")
    end)
    return b
end

local function BuildRolePage(inner, pack)
    local page = Ronin.CF("Frame", nil, inner)
    page:SetAllPoints(inner)
    page.fade = FadeIn(page)
    page.roleOf = pack

    local halo = MakeHalo(page, pack)
    halo:SetSize(260, 150)
    halo:SetPoint("TOP", page, "TOP", 0, -8)
    Pulse(halo, 0.35, 0.8, 2.6)
    page.halo = halo

    local art = MakeArt(page, pack, "ARTWORK")
    if pack.art == "W" then art:SetSize(56, 56) else art:SetSize(96, 48) end
    art:SetPoint("TOP", page, "TOP", 0, -26)
    Pulse(art, 0.70, 1.0, 2.0)

    local title = page:CreateFontString(nil, "OVERLAY", FONT_TITLE)
    title:SetPoint("TOP", art, "BOTTOM", 0, -16)
    title:SetText(GOLD .. "How do you want to play?|r")
    local sub = page:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    sub:SetPoint("TOP", title, "BOTTOM", 0, -4)
    sub:SetText(DIM .. "Ronin " .. pack.name .. "  -  " .. pack.sub .. "|r")

    local back = Ronin.CF("Button", nil, page)
    back:SetSize(36, 36)
    back:SetPoint("TOPLEFT", 10, -8)
    back:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
    back:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down")
    back:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    back:SetScript("OnClick", function() ShowPage("welcome") end)

    page.msg = page:CreateFontString(nil, "OVERLAY", FONT_NORMAL)
    page.msg:SetPoint("BOTTOM", page, "BOTTOM", 0, 62)
    page.msg:SetText("")

    page.cards = {}
    for _, role in ipairs(ROLES) do
        if not role.world or role.world == pack.key then page.cards[#page.cards + 1] = MakeRoleCard(page, pack, role, page) end
    end

    local more = page:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    more:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -34, 26)
    more:SetText(DIM .. "Tested in Ronin Simulation, powered by Rust|r")
    Pulse(more, 0.45, 1.0, 2.4)
    return page
end

local function LayoutRoles(page, w, h)
    local n = #page.cards   -- 5.6: three cards on Retail, four on WoW: Forever
    local gap = n > 3 and 14 or 22
    local cw = clamp((w - (n > 3 and 70 or 140)) / n - (n > 3 and 14 or 18), 120, 260)
    local ch = clamp(cw * 1.18, 200, 300)
    local total = n * cw + (n - 1) * gap
    for i, c in ipairs(page.cards) do
        c:SetSize(cw, ch)
        c:ClearAllPoints()
        c:SetPoint("CENTER", page, "CENTER", -total / 2 + cw / 2 + (i - 1) * (cw + gap), -h * 0.04)
    end
end

local function BuildThanks()
    local t = Ronin.CF("Frame", nil, frame, "BackdropTemplate")
    t:SetPoint("TOPLEFT", 14, -14)
    t:SetPoint("BOTTOMRIGHT", -14, 14)
    t:SetFrameLevel(frame:GetFrameLevel() + 30)
    t:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    t:SetBackdropColor(0.027, 0.043, 0.094, 0.985)
    t:SetBackdropBorderColor(unpack(C.gold))
    Ronin.Fights(t, 0.22)
    t:EnableMouse(true)
    t:Hide()
    t.fade = FadeIn(t)

    local mini = t:CreateTexture(nil, "ARTWORK")
    mini:SetTexture(MEDIA .. "Logo.tga")
    mini:SetSize(64, 64)
    mini:SetPoint("TOP", 0, -18)

    local title = t:CreateFontString(nil, "OVERLAY", FONT_TITLE)
    title:SetPoint("TOP", mini, "BOTTOM", 0, -8)
    title:SetText(GOLD .. "Ronin - GSE SUITE|r")

    local body = t:CreateFontString(nil, "OVERLAY", FONT_TEXT)
    body:SetPoint("TOP", title, "BOTTOM", 0, -12)
    body:SetPoint("LEFT", 36, 0); body:SetPoint("RIGHT", -36, 0)
    body:SetJustifyH("CENTER")
    body:SetText(THANKS)
    body:SetSpacing(2)
    t.body = body

    local hint = t:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    hint:SetTextColor(0.62, 0.69, 0.80)
    hint:SetText("Click a box, press Ctrl+C, then paste it in your browser.")

    local prev
    for _, l in ipairs(LINKS) do
        local lab = t:CreateFontString(nil, "OVERLAY", FONT_NORMAL)
        lab:SetText(ACCENT .. l[1] .. "|r")
        lab:SetWidth(64); lab:SetJustifyH("LEFT")

        local eb = Ronin.CF("EditBox", nil, t, "BackdropTemplate")
        eb:SetAutoFocus(false)
        eb:SetFontObject(FONT_SMALLTX)
        eb:SetHeight(26)
        eb:SetTextInsets(8, 8, 0, 0)
        eb:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
        eb:SetBackdropColor(0.020, 0.035, 0.080, 1)
        eb:SetBackdropBorderColor(unpack(C.cyanDim))
        eb:SetText(l[2]); eb:SetCursorPosition(0)
        eb:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
        eb:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        eb:SetScript("OnTextChanged", function(self)
            if self:GetText() ~= l[2] then self:SetText(l[2]); self:HighlightText() end
        end)
        if prev then
            lab:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -10)
        else
            lab:SetPoint("TOPLEFT", body, "BOTTOMLEFT", 40, -22)
        end
        eb:SetPoint("LEFT", lab, "RIGHT", 10, 0)
        eb:SetPoint("RIGHT", t, "RIGHT", -60, 0)
        prev = lab
    end
    hint:SetPoint("TOP", prev, "BOTTOM", 0, -22)
    hint:SetPoint("LEFT", 36, 0); hint:SetPoint("RIGHT", -36, 0)

    local back = MakeButton(t, "Back", 120, 30, true)
    back:SetPoint("BOTTOM", 0, 22)
    back:SetScript("OnClick", function() t:Hide() end)
    return t
end

local function OpenThanks(key)
    if UI.thanks.body then UI.thanks.body:SetText(THANKS_BY[key] or THANKS) end
    UI.thanks:Show(); PlayGroup(UI.thanks.fade)
end

-- one installer page per world
local function BuildInstallPage(inner, pack)
    local page = Ronin.CF("Frame", nil, inner)
    page:SetAllPoints(inner)
    page.fade = FadeIn(page)
    page.pack = pack
    page.rows = {}

    local header = Ronin.CF("Frame", nil, page)
    header:SetPoint("TOPLEFT", 0, 0)
    header:SetPoint("TOPRIGHT", 0, 0)
    header:SetHeight(130)
    pcall(header.SetClipsChildren, header, true)
    page.header = header

    page.halo = MakeHalo(header, pack)
    page.art = MakeArt(header, pack, "ARTWORK")
    Pulse(page.halo, 0.45, 1.0, 2.4)
    Pulse(page.art, 0.70, 1.0, 2.0)
    Float(page.art, 5, 2.8)

    local ver = header:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    ver:SetPoint("BOTTOMLEFT", 16, 8)
    ver:SetText(DIM .. "Ronin " .. pack.name .. "  V" .. pack.version .. "|r")
    if pack.key == "forever_pvp" then   -- 5.6: said honestly, on the page itself
        local first = header:CreateFontString(nil, "OVERLAY", FONT_SMALL)
        first:SetPoint("BOTTOMRIGHT", -16, 8)
        first:SetText(GOLD .. "First PvP of Ronin.|r " .. DIM .. "Send us a battleground log: ron1n.cc/tools|r")
    end

    local back = Ronin.CF("Button", nil, page)
    back:SetSize(36, 36)
    back:SetPoint("TOPLEFT", 10, -8)
    back:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
    back:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down")
    back:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    back:SetScript("OnClick", function() ShowPage("roles_" .. (pack.world or pack.key)) end)

    local sep = page:CreateTexture(nil, "ARTWORK")
    sep:SetColorTexture(0.94, 0.73, 0.36, 0.35)
    sep:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 22, 0)
    sep:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -22, 0)
    sep:SetHeight(1)

    -- the class rows live in a scroll area (mouse wheel), laid out in 2 columns when there are many
    local scroll = Ronin.CF("ScrollFrame", nil, page)
    pcall(scroll.SetClipsChildren, scroll, true)
    local content = Ronin.CF("Frame", nil, scroll)
    content:SetSize(10, 10)
    scroll:SetScrollChild(content)
    scroll:EnableMouseWheel(true)
    page.scroll, page.content, page.maxScroll = scroll, content, 0
    local track = page:CreateTexture(nil, "ARTWORK")
    track:SetColorTexture(0.20, 0.29, 0.50, 0.6)
    local thumb = page:CreateTexture(nil, "OVERLAY")
    thumb:SetColorTexture(0.27, 0.69, 1.00, 0.85)
    page.track, page.thumb = track, thumb
    local function SetScroll(v)
        v = math.max(0, math.min(page.maxScroll or 0, v or 0))
        scroll:SetVerticalScroll(v)
        page.scrollPos = v
        if (page.maxScroll or 0) > 0 and page.trackH then
            local th = math.max(24, page.trackH * page.viewH / (page.viewH + page.maxScroll))
            thumb:SetHeight(th)
            thumb:ClearAllPoints()
            thumb:SetPoint("TOPRIGHT", track, "TOPRIGHT", 0, -((page.trackH - th) * v / page.maxScroll))
        end
    end
    page.SetScroll = SetScroll
    scroll:SetScript("OnMouseWheel", function(_, delta) SetScroll((page.scrollPos or 0) - delta * 60) end)

    for _, g in ipairs(pack.groups) do
        local row = Ronin.CF("Button", nil, content, "BackdropTemplate")
        row:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
        row:SetBackdropColor(unpack(C.row))
        row:SetBackdropBorderColor(unpack(C.edge))
        row.group = g

        local cb = Ronin.CF("CheckButton", nil, row, "UICheckButtonTemplate")
        cb:SetSize(26, 26)
        cb:SetPoint("LEFT", 8, 0)
        cb:SetChecked(true)
        cb:EnableMouse(false)
        row.cb = cb

        local icon = row:CreateTexture(nil, "ARTWORK")
        icon:SetPoint("LEFT", cb, "RIGHT", 8, 0)
        icon:SetTexture(GroupIcon(g))
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        row.icon = icon

        local name = row:CreateFontString(nil, "OVERLAY", FONT_TITLE)
        name:SetPoint("LEFT", icon, "RIGHT", 12, 5)
        name:SetJustifyH("LEFT")
        pcall(name.SetWordWrap, name, false)
        name:SetText(g.color .. g.name .. "|r")
        row.name = name
        local sub = row:CreateFontString(nil, "OVERLAY", FONT_SMALL)
        sub:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2)
        sub:SetJustifyH("LEFT")
        pcall(sub.SetWordWrap, sub, false)
        sub:SetText(DIM .. (g.sub or "") .. "|r")
        row.sub = sub

        local status = row:CreateFontString(nil, "OVERLAY", FONT_SMALL)
        status:SetPoint("RIGHT", -14, 0)
        status:SetJustifyH("RIGHT")
        row.status = status

        local hasTal = false
        for _, key in ipairs(g.seqs) do if Ronin.Meta and Ronin.Meta[key] and Ronin.Meta[key].tal and not Ronin.Meta[key].same then hasTal = true end end
        if hasTal then
            local tb = MakeButton(row, "Talents", 64, 22, false)
            tb:SetPoint("RIGHT", status, "LEFT", -10, 0)
            tb:SetScript("OnClick", function() if Ronin.ShowTalents then Ronin.ShowTalents(g.seqs, g.name .. " talents") end end)
            row.talBtn = tb
        end
        row:SetScript("OnClick", function() cb:SetChecked(not cb:GetChecked()) end)
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", function(_, delta) page.SetScroll((page.scrollPos or 0) - delta * 60) end)
        -- "For you": gold accent bar on the left + a soft gold glow (shown by MarkForYou)
        local fyBar = row:CreateTexture(nil, "OVERLAY")
        fyBar:SetPoint("TOPLEFT", 0, 0); fyBar:SetPoint("BOTTOMLEFT", 0, 0); fyBar:SetWidth(5)
        fyBar:SetColorTexture(0.94, 0.73, 0.36, 1); fyBar:Hide()
        row.fyBar = fyBar
        local fyGlow = row:CreateTexture(nil, "BACKGROUND", nil, 1)
        fyGlow:SetAllPoints(); fyGlow:SetColorTexture(0.94, 0.73, 0.36, 0.10); fyGlow:Hide()
        row.fyGlow = fyGlow
        -- 5.0 (Ron1n, 19 Dec 2026): no row tooltip any more (it showed nothing useful on hover); only the border lights up
        row:SetScript("OnEnter", function(self)
            self:SetBackdropBorderColor(0.27, 0.69, 1.00, 0.9)
        end)
        row:SetScript("OnLeave", function(self)
            if self.forYou then self:SetBackdropBorderColor(unpack(C.gold)) else self:SetBackdropBorderColor(unpack(C.edge)) end
        end)
        page.rows[#page.rows + 1] = row
    end

    -- bottom bar
    local bar = Ronin.CF("Frame", nil, page)
    bar:SetPoint("BOTTOMLEFT", 0, 0)
    bar:SetPoint("BOTTOMRIGHT", 0, 0)
    bar:SetHeight(92)

    page.msg = bar:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    page.msg:SetPoint("BOTTOM", bar, "TOP", 0, 2)

    local importBtn = MakeButton(bar, "Import Selected", 170, 38, true)
    importBtn:SetPoint("BOTTOMRIGHT", -24, 22)
    local updBtn = MakeButton(bar, "Update", 150, 38, false)
    updBtn:SetPoint("RIGHT", importBtn, "LEFT", -18, 0)
    page.updBtn = updBtn
    local allBtn = MakeButton(bar, "Select None", 116, 38, false)
    allBtn:SetPoint("RIGHT", updBtn, "LEFT", -18, 0)
    local thanksBtn = MakeButton(bar, "Thank you", 100, 38, false)
    thanksBtn:SetPoint("BOTTOMLEFT", 24, 22)
    thanksBtn:SetScript("OnClick", function() OpenThanks(pack.world or pack.key) end)

    local owBtn = MakeButton(bar, "", 130, 38, false)
    owBtn:SetPoint("LEFT", thanksBtn, "RIGHT", 18, 0)
    owBtn:SetScript("OnClick", function()
        overwrite = not overwrite
        for _, b in ipairs(owButtons) do
            b.label:SetText("Overwrite: " .. (overwrite and (GREEN .. "ON|r") or (RED .. "OFF|r")))
        end
    end)
    owBtn.label:SetText("Overwrite: " .. (overwrite and (GREEN .. "ON|r") or (RED .. "OFF|r")))
    owButtons[#owButtons + 1] = owBtn

    allBtn:SetScript("OnClick", function()
        local any = false
        for _, r in ipairs(page.rows) do if r.cb:GetChecked() then any = true end end
        for _, r in ipairs(page.rows) do r.cb:SetChecked(not any) end
        allBtn.label:SetText(any and "Select All" or "Select None")
    end)

    -- Update: replaces ONLY the sequences whose Ronin version changed (always with overwrite).
    -- Sequences you edited yourself in GSE and new rows you never imported are left alone.
    updBtn:SetScript("OnClick", function()
        if not EnsureGSE() then
            SetMsg(page, RED .. "GSE is not loaded or too old.|r"); return
        end
        if InCombatLockdown() then
            SetMsg(page, RED .. "Leave combat first.|r"); return
        end
        RefreshStatus(page)
        local keys = page.updKeys or {}
        if #keys == 0 then
            SetMsg(page, GREEN .. "Everything here is up to date. Have fun!|r"); return
        end
        -- 4.4.3: a sequence that only needs the level range: fix GSE's stored copy (no import dialog)
        local lvl = {}
        for _, key in ipairs(keys) do if StatusOf(key) == "level" then lvl[#lvl + 1] = key end end
        if #lvl > 0 then
            local nfix, rest = Ronin.FixLevel(lvl)
            local skip = {}
            for _, key in ipairs(lvl) do skip[key] = true end
            for _, key in ipairs(rest) do skip[key] = nil end
            local left = {}
            for _, key in ipairs(keys) do if not skip[key] then left[#left + 1] = key end end
            keys = left
            if #keys == 0 then
                SetMsg(page, GREEN .. "Level range set for " .. nfix .. " sequence(s).|r " .. DIM .. "Type /reload so GSE reads it.|r")
                RefreshStatus(page); return
            end
        end
        -- 4.6: sequences GSE already has are replaced in GSE's own store (no merge, no doubles); the rest is imported
        local before = Snapshot(keys)
        local nrep, rest = Ronin.ReplaceStored(keys)
        if nrep > 0 then
            local isRest = {}
            for _, k in ipairs(rest) do isRest[k] = true end
            local repl = {}
            for _, k in ipairs(keys) do if not isRest[k] then repl[#repl + 1] = k end end
            RecordImport(repl, before)
            keys = rest
            if #keys == 0 then
                SetMsg(page, GREEN .. "Updated " .. nrep .. " sequence(s).|r " .. GOLD .. "Type /reload|r " .. DIM .. "so GSE reads them. Your binds stay the same.|r")
                Ronin.needReload = true
                Print(GREEN .. "Updated " .. nrep .. " sequence(s) in place.|r Type |cffffffff/reload|r so GSE reads them. Your binds stay the same.")
                RefreshStatus(page); return
            end
        end
        local ok, err = Ronin.InstallBatch(keys, true, pack.regkey)
        if ok then
            RecordImport(keys, before)
            AfterImportCheck(keys)
            SetMsg(page, GREEN .. "Updated " .. (#keys + nrep) .. " sequence(s).|r " .. DIM .. (nrep > 0 and "Type /reload so GSE reads them. " or "GSE saves them in a few seconds. ") .. "Your binds stay the same.|r")
            Print(GREEN .. "Updated " .. (#keys + nrep) .. " sequence(s).|r" .. (nrep > 0 and " Type |cffffffff/reload|r." or ""))
            RefreshStatus(page)
            if type(C_Timer) == "table" and C_Timer.After then
                C_Timer.After(9, function() RefreshStatus(page) end)
                C_Timer.After(20, function() RefreshStatus(page) end)
            end
        else
            SetMsg(page, RED .. "Update failed: " .. tostring(err) .. "|r")
            Print(RED .. "Update failed: " .. tostring(err))
        end
    end)

    -- 5.4: the Import Selected code is page.doImport, so Quick Start imports exactly the same way
    page.doImport = function()
        if not EnsureGSE() then
            SetMsg(page, RED .. "GSE is not loaded or too old.|r"); return
        end
        if InCombatLockdown() then
            SetMsg(page, RED .. "Leave combat first.|r"); return
        end
        local selected = {}
        for _, r in ipairs(page.rows) do
            if r.cb:GetChecked() then
                for _, key in ipairs(r.group.seqs) do
                    if overwrite or StatusOf(key) == "none" then selected[#selected + 1] = key end
                end
            end
        end
        if #selected == 0 then
            SetMsg(page, DIM .. "Nothing to import (tick a row, or turn Overwrite ON to replace).|r"); return
        end
        local before = Snapshot(selected)
        -- 4.6: Overwrite ON replaces GSE's stored copy in place (no merge window, no doubles, binds stay)
        local nrep = 0
        if overwrite then
            local rest
            nrep, rest = Ronin.ReplaceStored(selected)
            if nrep > 0 then
                local isRest = {}
                for _, k in ipairs(rest) do isRest[k] = true end
                local repl = {}
                for _, k in ipairs(selected) do if not isRest[k] then repl[#repl + 1] = k end end
                RecordImport(repl, before)
                selected = rest
                if #selected == 0 then
                    SetMsg(page, GREEN .. "Replaced " .. nrep .. " sequence(s).|r " .. GOLD .. "Type /reload|r " .. DIM .. "so GSE reads them. Your binds stay the same.|r")
                    Ronin.needReload = true
                    Print(GREEN .. "Replaced " .. nrep .. " sequence(s) in place.|r Type |cffffffff/reload|r so GSE reads them.")
                    RefreshStatus(page); return
                end
            end
        end
        local ok, err = Ronin.InstallBatch(selected, overwrite, pack.regkey)
        if ok then
            SetMsg(page, GREEN .. "Imported " .. (#selected + nrep) .. " sequence(s).|r " .. DIM .. (nrep > 0 and "Type /reload so GSE reads the replaced ones. " or "") .. "Bind them in GSE and place the macro on your bar.|r")
            Print(GREEN .. "Imported " .. #selected .. " sequence(s).|r Bind them in GSE.")
            RecordImport(selected, before)
            AfterImportCheck(selected)
            RefreshStatus(page)
            if type(C_Timer) == "table" and C_Timer.After then
                C_Timer.After(9, function() RefreshStatus(page) end)
                C_Timer.After(20, function() RefreshStatus(page) end)
            end
        else
            SetMsg(page, RED .. "Import failed: " .. tostring(err) .. "|r")
            Print(RED .. "Import failed: " .. tostring(err))
        end
    end
    importBtn:SetScript("OnClick", function() page.doImport() end)
    page.importBtn = importBtn

    return page
end

local function LayoutInstall(page, w, h)
    local headerH = (#page.rows > 8) and clamp(h * 0.17, 96, 150) or clamp(h * 0.27, 112, 210)   -- long lists: smaller header
    page.header:SetHeight(headerH)
    local hs = headerH - 20
    page.art:ClearAllPoints(); page.halo:ClearAllPoints()
    page.art:SetPoint("CENTER", page.header, "CENTER", 0, 2)
    page.halo:SetPoint("CENTER", page.header, "CENTER", 0, 2)
    if page.art.ratio == 2 then
        page.art:SetSize(hs * 3.0, hs * 1.5)
        page.halo:SetSize(hs * 3.4, hs * 2.0)
    else
        page.art:SetSize(hs * 0.95, hs * 0.95)
        page.halo:SetSize(hs * 2.0, hs * 2.0)
    end

    local rows = page.rows
    local n = #rows
    local top = headerH + 10
    local bottom = 112                       -- buttons + the message line stay free
    local viewH = math.max(80, h - top - bottom)
    local gap, colGap = 6, 10
    -- 5.4.1: two columns only when every name fits next to the Talents button and the status, otherwise one wide column
    local hasTal = false
    for _, r in ipairs(rows) do if r.talBtn then hasTal = true end end
    local needW = hasTal and (98 + 118 + 74 + 236) or (98 + 118 + 258)
    local cols = (n > 4 and (w - 58 - colGap) / 2 >= needW) and 2 or 1
    local perCol = math.ceil(n / cols)
    local rh = clamp(viewH / perCol - gap, 44, 56)
    local contentH = perCol * (rh + gap) - gap
    local viewW = w - 44 - 14                -- 22 px margins, 14 px for the scroll bar
    local colW = (viewW - (cols - 1) * colGap) / cols

    page.scroll:ClearAllPoints()
    local offY = (contentH < viewH) and (viewH - contentH) / 2 or 0
    page.scroll:SetPoint("TOPLEFT", page, "TOPLEFT", 22, -(top + offY))
    page.scroll:SetSize(viewW, math.min(viewH, contentH))
    page.content:SetSize(viewW, contentH)
    page.viewH = math.min(viewH, contentH)
    page.maxScroll = math.max(0, contentH - viewH)

    page.track:ClearAllPoints()
    page.track:SetPoint("TOPRIGHT", page, "TOPRIGHT", -22, -top)
    page.track:SetSize(4, viewH)
    page.trackH = viewH
    page.thumb:SetWidth(4)
    if page.maxScroll > 0 then page.track:Show(); page.thumb:Show() else page.track:Hide(); page.thumb:Hide() end

    local nameFont = (cols == 2) and FONT_NORMAL or FONT_TITLE
    for i, r in ipairs(rows) do
        local c = (i - 1) % cols                       -- row by row: left, right, then the next line (reads well with the scroll)
        local k = math.floor((i - 1) / cols)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", page.content, "TOPLEFT", c * (colW + colGap), -(k * (rh + gap)))
        r.y = k * (rh + gap)
        r:SetSize(colW, rh)
        r.icon:SetSize(rh - 12, rh - 12)
        r.name:SetFontObject(nameFont)
        local textW = colW - (8 + 26 + 8 + (rh - 12) + 12) - 118 - (r.talBtn and 74 or 0)   -- room left of the status text (and the Talents button)
        r.name:SetWidth(textW)
        r.sub:SetWidth(textW)
    end
    page.SetScroll(page.scrollPos or 0)
end

local function Layout()
    if not frame then return end
    local w, h = frame:GetWidth() - (Ronin.SIDE or 0), frame:GetHeight()

    -- welcome: logo on the left of centre, two world cards on the right
    local ls = clamp(math.min((w - 300) * 0.80, h * 0.56), 150, 440)
    LayoutBox(UI.wlogo, ls)
    UI.wlogo:ClearAllPoints()
    UI.wlogo:SetPoint("CENTER", UI.welcome, "CENTER", -125, h * 0.05)

    for _, p in pairs(UI.pages) do
        if p.pack then LayoutInstall(p, w - 12, h - 12) end   -- 5.4.1: the page is 12 px smaller than the window
        if p.roleOf then LayoutRoles(p, w, h) end
    end
end

local function CreateFrameUI()
    if frame then return frame end

    frame = Ronin.CF("Frame", "RoninFrame", UIParent, "BackdropTemplate")
    frame:SetSize(840 + (Ronin.SIDE or 0), 620)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true)
    frame:SetResizable(true)
    frame:EnableMouse(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 2 })
    frame:SetBackdropColor(unpack(C.bg))
    frame:SetBackdropBorderColor(unpack(C.gold))
    tinsert(UISpecialFrames, "RoninFrame") -- Esc closes it

    if frame.SetResizeBounds then
        frame:SetResizeBounds(780 + (Ronin.SIDE or 0), 540, 1200 + (Ronin.SIDE or 0), 900)
    else
        if frame.SetMinResize then frame:SetMinResize(780 + (Ronin.SIDE or 0), 540) end
        if frame.SetMaxResize then frame:SetMaxResize(1200 + (Ronin.SIDE or 0), 900) end
    end

    local inner = Ronin.CF("Frame", nil, frame, "BackdropTemplate")
    inner:SetPoint("TOPLEFT", 6, -6)
    inner:SetPoint("BOTTOMRIGHT", -6, 6)
    inner:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    inner:SetBackdropColor(0.020, 0.030, 0.070, 0.55)
    inner:SetBackdropBorderColor(0.16, 0.42, 0.70, 0.40)
    Ronin.Fights(inner, 0.16)   -- 5.4: behind every page
    -- 26 Dec 2026 (Ron1n: "like the client, everywhere"): the way through Ronin on the left, the living sky behind every page
    if Ronin.BuildSide then
        if Ronin.Sky then Ronin.Sky(inner) end
        local all = inner
        inner = Ronin.CF("Frame", nil, all); inner:SetPoint("TOPLEFT", Ronin.SIDE, 0); inner:SetPoint("BOTTOMRIGHT", 0, 0)
        UI.side = Ronin.BuildSide(all, ShowPage)
    end

    local close = MakeButton(frame, "X", 24, 24, false)
    close:SetPoint("TOPRIGHT", -12, -12)
    close:SetFrameLevel(frame:GetFrameLevel() + 20)
    close:SetScript("OnClick", function() frame:Hide() end)

    ---------------------------------------------------------------- WELCOME
    local welcome = Ronin.CF("Frame", nil, inner)
    welcome:SetAllPoints(inner)
    welcome.fade = FadeIn(welcome)
    UI.welcome = welcome
    UI.pages.welcome = welcome

    local wf = Ronin.Fights(welcome, 0.80)   -- 5.4: strong on the welcome screen, slowly breathing
    Pulse(wf, 0.55, 0.95, 3.2)
    UI.wlogo = BuildLogo(welcome)

    -- 5.4: the badge of the new simulator
    local rust = Ronin.CF("Frame", nil, welcome, "BackdropTemplate")
    rust:SetSize(176, 24)
    rust:SetPoint("BOTTOM", welcome, "BOTTOM", -125, 108)
    rust:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    rust:SetBackdropColor(0.94, 0.73, 0.36, 1)
    rust:SetBackdropBorderColor(1.00, 0.85, 0.54, 1)
    Ronin.Sheen(rust)
    local rtxt = rust:CreateFontString(nil, "OVERLAY", FONT_NORMAL)
    rtxt:SetPoint("CENTER", 0, 0)
    rtxt:SetText("Powered by Rust")
    rtxt:SetTextColor(0.027, 0.043, 0.094)
    UI.rustBadge = rust

    local wtitle = welcome:CreateFontString(nil, "OVERLAY", FONT_TITLE)
    wtitle:SetPoint("BOTTOM", welcome, "BOTTOM", -125, 78)
    wtitle:SetText(ACCENT .. "Welcome to Ronin|r")
    local wsub = welcome:CreateFontString(nil, "OVERLAY", FONT_TEXT)
    wsub:SetPoint("TOP", wtitle, "BOTTOM", 0, -6)
    wsub:SetText(GOLD .. "The first GSE add-on with its own simulator|r " .. DIM .. " -  V" .. ADDON_VERSION .. "|r")

    local cardForever = MakeWorldCard(welcome, PACKS.forever)
    local cardRetail  = MakeWorldCard(welcome, PACKS.retail)
    cardRetail:SetPoint("RIGHT", welcome, "RIGHT", -30, -62)
    cardForever:SetPoint("RIGHT", welcome, "RIGHT", -30, 62)

    local pick = welcome:CreateFontString(nil, "OVERLAY", FONT_NORMAL)
    pick:SetPoint("BOTTOM", cardForever, "TOP", 0, 10)
    pick:SetText(GOLD .. "Where do you play today?|r")
    -- 5.4 (Ron1n, 21 Dec 2026): Quick Start, the macro for your character in one click
    local wquick = MakeButton(welcome, "Quick Start", 220, 38, true)
    wquick:SetPoint("TOP", cardRetail, "BOTTOM", 0, -16)
    wquick:SetScript("OnClick", function() Ronin.QuickStart() end)
    local qhint = welcome:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    qhint:SetPoint("TOP", wquick, "BOTTOM", 0, -5)
    qhint:SetText(DIM .. "Your macro, one click, ready to play|r")
    UI.quickBtn = wquick

    local skip = Ronin.CF("CheckButton", nil, welcome, "UICheckButtonTemplate")
    skip:SetSize(24, 24)
    skip:SetPoint("BOTTOMLEFT", 20, 18)
    skip:SetChecked(DB.skipWelcome and true or false)
    skip:SetScript("OnClick", function(self) DB.skipWelcome = self:GetChecked() and true or false end)
    local skipTxt = welcome:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    skipTxt:SetPoint("LEFT", skip, "RIGHT", 4, 1)
    skipTxt:SetTextColor(0.62, 0.69, 0.80)
    skipTxt:SetText("Skip this screen next time")

    -- 26 Dec 2026 (Ron1n): Report, News, Thank you and the chat button are gone from here, all of it stands on the left. The gold NEW mark too.
    Ronin.NewsBadge = function()
        local n = Ronin.Side and Ronin.Side.items.news
        if n and n.new then n.new:SetShown(Ronin.NewsUnseen() and true or false) end
    end

    if Ronin.BuildHome then   -- prototype: the new first page (Home.lua); this old page is "All classes and specs" there
        UI.pages.home = Ronin.BuildHome(inner)
        UI.pages.links = Ronin.BuildLinks(inner)
        UI.pages.guide = Ronin.BuildGuide(inner)
        local bk = MakeButton(welcome, "Back", 80, 30, true)
        bk:SetPoint("TOPLEFT", 16, -14)
        bk:SetScript("OnClick", function() ShowPage("home") end)
        if Ronin.BuildSide then bk:Hide() end   -- Home stands on the left
        skip:Hide(); skipTxt:Hide()
    end
    ---------------------------------------------------------------- INSTALLER PAGES
    UI.pages.roles_retail  = BuildRolePage(inner, PACKS.retail)
    UI.pages.roles_forever = BuildRolePage(inner, PACKS.forever)
    UI.pages.retail  = BuildInstallPage(inner, PACKS.retail)
    UI.pages.forever = BuildInstallPage(inner, PACKS.forever)
    for sk, sp in pairs(SUBPACKS) do
        if next(sp.seqs) ~= nil then UI.pages[sk] = BuildInstallPage(inner, sp) end
    end

    UI.thanks = BuildThanks()

    ---------------------------------------------------------------- RESIZE GRIP
    local grip = Ronin.CF("Button", nil, frame)
    grip:SetSize(20, 20)
    grip:SetPoint("BOTTOMRIGHT", -3, 3)
    grip:SetFrameLevel(frame:GetFrameLevel() + 40)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetScript("OnMouseDown", function() frame:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function() frame:StopMovingOrSizing() Layout() end)

    frame:SetScript("OnSizeChanged", Layout)
    frame:SetScript("OnShow", function()
        Layout()
        if UI.wanted then
            ShowPage(UI.wanted); UI.wanted = nil
        elseif UI.pages.home then
            ShowPage("home")
        elseif DB.skipWelcome then
            local last = DB.last
            if not (last and UI.pages[last]) then last = IsRetailClient() and "roles_retail" or "roles_forever" end
            ShowPage(last)
        else
            ShowPage("welcome")
        end
        -- 4.6: the first time ever, the short guide opens next to the installer
        if not UI.pages.home and not DB.guideSeen and Ronin.ShowGuide and not frame.guideOpening then Ronin.ShowGuide(1) end
    end)
    Layout()
    frame:Hide()
    return frame
end

Ronin.Kit = { Print = function(t) Print(t) end, DB = function() return DB end, frame = function() return frame end, C = C, WHITE = WHITE, MEDIA = MEDIA, VERSION = ADDON_VERSION, F_BOLD = F_BOLD, F_MED = F_MED,
    Font = RoninFont, MakeButton = MakeButton, FadeIn = FadeIn, ShowPage = ShowPage, IsRetail = IsRetailClient, EnsureGSE = EnsureGSE, PACKS = PACKS, PACK_OF = PACK_OF,
    Snapshot = Snapshot, RecordImport = RecordImport, AfterImportCheck = AfterImportCheck }
local function Toggle(which)
    local f = CreateFrameUI()
    if which then
        UI.wanted = which
        if f:IsShown() then ShowPage(which) else f:Show() end
        return
    end
    if f:IsShown() then f:Hide() else f:Show() end
end

local function Debug()
    Print("GSE: " .. GSEVersionText())
    Print("FindSequenceId=" .. tostring(type(GSE) == "table" and type(GSE.FindSequenceId)) ..
        "  GetSequence=" .. tostring(type(GSE) == "table" and type(GSE.GetSequence)) ..
        "  Library=" .. tostring(type(GSE) == "table" and type(GSE.Library)) ..
        "  GSEStore=" .. tostring(type(GSEStore)) .. "  GSESequences=" .. tostring(type(GSESequences)))
    local n = 0
    for key in pairs(Ronin.Sequences) do
        if n >= 3 then break end
        local found, lib = Lookup(key)
        Print(key .. ": found=" .. tostring(found) .. " decoded=" .. tostring(lib ~= nil) ..
            " status=" .. tostring((StatusOf(key))) .. " fp=" .. tostring(Fingerprint(lib)) ..
            " pkg=" .. tostring(Fingerprint(Ronin.Sequences[key])))
        n = n + 1
    end
end

-- ---------------------------------------------------------------------------
-- Ronin tools (4.4): /ronin check, Copy talents, "for you" rows, /ronin report
-- Ronin.Meta (Data_Meta.lua): per Retail sequence the hero tree, the talent import strings and the
-- spells the build needs. Forever: the spells of the version for your level are read from the macro.
-- ---------------------------------------------------------------------------

local META = Ronin.Meta or {}

local function PlayerSpec()
    if type(GetSpecialization) ~= "function" then return nil end
    local ok, idx = pcall(GetSpecialization)
    if not ok or not idx then return nil end
    local ok2, id, name = pcall(GetSpecializationInfo, idx)
    if ok2 then return id, name end
end

local function PlayerHero()
    if type(C_ClassTalents) ~= "table" or type(C_ClassTalents.GetActiveHeroTalentSpec) ~= "function" then return nil end
    local ok, sub = pcall(C_ClassTalents.GetActiveHeroTalentSpec)
    if not ok or not sub then return nil end
    -- the id of the hero tree is the same in every client language (the name is not)
    if Ronin.HERO_NAMES and Ronin.HERO_NAMES[sub] then return Ronin.HERO_NAMES[sub] end
    if type(C_Traits) == "table" and type(C_Traits.GetSubTreeInfo) == "function" and type(C_ClassTalents.GetActiveConfigID) == "function" then
        local okc, cfg = pcall(C_ClassTalents.GetActiveConfigID)
        if okc and cfg then
            local oki, info = pcall(C_Traits.GetSubTreeInfo, cfg, sub)
            if oki and type(info) == "table" and info.name then return info.name end
        end
    end
end

local function LoadoutString()
    if type(C_ClassTalents) ~= "table" or type(C_Traits) ~= "table" then return nil end
    if type(C_ClassTalents.GetActiveConfigID) ~= "function" or type(C_Traits.GenerateImportString) ~= "function" then return nil end
    local ok, cfg = pcall(C_ClassTalents.GetActiveConfigID)
    if not ok or not cfg then return nil end
    local ok2, s = pcall(C_Traits.GenerateImportString, cfg)
    if ok2 then return s end
end

-- is this spell (name or spell ID) known by your character right now?
local function Known(spell)
    local id = tonumber(spell)
    if id == 1229376 then return true end      -- the Single-Button Assistant hides in the spellbook of every Retail character: never "not learned"
    if not id then
        if type(C_Spell) == "table" and type(C_Spell.GetSpellInfo) == "function" then
            local ok, info = pcall(C_Spell.GetSpellInfo, spell)
            if not ok or type(info) ~= "table" then return false end
            id = info.spellID
        elseif type(GetSpellInfo) == "function" then
            local r = { pcall(GetSpellInfo, spell) }
            if not r[1] or not r[2] then return false end
            id = r[8]
            if not id then return true end
        else
            return nil
        end
    end
    if not id then return false end
    if type(IsPlayerSpell) == "function" then
        local ok, v = pcall(IsPlayerSpell, id); if ok and v then return true end
    end
    if type(IsSpellKnownOrOverridesKnown) == "function" then
        local ok, v = pcall(IsSpellKnownOrOverridesKnown, id); if ok and v then return true end
    end
    if type(IsSpellKnown) == "function" then
        local ok, v = pcall(IsSpellKnown, id); if ok and v then return true end
    end
    if type(C_SpellBook) == "table" and type(C_SpellBook.IsSpellKnown) == "function" then
        local ok, v = pcall(C_SpellBook.IsSpellKnown, id); if ok and v then return true end
    end
    -- 5.7.2 (a level 46 Warrior with a German client read "Not learned yet: Demoralisierender Ruf" while casting it): the higher ranks have another name
    -- there, "Demoralisierungsruf", so the name finds nothing. We ask for every rank by its number.
    if not IsRetailClient() and type(IsPlayerSpell) == "function" then
        for _, r in ipairs((Ronin.RANKIDS or {})[id] or {}) do
            local ok, v = pcall(IsPlayerSpell, r); if ok and v then return true end
        end
    end
    -- 4.8: WoW: Forever spells have ranks: after rank 2 the rank-1 ID our macro uses is no longer "known" (Ron1n's
    -- /ronin check said Seal of Righteousness "not learned" at 22). The spellbook lookup by NAME finds any rank.
    if not IsRetailClient() and type(GetSpellInfo) == "function" then
        local ok, name = pcall(GetSpellInfo, id)
        if ok and type(name) == "string" and name ~= "" then
            local r = { pcall(GetSpellInfo, name) }
            if r[1] and r[2] then return true end
        end
    end
    -- 5.7: the same for clients that only have C_Spell (a level 57 Druid read "Not learned yet: Claw, Rake, Rip" while casting them):
    -- a name finds a spell only when it stands in your spellbook, with any rank
    -- 5.7.2: on Retail too. A Fire Mage read "Spells missing: Flamestrike" while the log shows him casting it, number 2120, as in our macro
    if type(C_Spell) == "table" and type(C_Spell.GetSpellInfo) == "function" then
        local ok, info = pcall(C_Spell.GetSpellInfo, id)
        if ok and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then
            local ok2, mine = pcall(C_Spell.GetSpellInfo, info.name)
            if ok2 and type(mine) == "table" and mine.spellID then return true end
        end
    end
    return false
end
Ronin.Known = Known

-- 5.7: WoW's own Self Cast Key. On Alt (or Ctrl, Shift) the game casts on YOU while the key is held, so the macro's spell for an enemy does nothing.
function Ronin.SelfCastKey()
    if type(GetModifiedClick) ~= "function" then return nil end
    local ok, k = pcall(GetModifiedClick, "SELFCAST")
    if ok and type(k) == "string" and k ~= "" and k:upper() ~= "NONE" then return k:upper() end
    return nil
end

-- spells used by one macro text (names or IDs), conditions and resets removed
local function MacroSpells(text, out, seen)
    for line in tostring(text):gmatch("[^\n]+") do
        local cmd, body = line:match("^%s*/(%a+)%s+(.*)$")
        if cmd == "cast" or cmd == "castsequence" or cmd == "use" then
            for rawClause in (body .. ";"):gmatch("([^;]*);") do
                local clause = rawClause:gsub("%b[]", ""):gsub("^%s*reset=%S+%s*", "")
                local parts = {}
                if cmd == "castsequence" then
                    for p in clause:gmatch("[^,]+") do parts[#parts + 1] = p end
                else
                    parts[1] = clause
                end
                for _, raw in ipairs(parts) do
                    local p = raw:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^!", ""):gsub("%s%s+", " ")
                    if p ~= "" and p:lower() ~= "null" and not seen[p] and not (cmd == "use" and tonumber(p) and tonumber(p) < 20) then
                        seen[p] = true; out[#out + 1] = p
                    end
                end
            end
        end
    end
end
local function VersionSpells(seq, label)
    local out, seen = {}, {}
    local function walk(t)
        if type(t) ~= "table" then return end
        if type(t.macro) == "string" then MacroSpells(t.macro, out, seen) end
        for k, v in pairs(t) do if type(v) == "table" then walk(v) end end
    end
    for _, v in pairs(seq.Versions or {}) do
        if v.Label == label then walk(v) end
    end
    return out
end
Ronin.MacroSpells = MacroSpells

local FOREVER_CLASS = { WARRIOR = "Warrior", PALADIN = "Paladin", DRUID = "Druid", SHAMAN = "Shaman", WARLOCK = "Warlock",
    MAGE = "Mage", HUNTER = "Hunter", PRIEST = "Priest", ROGUE = "Rogue" }

-- WoW: Forever: your talent tree decides the macro (tab order of the talent window)
local FOREVER_TREES = {
    PALADIN = { { "Holy", "RoninFHeal_Paladin" }, { "Protection", "RoninForever_Paladin" }, { "Retribution", "RoninFDPS_Paladin_Ret" } },
    WARRIOR = { { "Arms", "RoninFDPS_Warrior" }, { "Fury", "RoninFDPS_Warrior_Fury" }, { "Protection", "RoninForever_Warrior" } },
    DRUID   = { { "Balance", "RoninFDPS_Druid_Balance" }, { "Feral", "RoninForever_Druid", "RoninFDPS_Druid_Cat" }, { "Restoration", "RoninFHeal_Druid" } },
    SHAMAN  = { { "Elemental", "RoninFDPS_Shaman_Ele" }, { "Enhancement", "RoninFDPS_Shaman_Enh" }, { "Restoration", "RoninFHeal_Shaman" } },
    PRIEST  = { { "Discipline", "RoninFHeal_Priest" }, { "Holy", "RoninFHeal_Priest" }, { "Shadow", "RoninFDPS_Priest" } },
    MAGE    = { { "Arcane", "RoninFDPS_Mage_Arcane" }, { "Fire", "RoninFDPS_Mage_Fire" }, { "Frost", "RoninFDPS_Mage_Frost" } },
    WARLOCK = { { "Affliction", "RoninFDPS_Warlock_Aff" }, { "Demonology", "RoninFDPS_Warlock_Demo" }, { "Destruction", "RoninFDPS_Warlock_Destro" } },
    HUNTER  = { { "Beast Mastery", "RoninFDPS_Hunter" }, { "Marksmanship", "RoninFDPS_Hunter_MM" }, { "Survival", "RoninFDPS_Hunter_Surv" } },
    ROGUE   = { { "Assassination", "RoninFDPS_Rogue_Assassin" }, { "Combat", "RoninFDPS_Rogue_Combat" }, { "Subtlety", "RoninFDPS_Rogue_Subtlety" } },
}
-- 5.6: the PvP macro of the same tree
Ronin.PVP_OF = { RoninFDPS_Paladin_Ret = "Paladin_Ret", RoninFDPS_Warrior = "Warrior_Arms", RoninFDPS_Warrior_Fury = "Warrior_Fury",
    RoninFDPS_Druid_Balance = "Druid_Balance", RoninFDPS_Druid_Cat = "Druid_Cat", RoninFDPS_Shaman_Ele = "Shaman_Ele", RoninFDPS_Shaman_Enh = "Shaman_Enh",
    RoninFDPS_Priest = "Priest_Shadow", RoninFDPS_Mage_Arcane = "Mage_Arcane", RoninFDPS_Mage_Fire = "Mage_Fire", RoninFDPS_Mage_Frost = "Mage_Frost",
    RoninFDPS_Warlock_Aff = "Warlock_Aff", RoninFDPS_Warlock_Demo = "Warlock_Demo", RoninFDPS_Warlock_Destro = "Warlock_Destro",
    RoninFDPS_Hunter = "Hunter_BM", RoninFDPS_Hunter_MM = "Hunter_MM", RoninFDPS_Hunter_Surv = "Hunter_Surv",
    RoninFDPS_Rogue_Assassin = "Rogue_Assassin", RoninFDPS_Rogue_Combat = "Rogue_Combat", RoninFDPS_Rogue_Subtlety = "Rogue_Subtlety" }
-- WoW: Forever: spells our macros use as runes / Forever spells (the macro skips them when you do not have them).
-- Talents are found in the game itself (your talent window), so this list stays short.
local FOREVER_RUNE = {
    -- 28 Dec 2026 (a level 60 Rogue read "Learn at your class trainer: Adrenaline Rush"): these are talents, no trainer has them
    [13750] = true, [12042] = true, [19574] = true, [13877] = true, [11129] = true, [12809] = true, [20216] = true, [1238122] = true, [16511] = true, [24858] = true, [14251] = true, [19028] = true, [17364] = true, [1317257] = true, [12292] = true, [15286] = true,
    [402927] = true, [407995] = true, [1316697] = true, [412758] = true, [400574] = true, [1326079] = true,
    [401502] = true, [402174] = true, [401859] = true, [408120] = true, [1322605] = true, [1293241] = true, [408521] = true,
    [425336] = true, [16166] = true, [408341] = true, [1328617] = true, [1311606] = true,
    [1310222] = true, [18223] = true, [1312002] = true, [12328] = true, [19577] = true, [14278] = true,   -- 5.6: talents in the PvP macros
    ["Arcane Blast"] = true, ["Frostfire Bolt"] = true, ["Penance"] = true, ["Circle of Healing"] = true,
    ["Prayer of Mending"] = true, ["Riptide"] = true, ["Lifebloom"] = true, ["Incinerate"] = true, ["Fire Nova"] = true,
    ["Bane of Agony"] = true, ["Wrack"] = true, ["Lightning Mastery"] = true, ["Rage of the Farseer"] = true,
    ["Shifting Power"] = true, ["Summon Hawk"] = true, ["Hammer of the Righteous"] = true, ["Arcane Wrath"] = true,
    ["Shoot"] = true, ["Auto Shot"] = true, ["Devouring Plague"] = true,
}
-- names of every talent of your class (talent window), read once per check
local function ForeverTalentNames()
    local set = {}
    if type(GetTalentInfo) ~= "function" then return set end
    local tabs = (type(GetNumTalentTabs) == "function" and GetNumTalentTabs()) or 3
    for t = 1, tabs do
        local n = (type(GetNumTalents) == "function" and GetNumTalents(t)) or 30
        for i = 1, n do
            local ok, name = pcall(GetTalentInfo, t, i)
            if ok and type(name) == "string" then set[name] = true end
        end
    end
    -- rune names, when the client has runes
    if type(C_Engraving) == "table" and type(C_Engraving.GetRuneCategories) == "function" then
        local ok, cats = pcall(C_Engraving.GetRuneCategories, false, false)
        if ok and type(cats) == "table" then
            for _, c in ipairs(cats) do
                local ok2, runes = pcall(C_Engraving.GetRunesForCategory, c, false)
                if ok2 and type(runes) == "table" then
                    for _, r in ipairs(runes) do if r and r.name then set[r.name] = "r" end end
                end
            end
        end
    end
    return set
end
local function ForeverSpellInfo(sp, name, talents)
    if FOREVER_RUNE[tonumber(sp) or sp] or (name and FOREVER_RUNE[name]) then return "r" end
    if name and talents and talents[name] then return "t" end
    return nil
end
-- your main talent tree in WoW: Forever: index, name, points (nil before the first talent point)
local function ForeverTree()
    local classTag = type(UnitClass) == "function" and select(2, UnitClass("player"))
    local trees = FOREVER_TREES[classTag or ""]
    if not trees then return nil end
    -- 4.4.4: on WoW: Forever the old tab API may be missing entirely: then go straight to C_Traits (below)
    local n = (type(GetTalentTabInfo) == "function") and ((type(GetNumTalentTabs) == "function" and GetNumTalentTabs()) or 3) or 0
    local best, bestPts = nil, 0
    for i = 1, math.min(n, 3) do
        local r = { pcall(GetTalentTabInfo, i) }
        if r[1] then
            -- older clients: name, icon, points ...; newer: id, name, description, icon, points ...
            local pts = (type(r[2]) == "number") and r[6] or r[4]
            pts = tonumber(pts) or 0
            if pts > bestPts then best, bestPts = i, pts end
        end
    end
    if not best then
        -- 4.4.4: WoW: Forever keeps talents in C_Traits (the old tab API returns nothing): column of the most points
        local ForeverTraits = Ronin.ForeverTraits
        local pts, tree
        if type(ForeverTraits) == "function" then
            local p, _, t = ForeverTraits()
            pts, tree = p, t
        end
        if tree and trees[tree] and pts and pts > 0 then return tree, trees[tree][1], pts, trees[tree] end
        return nil
    end
    return best, trees[best][1], bestPts, trees[best]
end
Ronin.ForeverTree = ForeverTree
Ronin.Kit.ForeverTree, Ronin.Kit.PlayerSpec, Ronin.Kit.PlayerHero = ForeverTree, PlayerSpec, PlayerHero
Ronin.Kit.ForeverClass = function(tag) return FOREVER_CLASS[tag or ""] end

-- 4.4.3: WoW: Forever keeps talents in C_ClassTalents / C_Traits (Ron1n's dumps, 2 Dec 2026: GetTalentInfo is nil,
-- GetTalentTabInfo / GetNumTalentTabs / GetSpecialization return nothing, GetActiveConfigID returns an id).
-- Read-only: count the purchased points and group them (sub tree, else column) for /ronin report, so the mapping to
-- the three talent trees can be confirmed in game before Ronin picks a macro from it. Returns points, text.
local function ForeverTraits()
    if type(C_ClassTalents) ~= "table" or type(C_Traits) ~= "table" or type(C_ClassTalents.GetActiveConfigID) ~= "function" then return nil end
    local ok, cfg = pcall(C_ClassTalents.GetActiveConfigID)
    if not ok or cfg == nil then return nil end
    local ok2, ci = pcall(C_Traits.GetConfigInfo, cfg)
    local trees = ok2 and type(ci) == "table" and type(ci.treeIDs) == "table" and ci.treeIDs or {}
    local nodesN, points, groups, names = 0, 0, {}, {}
    local all, bought = {}, {}
    for _, tid in ipairs(trees) do
        local ok3, nodes = pcall(C_Traits.GetTreeNodes, tid)
        for _, nid in ipairs(ok3 and type(nodes) == "table" and nodes or {}) do
            local ok4, ni = pcall(C_Traits.GetNodeInfo, cfg, nid)
            if ok4 and type(ni) == "table" then
                nodesN = nodesN + 1
                local x = tonumber(ni.posX)
                if x then all[#all + 1] = x end
                local r = tonumber(ni.ranksPurchased) or 0
                if r > 0 then
                    points = points + r
                    bought[#bought + 1] = { x = x, r = r }
                    local g = ni.subTreeID and ("sub" .. tostring(ni.subTreeID)) or ("x" .. tostring(math.floor((x or 0) / 100)))
                    groups[g] = (groups[g] or 0) + r
                    local eid = type(ni.activeEntry) == "table" and ni.activeEntry.entryID or (type(ni.entryIDs) == "table" and ni.entryIDs[1])
                    local ok5, ei = pcall(C_Traits.GetEntryInfo, cfg, eid)
                    local ok6, di = pcall(C_Traits.GetDefinitionInfo, ok5 and type(ei) == "table" and ei.definitionID or nil)
                    local sp = ok6 and type(di) == "table" and di.spellID
                    local nm = sp and type(C_Spell) == "table" and type(C_Spell.GetSpellName) == "function" and C_Spell.GetSpellName(sp)
                    if #names < 8 then names[#names + 1] = tostring(nm or sp or nid) .. "@" .. g end
                end
            end
        end
    end
    -- 4.4.4: the three classic trees sit side by side in ONE trait tree (Ron1n's report: 1 tree, 52 nodes). Split the
    -- node columns at the two biggest gaps; only when those gaps are clearly bigger than every other gap.
    local cols, tree, cuts = nil, nil, nil
    table.sort(all)
    local gaps = {}
    for k = 2, #all do if all[k] > all[k - 1] then gaps[#gaps + 1] = { d = all[k] - all[k - 1], at = (all[k] + all[k - 1]) / 2 } end end
    table.sort(gaps, function(a, b) return a.d > b.d end)
    if #gaps >= 3 and gaps[2].d >= 2 * gaps[3].d then
        cuts = { math.min(gaps[1].at, gaps[2].at), math.max(gaps[1].at, gaps[2].at) }
        cols = { 0, 0, 0 }
        for _, b in ipairs(bought) do
            if b.x then
                local c = b.x < cuts[1] and 1 or (b.x < cuts[2] and 2 or 3)
                cols[c] = cols[c] + b.r
            end
        end
        local best = 0
        for c = 1, 3 do if cols[c] > best then best, tree = cols[c], c end end
    end
    local gl = {}
    for g, n in pairs(groups) do gl[#gl + 1] = g .. "=" .. n end
    table.sort(gl)
    local txt = "config " .. tostring(cfg) .. ", trees " .. #trees .. ", nodes " .. nodesN .. ", points " .. points ..
        (#gl > 0 and (", groups " .. table.concat(gl, " ")) or "") .. (#names > 0 and (", talents " .. table.concat(names, ", ")) or "") ..
        (cuts and (", columns x<" .. math.floor(cuts[1]) .. " / <" .. math.floor(cuts[2]) .. " / rest = " .. table.concat(cols, "/") .. " -> tree " .. tostring(tree)) or ", columns: not clear")
    return points, txt, tree
end
Ronin.ForeverTraits = ForeverTraits

-- which Ronin sequences are for your character (Retail: your spec, Forever: your talent tree, else your class)
local function MySequences()
    local list = {}
    local retail = IsRetailClient()
    local spec = PlayerSpec()
    local classTag
    if type(UnitClass) == "function" then classTag = select(2, UnitClass("player")) end
    for name, seq in pairs(Ronin.Sequences) do
        local pack = PACK_OF[name]
        local isRetail = pack and (pack.world or pack.key) == "retail"
        if retail and isRetail then
            if spec and seq.MetaData and tonumber(seq.MetaData.SpecID) == spec and not ((Ronin.HEAL_ONE or {})[name] and StatusOf(name) == "none") then list[#list + 1] = name end
        elseif not retail and not isRetail then
            local cls = FOREVER_CLASS[classTag or ""]
            -- 4.4.1: the AoE / Damage macros of a row use the same spells, so check reads the main macro only
            if cls and name:find(cls, 1, true) and not name:find("_AoE$") and not name:find("_Damage$") and not name:find("^RoninFPVP") then
                list[#list + 1] = name
            end
        end
    end
    if not retail then
        local _, _, _, tree = ForeverTree()
        if tree then
            local keep = {}
            for _, n in ipairs(list) do
                for k = 2, #tree do if tree[k] == n then keep[#keep + 1] = n end end
            end
            if #keep > 0 then list = keep end
        end
        -- 5.6: the PvP macros are checked once you have them in GSE
        local cls = FOREVER_CLASS[classTag or ""]
        for name in pairs(Ronin.ForeverPvPSequences or {}) do
            local mine = not tree
            for k = 2, tree and #tree or 0 do if Ronin.PVP_OF[tree[k]] and name == "RoninFPVP_" .. Ronin.PVP_OF[tree[k]] then mine = true end end
            if cls and mine and name:find(cls, 1, true) and Ronin.StatusOf(name) ~= "none" then list[#list + 1] = name end
        end
    end
    table.sort(list)
    return list
end

local function ForeverLabel()
    local lvl = (UnitLevel and UnitLevel("player")) or 60
    if lvl < 10 then return "Level 1-10" elseif lvl < 40 then return "Level 10-40" end
    return "Level 40-60"
end

-- talent loadout strings: read the nodes (same format the game exports) and count the differences.
-- The header (version, spec, tree hash) is skipped, so a string from a guide and your own export compare fine.
local B64I = {}
do local a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
   for i = 1, #a do B64I[a:sub(i, i)] = i - 1 end end
local function TalentNodes(str)
    if type(str) ~= "string" then return nil end
    local vals = {}
    for ch in str:gsub("%s", ""):gmatch(".") do
        local v = B64I[ch]; if not v then return nil end
        vals[#vals + 1] = v
    end
    local total, pos = #vals * 6, 0
    local function get(n)
        local v = 0
        for i = 0, n - 1 do
            local c = vals[math.floor(pos / 6) + 1]
            local b = c and (math.floor(c / 2 ^ (pos % 6)) % 2) or 0
            v = v + b * 2 ^ i; pos = pos + 1
        end
        return v
    end
    if get(8) ~= 2 then return nil end
    local spec = get(16); get(128)
    local nodes = {}
    while pos < total do
        local key = "-"
        if get(1) == 1 then
            key = "g"
            if get(1) == 1 then
                key = "p"
                if get(1) == 1 then key = key .. "r" .. get(6) end
                if get(1) == 1 then key = key .. "c" .. get(2) end
            end
        end
        nodes[#nodes + 1] = key
    end
    return nodes, spec
end
local function TalentDiff(a, b)
    local na, sa = TalentNodes(a); local nb, sb = TalentNodes(b)
    if not na or not nb or sa ~= sb then return nil end
    local d = 0
    for i = 1, math.max(#na, #nb) do
        local x, y = na[i] or "-", nb[i] or "-"
        if x == "g" then x = "-" end; if y == "g" then y = "-" end   -- granted nodes do not count
        if x ~= y then d = d + 1 end
    end
    return d
end
Ronin.TalentNodes = TalentNodes
Ronin.TalentDiff = TalentDiff

-- returns { {name=, hero=, missing={...}, checked=n}, ... }, header text
-- V5.3: WoW: Forever druid spells that exist only in one form ("bear" / "cat")
local DRUID_FORM_SPELL = { Maul = "bear", ["Demoralizing Roar"] = "bear", Swipe = "bear", Bash = "bear", Growl = "bear",
    Enrage = "bear", Lacerate = "bear", ["Frenzied Regeneration"] = "bear", ["Primal Bite"] = "bear",
    Claw = "cat", Rake = "cat", Rip = "cat", ["Ferocious Bite"] = "cat", Shred = "cat", ["Tiger's Fury"] = "cat",
    Prowl = "cat", Ravage = "cat", Pounce = "cat", ["Shifting Power"] = "cat" }
local function DruidForm()
    if type(GetShapeshiftFormID) ~= "function" then return nil end
    local ok, f = pcall(GetShapeshiftFormID)
    if not ok then return nil end
    if f == 1 then return "cat" elseif f == 5 or f == 8 then return "bear" end
    return "none"
end
Ronin.DruidForm = DruidForm
function Ronin.Check()
    local res = {}
    local ftal
    local retail = IsRetailClient()
    local hero = PlayerHero()
    for _, name in ipairs(MySequences()) do
        local m = META[name]
        local need
        if retail then
            need = m and m.need or {}
        else
            need = VersionSpells({ Versions = Ronin.AllVersions(name) }, (name:find("^RoninFPVP") and ForeverLabel() == "Level 1-10") and "Level 10-40" or ForeverLabel())
        end
        local miss, opt, later = {}, {}, {}
        local lvl = UnitLevel and UnitLevel("player")
        ftal = ftal or ((not retail) and ForeverTalentNames()) or {}
        for _, e in ipairs(need) do
            local sp, eng = e, nil
            if type(e) == "table" then sp, eng = e[1], e[2] end      -- Retail: { spellID, English name }
            if Known(sp) == false then
                local shown
                if tonumber(sp) then
                    if type(C_Spell) == "table" and type(C_Spell.GetSpellName) == "function" then
                        local ok, n = pcall(C_Spell.GetSpellName, tonumber(sp)); if ok and n then shown = n end
                    end
                    if not shown and type(GetSpellInfo) == "function" then
                        local ok, n = pcall(GetSpellInfo, tonumber(sp)); if ok and n then shown = n end
                    end
                end
                shown = shown or eng or tostring(sp)
                local info = (not retail) and ForeverSpellInfo(sp, shown, ftal) or nil
                -- V5.3 (Ron1n's /ronin check, 20 Dec 2026: "Maul, Demoralizing Roar not learned yet" at level 20 while his
                -- Ronin log counted 40 Maul presses): the game hides Bear spells outside Bear Form and Cat spells outside
                -- Cat Form, so they look "not learned". Checked only in their own form.
                local fneed = (not retail) and DRUID_FORM_SPELL[shown]
                if fneed and DruidForm() ~= fneed then
                    info = nil; shown = nil
                elseif info then
                    opt[#opt + 1] = shown                                   -- talent / rune: the macro skips it
                end
                if not shown then
                    -- a Bear / Cat spell while you are in the other form: not checked here
                elseif info then
                elseif lvl and lvl < (retail and 90 or 60) then
                    later[#later + 1] = shown                               -- trainer, talent or a later level (5.7.2: on Retail too, a level 80 Paladin read "Spells missing")
                else
                    miss[#miss + 1] = shown                                 -- learn it at the class trainer
                end
            end
        end
        -- talents: your loadout against the strings of this macro, the closest one wins
        local tal
        local mine = retail and LoadoutString()
        if mine and m and m.tal and not m.same then
            for _, t in ipairs(m.tal) do
                local d = TalentDiff(mine, t[2])
                if d and (not tal or d < tal.diff) then tal = { label = t[1], diff = d, s = t[2] } end
            end
            if tal then      -- the same string for several contents: name them all (Mythic+ / Delve ...)
                local labs = {}
                for _, t in ipairs(m.tal) do if t[2] == tal.s then labs[#labs + 1] = t[1] end end
                tal.label = table.concat(labs, " / ")
            end
        end
        res[#res + 1] = { name = name, hero = m and m.hero, missing = miss, optional = opt, later = later, checked = #need, tal = tal,
            yours = (hero and m and m.hero == hero) or false }
    end
    -- you play one hero tree: the macros of the other one are not checked (their hero spells are not yours)
    local any = false
    for _, r in ipairs(res) do if r.yours then any = true end end
    if any then
        local keep = {}
        for _, r in ipairs(res) do if r.yours or not r.hero then keep[#keep + 1] = r end end
        res = keep
    end
    return res, hero
end

local OK_ICON = IconTex("IconOK", 16)
local NO_ICON = IconTex("IconNo", 16)
local WAIT_ICON = IconTex("IconWait", 16)
local function MaxLevel()
    if type(GetMaxLevelForPlayerExpansion) == "function" then
        local ok, v = pcall(GetMaxLevelForPlayerExpansion); if ok and tonumber(v) then return tonumber(v) end
    end
    return IsRetailClient() and 90 or 60
end
-- 5.6: the WoW: Forever damage macros use the LOWER trinket (slot 14), never the upper one. Two trinkets do not belong there:
-- the Insignia (its press is yours) and a transporter (10 second cast). Item IDs: WoW: Forever client data.
do
local INSIGNIA, TRANSPORT = {}, {}
for _, i in ipairs({ 18438, 18834, 18845, 18846, 18849, 18850, 18851, 18852, 18853, 18854, 18856, 18857, 18858, 18859, 18862, 18863, 18864, 209611, 209612, 209613, 209614, 209615, 209616, 209617, 209618, 209619, 209620, 209621, 209622, 209623, 209624, 209625, 209626, 274444, 274445 }) do INSIGNIA[i] = true end
for _, i in ipairs({ 18984, 18986, 260819, 260820, 260821 }) do TRANSPORT[i] = true end
function Ronin.TrinketIssue()
    if IsRetailClient() or type(GetInventoryItemID) ~= "function" then return nil end
    local ok, id = pcall(GetInventoryItemID, "player", 14)
    if not ok or not id then return nil end
    if INSIGNIA[id] then return "Your Insignia is in the lower trinket slot: Ronin macros would use it. Put it in the upper slot." end
    if TRANSPORT[id] then return "A transporter is in your lower trinket slot: Ronin macros would start it. Wear another trinket there." end
end
end
-- plain = text for the report (no icons)
local function CheckText(plain)
    local res, hero = Ronin.Check()
    local retail = IsRetailClient()
    local _, specName = PlayerSpec()
    local okI, noI = plain and "OK " or OK_ICON, plain and "X " or NO_ICON
    local lines = {}
    if #res == 0 then
        lines[1] = retail and "No Ronin sequence for your spec." or "No Ronin sequence for your class."
        return table.concat(lines, "\n"), res
    end
    local head
    if retail then
        head = tostring(specName or "you") .. (hero and (" - " .. hero) or "")
    else
        local _, tname, pts = ForeverTree()
        local tp = not tname and ForeverTraits() or nil
        head = tostring((UnitClass and UnitClass("player")) or "you") .. " - " ..
            (tname and (tname .. " (" .. pts .. " points)") or (tp and tp > 0 and (tp .. " talent points, tree not readable yet")) or "no talent points yet") ..
            " - " .. ForeverLabel()
    end
    lines[#lines + 1] = plain and ("Ronin check: " .. head) or (GOLD .. head .. "|r")
    lines[#lines + 1] = ""
    -- spells
    local bad, known = {}, 0
    for _, r in ipairs(res) do
        if #r.missing > 0 then bad[#bad + 1] = r else known = known + 1 end
    end
    local waitI = plain and "~ " or WAIT_ICON
    local sck = Ronin.SelfCastKey()
    if sck then
        local K = sck:sub(1, 1) .. sck:sub(2):lower()
        lines[#lines + 1] = noI .. "The game uses " .. K .. " as its own Self Cast Key, so " .. K .. " in your macro may do nothing. Options, Combat: set Self Cast Key to None, then /reload"
    end
    if not retail then
        -- WoW: Forever: one list for your macro(s): trainer, later levels, talents / runes
        local function union(key)
            local seen, out = {}, {}
            for _, r in ipairs(res) do for _, x in ipairs(r[key] or {}) do if not seen[x] then seen[x] = true; out[#out + 1] = x end end end
            return out
        end
        local miss, later, opt = union("missing"), union("later"), union("optional")
        local macros = {}
        for _, r in ipairs(res) do macros[#macros + 1] = r.name end
        lines[#lines + 1] = (plain and "" or DIM) .. "Macro: " .. table.concat(macros, ", ") .. (plain and "" or "|r")
        -- 4.4.3: the level range GSE really plays (its stored Default) against your level
        for _, r in ipairs(res) do
            local want = LevelVersion(Ronin.Sequences[r.name])
            local meta = want and StoredMeta(r.name)
            local have = meta and tonumber(meta.Default or 1)
            if have and have ~= want then
                lines[#lines + 1] = noI .. "GSE plays " .. LevelLabel(Ronin.Sequences[r.name], have) .. " in " .. r.name ..
                    ", you are level " .. tostring(UnitLevel and UnitLevel("player") or "?") .. ": press Update (/ronin update)"
            elseif have then
                lines[#lines + 1] = okI .. "GSE plays " .. LevelLabel(Ronin.Sequences[r.name], have) .. " (your level)"
            end
        end
        local tri = Ronin.TrinketIssue()
        if tri then lines[#lines + 1] = noI .. tri end
        if #miss == 0 and #later == 0 then
            lines[#lines + 1] = okI .. "Spells: all learned"
        end
        if #later > 0 then
            lines[#lines + 1] = waitI .. "Not learned yet (class trainer or a later level): " .. table.concat(later, ", ")
        end
        if #miss > 0 then
            lines[#lines + 1] = noI .. "Learn at your class trainer: " .. table.concat(miss, ", ")
        end
        if #opt > 0 then
            lines[#lines + 1] = (plain and "" or DIM) .. "Talent or rune spells you do not have (the macro skips them): " ..
                table.concat(opt, ", ") .. (plain and "" or "|r")
        end
        if not ForeverTree() and #res > 1 then
            local tp = ForeverTraits()
            lines[#lines + 1] = (plain and "" or DIM) .. ((tp and tp > 0) and "Ronin cannot read your talent tree on this client yet: check shows every macro of your class." or
                "Spend your first talent point: then check shows only the macro of your tree.") .. (plain and "" or "|r")
        end
        return table.concat(lines, "\n"), res
    end
    local soon, was = {}, {}
    for _, r in ipairs(res) do
        for _, s in ipairs(r.later or {}) do if not was[s] then was[s] = true; soon[#soon + 1] = s end end
    end
    if #bad == 0 and #soon > 0 then
        lines[#lines + 1] = waitI .. "Not learned yet (a talent or a later level, the macro skips them): " .. table.concat(soon, ", ")
    elseif #bad == 0 then
        lines[#lines + 1] = okI .. "Spells: all known" .. (#res > 1 and (" (" .. #res .. " macros)") or "")
    else
        for _, r in ipairs(bad) do
            lines[#lines + 1] = noI .. "Spells missing in " .. r.name .. ": " .. table.concat(r.missing, ", ")
        end
    end
    -- talents (Retail): the closest Ronin build of your macro
    local best
    for _, r in ipairs(res) do
        if r.tal and (not best or r.tal.diff < best.tal.diff) then best = r end
    end
    local lvl = UnitLevel and UnitLevel("player")
    local low = lvl and lvl < MaxLevel()
    if best then
        if best.tal.diff == 0 then
            lines[#lines + 1] = okI .. "Talents: Ronin " .. best.tal.label .. " build"
        elseif low then      -- below max level the last talent points are simply not there yet
            lines[#lines + 1] = (plain and "~ " or WAIT_ICON) .. "Talents: " .. best.tal.diff .. " still to come with levels (normal below level " ..
                MaxLevel() .. ", Ronin " .. best.tal.label .. " build)"
        else
            lines[#lines + 1] = noI .. "Talents: " .. best.tal.diff .. " different from the Ronin " .. best.tal.label ..
                " build (Talents button in /ronin)"
        end
    end
    return table.concat(lines, "\n"), res
end
Ronin.CheckText = CheckText

-- one copy box for talents, check and report
local copyBox
local function CopyBox()
    if copyBox then return copyBox end
    local f = Ronin.CF("Frame", "RoninCopyBox", UIParent, "BackdropTemplate")
    f:SetSize(780, 420)
    f:SetPoint("CENTER", 0, 40)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 2 })
    f:SetBackdropColor(unpack(C.bg)); f:SetBackdropBorderColor(unpack(C.gold))
    Ronin.Fights(f, 0.16)
    tinsert(UISpecialFrames, "RoninCopyBox")
    f.title = f:CreateFontString(nil, "OVERLAY", FONT_TITLE)
    f.title:SetPoint("TOPLEFT", 16, -14)
    f.hint = f:CreateFontString(nil, "OVERLAY", FONT_SMALL)
    f.hint:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -4)
    f.hint:SetJustifyH("LEFT")
    local close = MakeButton(f, "X", 24, 24, false)
    close:SetPoint("TOPRIGHT", -10, -10)
    close:SetScript("OnClick", function() f:Hide() end)
    f.tabs = {}
    local sf = Ronin.CF("ScrollFrame", "RoninCopyScroll", f, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 16, -96)
    sf:SetPoint("BOTTOMRIGHT", -34, 16)
    local eb = Ronin.CF("EditBox", nil, sf)
    eb:SetMultiLine(true); eb:SetAutoFocus(false); eb:SetFontObject(FONT_EDIT)
    eb:SetWidth(700)
    eb:SetScript("OnEscapePressed", function() f:Hide() end)
    eb:SetScript("OnTextChanged", function(self, user) if user and f.text then self:SetText(f.text); self:HighlightText() end end)
    sf:SetScrollChild(eb)
    f.eb = eb; f.sf = sf
    f:Hide()
    copyBox = f
    return f
end
-- the info panels (/ronin check, /ronin log) fit their text: small for a short text, capped for a long one
local function FitInfo(f, extra)
    local h = tonumber(f.info and f.info:GetStringHeight()) or 0
    f:SetHeight(math.max(190, math.min(560, math.floor(h + 96 + (extra or 0)))))
end
Ronin.FitInfo = FitInfo
local function ShowCopy(title, hint, text, choices)
    local f = CopyBox()
    f:SetHeight(420)
    f.title:SetText(GOLD .. title .. "|r")
    f.hint:SetText(DIM .. hint .. "|r")
    for _, b in ipairs(f.tabs) do b:Hide() end
    f.groups = f.groups or {}
    for _, g in ipairs(f.groups) do g:Hide() end
    if f.info then f.info:Hide() end
    if f.logCopy then f.logCopy:Hide() end
    if f.repCopy then f.repCopy:Hide() end
    if f.gseInvite then f.gseInvite:Hide() end
    if f.repLink then f.repLink:Hide(); f.repOpen:Hide() end
    f.reportPanel = nil
    if f.gNext then f.gNext:Hide(); f.gBack:Hide() end
    f.sf:Show()
    local function put(t, btn)
        f.text = t
        f.eb:SetText(t); f.eb:SetFocus(); f.eb:HighlightText()
        for _, b in ipairs(f.tabs) do
            if b:IsShown() then
                local on = (b == btn)
                b.sel = on
                b:SetBackdropBorderColor(unpack(on and C.gold or C.cyanDim))
                b.label:SetTextColor(on and 0.94 or 0.93, on and 0.73 or 0.91, on and 0.36 or 0.96)
            end
        end
    end
    local top = 62
    if choices and #choices > 0 then
        -- rows: one per hero tree (group), buttons: Mythic+, Delve, Raid
        local rows, order = {}, {}
        for _, c in ipairs(choices) do
            local g = c.group or ""
            if not rows[g] then rows[g] = {}; order[#order + 1] = g end
            table.insert(rows[g], c)
        end
        local n, first = 0, nil
        for ri, g in ipairs(order) do
            local y = -(top + (ri - 1) * 34)
            local gl = f.groups[ri]
            if not gl then gl = f:CreateFontString(nil, "OVERLAY", FONT_NORMAL); f.groups[ri] = gl end
            gl:ClearAllPoints(); gl:SetPoint("TOPLEFT", 16, y - 6); gl:SetWidth(190); gl:SetJustifyH("LEFT")
            gl:SetText(g ~= "" and (GOLD .. g .. "|r") or ""); gl:Show()
            local x = (g ~= "" and 210) or 16
            for _, c in ipairs(rows[g]) do
                n = n + 1
                local b = f.tabs[n]
                if not b then b = MakeButton(f, "", 120, 26, false); f.tabs[n] = b end
                b:ClearAllPoints(); b:SetPoint("TOPLEFT", x, y); b:SetSize(130, 26); x = x + 136
                b.label:SetText(c.label)
                b:SetScript("OnClick", function(self) put(c.text, self) end)
                b:SetScript("OnLeave", function(self)
                    self:SetBackdropColor(0.08, 0.13, 0.26, 1)
                    self:SetBackdropBorderColor(unpack(self.sel and C.gold or C.cyanDim))
                end)
                b:Show()
                first = first or { c = c, b = b }
            end
        end
        top = top + #order * 34 + 8
        f.sf:ClearAllPoints(); f.sf:SetPoint("TOPLEFT", 16, -top); f.sf:SetPoint("BOTTOMRIGHT", -34, 16)
        f:SetHeight(math.max(300, top + 170))
        put(first.c.text, first.b)
    else
        f.sf:ClearAllPoints(); f.sf:SetPoint("TOPLEFT", 16, -top - 8); f.sf:SetPoint("BOTTOMRIGHT", -34, 16)
        f:SetHeight(360)
        put(text or "")
    end
    f:Show()
    return f
end
Ronin.ShowCopy = ShowCopy

-- the talent strings of a row (both hero trees), your hero tree first
local function TalentChoices(keys)
    local hero = PlayerHero()
    local list = {}
    for _, key in ipairs(keys) do
        local m = META[key]
        if m and m.tal and not m.same then
            for _, t in ipairs(m.tal) do
                list[#list + 1] = { group = m.hero or key, label = t[1], text = t[2], mine = (hero and m.hero == hero) }
            end
        end
    end
    -- your hero tree first, the order inside a hero tree stays (Mythic+, Delve, Raid)
    local mineL, other = {}, {}
    for _, c in ipairs(list) do if c.mine then mineL[#mineL + 1] = c else other[#other + 1] = c end end
    for _, c in ipairs(other) do mineL[#mineL + 1] = c end
    list = mineL
    return list
end
Ronin.TalentChoices = TalentChoices

function Ronin.ShowTalents(keys, title)
    local ch = TalentChoices(keys)
    if #ch == 0 then
        Print(DIM .. "No talent string for this one: pick the hero tree in your talent window.|r"); return
    end
    ShowCopy(title or "Talents", "Pick your hero tree and content, Ctrl+C, then in the talent window: Import, Ctrl+V. Use the same version of the macro.", nil, ch)
end

function Ronin.ShowCheck()
    local text, res = CheckText()
    local missing, notyet, once = 0, 0, {}
    for _, r in ipairs(res) do
        if #r.missing > 0 then missing = missing + 1 end
        for _, s in ipairs(r.later or {}) do if not once[s] then once[s] = true; notyet = notyet + 1 end end   -- 5.7.2: a spell in two macros is one spell
    end
    if #res > 0 then
        local best
        for _, r in ipairs(res) do if r.tal and (not best or r.tal.diff < best.diff) then best = r.tal end end
        local sp = (missing > 0 and (GOLD .. "spells missing in " .. missing .. " macro(s)|r")) or
            (notyet > 0 and (GOLD .. notyet .. (notyet == 1 and " spell" or " spells") .. " not learned yet|r")) or (GREEN .. "spells OK|r")
        local tl = ""
        if best then
            local lv = UnitLevel and UnitLevel("player")
            tl = " · " .. ((best.diff == 0 and GREEN .. "talents = Ronin " .. best.label .. "|r") or
                (lv and lv < MaxLevel() and (GOLD .. "talents: " .. best.diff .. " still to come with levels|r")) or
                (GOLD .. "talents: " .. best.diff .. " different|r"))
        end
        Print("Check: " .. sp .. tl)
    end
    local f = ShowCopy("Ronin check", "Your spells and talents against your Ronin macro.", "")
    f.text = nil; f.eb:ClearFocus()
    f.sf:Hide()
    if not f.info then
        f.info = f:CreateFontString(nil, "OVERLAY", FONT_TEXT)
        f.info:SetPoint("TOPLEFT", 20, -70); f.info:SetPoint("RIGHT", -20, 0)
        f.info:SetJustifyH("LEFT"); f.info:SetJustifyV("TOP"); f.info:SetSpacing(6)
    end
    f.info:SetText(text); f.info:Show()
    FitInfo(f, 0)
end

function Ronin.ReportText()
    local lines = {}
    local _, specName = PlayerSpec()
    local spec = PlayerSpec()
    local gse = GSEVersionText()
    local _, _, _, toc = GetBuildInfo()
    lines[#lines + 1] = "Ronin " .. ADDON_VERSION .. " (Retail " .. PACKS.retail.version .. ", Forever " .. PACKS.forever.version .. ") | GSE " .. tostring(gse) .. " | client " .. tostring(toc)
    lines[#lines + 1] = "Character: " .. tostring(UnitClass and UnitClass("player") or "?") .. " " .. tostring(specName or "") ..
        (spec and (" (" .. spec .. ")") or "") .. " | hero tree: " .. tostring(PlayerHero() or "-") .. " | level " .. tostring(UnitLevel and UnitLevel("player") or "?")
    lines[#lines + 1] = "Talents: " .. tostring(LoadoutString() or "-")
    if not IsRetailClient() then
        local _, tt = ForeverTraits()
        lines[#lines + 1] = "Forever talents: " .. tostring(tt or "C_Traits not available")
    end
    local mine = MySequences()
    local st = {}
    for _, n in ipairs(mine) do st[#st + 1] = n .. "=" .. tostring((StatusOf(n))) end
    lines[#lines + 1] = "Ronin sequences: " .. (#st > 0 and table.concat(st, ", ") or "-")
    local text = CheckText(true)
    lines[#lines + 1] = "Check: " .. text:gsub("\n+", " | ")
    lines[#lines + 1] = "This is not a list of bugs. A macro tries spells all the time, sometimes the game says: not now. The next press goes on. The numbers help us to make Ronin better."
    lines[#lines + 1] = "How your macros ran: " .. (Ronin.LogText and Ronin.LogText(3) or "-"):gsub("\n", " | ")
    local why = Ronin.WhyText and Ronin.WhyText()
    if why then lines[#lines + 1] = why end
    lines[#lines + 1] = "Client language: " .. tostring(type(GetLocale) == "function" and GetLocale() or "?")
    lines[#lines + 1] = "Log: " .. (DB.logOff and "OFF" or "on") .. " | fight summary: " .. (DB.logSummary and "on" or "off") ..
        " | talent warning: " .. (DB.talWarnOff and "off" or "on")
    if Ronin.LocaleText then lines[#lines + 1] = (Ronin.LocaleText(mine)) end   -- your own macros only: fast
    if Ronin.Rhythm then lines[#lines + 1] = Ronin.Rhythm.ReportLine() end
    if Ronin.CombatLog then lines[#lines + 1] = Ronin.CombatLog.ReportLine() end
    lines[#lines + 1] = "Self Cast Key: " .. (Ronin.SelfCastKey() or "none")
    if type(GetCVar) == "function" then lines[#lines + 1] = "Auto Self Cast: " .. ((GetCVar("autoSelfCast") == "0") and "OFF" or "on") end
    lines[#lines + 1] = "Which version (Mythic+ / Raid / Delve): "
    lines[#lines + 1] = "What happens: "
    return table.concat(lines, "\n")
end
-- 4.5.1 (Ron1n): a Copy button, like /ronin log. Add-ons cannot write to the clipboard (Blizzard only), so the
-- button selects the whole text again and puts the cursor in it: only Ctrl+C is left, even after a click in the text.
function Ronin.ReportCopy(f)
    if not (f and f.eb and f.text) then return end
    f.eb:SetText(f.text); f.eb:SetFocus(); f.eb:HighlightText()
    f.hint:SetText(GOLD .. "Text selected: press Ctrl+C, then Ctrl+V on ron1n.cc/report (anonymous).|r")
end
function Ronin.ShowReport()
    local f = ShowCopy("Ronin report", "Ctrl+C, then paste it on ron1n.cc/report (anonymous). Add what happens at the end.", Ronin.ReportText())
    if not f.repCopy then
        f.repCopy = MakeButton(f, "Copy text", 110, 24, true)
        f.repCopy:SetPoint("TOPRIGHT", -44, -12)
        f.repCopy:SetScript("OnClick", function() Ronin.ReportCopy(f) end)
    end
    f.repCopy:Show()
    return f
end

-- rows for your spec: gold border + "for you" (and your hero tree when it is known)
local function MarkForYou(page)
    if not page or not page.rows then return nil end
    local retail = IsRetailClient()
    local spec = PlayerSpec()
    local hero = PlayerHero()
    local first
    local fset, flabel             -- WoW: Forever: the macro(s) of your talent tree, "Protection - Level 10-40"
    if not retail then
        local _, tname = ForeverTree()
        if tname then
            fset = {}
            for _, n in ipairs(MySequences()) do
                if not n:find("^RoninFPVP") then fset[n] = true end
                if Ronin.PVP_OF[n] then fset["RoninFPVP_" .. Ronin.PVP_OF[n]] = true end
            end
            flabel = tname .. " - " .. ForeverLabel()
        end
    end
    for i, r in ipairs(page.rows) do
        local g = r.group
        local mine = retail and spec and g.specID and g.specID == spec or false
        if fset then
            mine = false
            for _, key in ipairs(g.seqs or {}) do if fset[key] then mine = true end end
        end
        if mine then
            local h
            for _, key in ipairs(g.seqs) do local m = META[key]; if hero and m and m.hero == hero and not h then h = m.hero end end
            local tag = h or flabel
            -- "For you" first, so it is never cut off on narrow rows
            r.sub:SetText(GOLD .. "For you" .. (tag and (": " .. tag) or "") .. "|r" .. DIM .. "   " .. (g.sub or "") .. "|r")
            r:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 2 })
            r:SetBackdropColor(unpack(C.row))
            r:SetBackdropBorderColor(unpack(C.gold))
            if r.fyBar then r.fyBar:Show() end
            if r.fyGlow then r.fyGlow:Show() end
            r.forYou = true
            first = first or i
        elseif r.forYou then
            r.sub:SetText(DIM .. (g.sub or "") .. "|r"); r.forYou = nil
            r:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
            r:SetBackdropColor(unpack(C.row))
            r:SetBackdropBorderColor(unpack(C.edge))
            if r.fyBar then r.fyBar:Hide() end
            if r.fyGlow then r.fyGlow:Hide() end
        end
    end
    return first
end
Ronin.MarkForYou = MarkForYou

-- 5.4 (Ron1n, 21 Dec 2026): QUICK START. Retail: your spec (and hero tree) names the macro, it is imported directly.
-- WoW: Forever: the talent tree is only known once you have talents, so Ronin shows ONLY the macros of your class
-- (every role) and ticks the one of your talent tree; you confirm or pick. Nothing is ever imported on a guess.
do   -- 5.4: own block, the main chunk is at Lua's 200-local limit
local QS_ROLE = { retail = "Tank", retail_dps = "DPS", retail_heal = "Heal", forever = "Tank", forever_dps = "DPS", forever_heal = "Heal", forever_pvp = "PvP" }
function Ronin.QuickStartPlan()
    local retail = IsRetailClient()
    local world = retail and "retail" or "forever"
    local list = {}
    local classTag = type(UnitClass) == "function" and select(2, UnitClass("player"))
    local cls = FOREVER_CLASS[classTag or ""]
    local spec = PlayerSpec()
    local hero = PlayerHero()
    for _, pk in ipairs({ world, world .. "_dps", world .. "_heal", world .. "_pvp" }) do
        local p = UI.pages[pk]
        if p and p.rows then
            MarkForYou(p)
            for _, r in ipairs(p.rows) do
                local g = r.group
                local mine = false
                if retail then
                    mine = (spec ~= nil and g.specID == spec)
                elseif cls then
                    for _, key in ipairs(g.seqs or {}) do if key:find(cls, 1, true) then mine = true end end
                end
                if mine then
                    local pre = (r.forYou and pk ~= "forever_pvp") and true or false   -- PvP is offered, never ticked for you
                    if retail and hero then
                        pre = false
                        for _, key in ipairs(g.seqs or {}) do local m = META[key]; if m and m.hero == hero then pre = true end end
                    end
                    list[#list + 1] = { page = p, key = pk, row = r, pre = pre, label = (QS_ROLE[pk] or "") .. ": " .. (g.name or "?") }
                end
            end
        end
    end
    local npre = 0
    for _, e in ipairs(list) do if e.pre then npre = npre + 1 end end
    local mode = "pick"
    if #list == 0 then mode = "none" elseif retail and npre == 1 then mode = "direct" end
    return { mode = mode, rows = list, retail = retail, npre = npre }
end

local function QuickImport(entries)
    local first = entries[1]
    local fresh, upd = 0, 0
    for _, e in ipairs(entries) do
        for _, key in ipairs(e.row.group.seqs or {}) do
            local st = StatusOf(key)
            if st == "none" then fresh = fresh + 1 elseif st == "old" or st == "level" or st == "mineold" then upd = upd + 1 end
        end
    end
    ShowPage(first.key)
    if fresh == 0 then
        local t = GREEN .. "Already installed.|r " .. DIM .. (upd > 0 and "Press Update for the new Ronin version." or "Bind it in GSE (type /gse) and press it in every fight.") .. "|r"
        SetMsg(first.page, t); Print("Quick Start: " .. t)
        return "installed"
    end
    local byPage, order = {}, {}
    for _, e in ipairs(entries) do
        if not byPage[e.page] then byPage[e.page] = {}; order[#order + 1] = e.page end
        table.insert(byPage[e.page], e.row)
    end
    for _, p in ipairs(order) do
        for _, r in ipairs(p.rows) do r.cb:SetChecked(false) end
        for _, r in ipairs(byPage[p]) do r.cb:SetChecked(true) end
        p.doImport()
    end
    local names = {}
    for _, e in ipairs(entries) do names[#names + 1] = e.row.group.name or "?" end
    Print(GOLD .. "Quick Start:|r " .. table.concat(names, ", ") .. ". " .. DIM .. "Bind it to a key in GSE (type /gse), put it on your bar and press it in every fight. One button is enough: Shift, Ctrl and Alt are optional.|r")
    return "imported"
end
Ronin.QuickImport = QuickImport

local QP
local function ShowQuickPick(plan)
    if not QP then
        QP = Ronin.CF("Frame", "RoninQuickPick", UIParent, "BackdropTemplate")
        QP:SetSize(460, 200)
        QP:SetPoint("CENTER")
        QP:SetFrameStrata("FULLSCREEN_DIALOG")
        QP:EnableMouse(true)
        QP:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 2 })
        QP:SetBackdropColor(unpack(C.bg))
        QP:SetBackdropBorderColor(unpack(C.gold))
        Ronin.Fights(QP, 0.20)
        tinsert(UISpecialFrames, "RoninQuickPick")
        QP.title = QP:CreateFontString(nil, "OVERLAY", FONT_TITLE)
        QP.title:SetPoint("TOPLEFT", 22, -18)
        QP.title:SetText(GOLD .. "Quick Start|r")
        QP.sub = QP:CreateFontString(nil, "OVERLAY", FONT_TEXT)
        QP.sub:SetPoint("TOPLEFT", 22, -42)
        QP.sub:SetWidth(416)
        QP.sub:SetJustifyH("LEFT")
        QP.checks = {}
        QP.go = MakeButton(QP, "Import", 140, 34, true)
        QP.go:SetPoint("BOTTOMRIGHT", -18, 16)
        QP.cancel = MakeButton(QP, "Cancel", 110, 34, false)
        QP.cancel:SetPoint("RIGHT", QP.go, "LEFT", -12, 0)
        QP.cancel:SetScript("OnClick", function() QP:Hide() end)
    end
    for i, e in ipairs(plan.rows) do
        local c = QP.checks[i]
        if not c then
            c = Ronin.CF("CheckButton", nil, QP, "UICheckButtonTemplate")
            c:SetSize(24, 24)
            c.t = QP:CreateFontString(nil, "OVERLAY", FONT_TEXT)
            c.t:SetPoint("LEFT", c, "RIGHT", 4, 1)
            QP.checks[i] = c
        end
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", 22, -76 - (i - 1) * 28)
        c:SetChecked(e.pre)
        c.t:SetText(e.label .. (e.pre and ("   " .. GOLD .. "For you|r") or ""))
        c:Show(); c.t:Show()
    end
    for i = #plan.rows + 1, #QP.checks do QP.checks[i]:Hide(); QP.checks[i].t:Hide() end
    QP:SetHeight(140 + #plan.rows * 28)
    if plan.retail then
        QP.sub:SetText(DIM .. "Pick the macro of your hero tree (the one you play is ticked when Ronin knows it).|r")
    elseif plan.npre > 0 then
        QP.sub:SetText(DIM .. "The macros of your class. The one of your talent tree is ticked: press Import, or pick another.|r")
    else
        QP.sub:SetText(DIM .. "The macros of your class. No talents yet, so Ronin cannot know your role: pick the one you want.|r")
    end
    QP.go:SetScript("OnClick", function()
        local chosen = {}
        for i, e in ipairs(plan.rows) do if QP.checks[i]:GetChecked() then chosen[#chosen + 1] = e end end
        if #chosen == 0 then QP.sub:SetText(RED .. "Tick at least one macro.|r"); return end
        QP:Hide()
        QuickImport(chosen)
    end)
    QP.plan = plan
    QP:Show()
    return QP
end
Ronin.ShowQuickPick = ShowQuickPick

function Ronin.QuickStart()
    local f = CreateFrameUI()
    if not f:IsShown() then f:Show() end
    if not EnsureGSE() then Print(RED .. "GSE is not loaded or too old. Install/enable GSE first.|r"); return "nogse" end
    if InCombatLockdown() then Print(RED .. "Quick Start: leave combat first.|r"); return "combat" end
    local plan = Ronin.QuickStartPlan()
    if plan.mode == "none" then
        Print(GOLD .. "Quick Start:|r " .. DIM .. "Ronin has no macro for your class here yet. Pick one on the role pages.|r")
        return "none"
    end
    if plan.mode == "direct" then
        for _, e in ipairs(plan.rows) do if e.pre then return QuickImport({ e }) end end
    end
    ShowQuickPick(plan)
    return "pick", plan
end
end
MarkForYouRef = MarkForYou


-- 4.4.2: Ronin log (combat journal). While a Ronin sequence is pressed in combat it counts the game's OWN error
-- messages ("Not enough rage", "You can't do that yet", out of range ...) with the spell that failed, so players can
-- tell us what really goes wrong in game (/ronin log, /ronin report). Stored only in RoninDB; nothing is sent anywhere.
-- The GSE executor button is named like the sequence (GSE Storage: Ronin.CF("Button", name, ...)): we only HOOK its
-- OnClick (no attribute is touched, so no taint) and only out of combat.
local LOG_IGNORE = {}
for _, g in ipairs({ "ERR_SPELL_COOLDOWN", "ERR_ABILITY_COOLDOWN", "SPELL_FAILED_NOT_READY", "SPELL_FAILED_SPELL_IN_PROGRESS",
    "ERR_SPELL_FAILED_ANOTHER_IN_PROGRESS", "SPELL_FAILED_ITEM_NOT_READY", "ERR_ITEM_COOLDOWN", "ERR_GENERIC_THROTTLE" }) do
    if type(_G[g]) == "string" then LOG_IGNORE[_G[g]] = true end
end
local logLast = { key = nil, t = -10, sum = { start = nil, presses = 0 } }   -- the Ronin sequence pressed last (and when);
                                             -- 4.8.6 sum = this fight, every Ronin macro together (fight summary)
local logFight = {}                          -- issues of the current fight: key -> { [issue] = n }
local logHinted = {}                         -- one chat hint per sequence and session
local logHooked = {}
local function LogOn() return not DB.logOff end
local function Now() return type(GetTime) == "function" and GetTime() or 0 end
local function LogBucket(key)
    if type(DB.log) ~= "table" then DB.log = {} end
    local b = DB.log[key]
    if type(b) ~= "table" then b = { presses = 0, fights = 0, issues = {} }; DB.log[key] = b end
    if type(b.issues) ~= "table" then b.issues = {} end
    return b
end
local function LogSpellName(id)
    id = tonumber(id)
    if not id then return nil end
    if type(C_Spell) == "table" and type(C_Spell.GetSpellName) == "function" then
        local ok, n = pcall(C_Spell.GetSpellName, id); if ok and n then return n end
    end
    if type(GetSpellInfo) == "function" then
        local ok, n = pcall(GetSpellInfo, id); if ok and n then return n end
    end
    return "#" .. id
end
-- 5.4.2 (a Protection Paladin's report): "Not enough Holy Power" of Shield of the Righteous (off the GCD, tried first, harmless)
-- was written next to the spell that failed in the same frame (Avenger's Shield...). A spell that does not cost that
-- resource cannot be the one: the line then stands without a spell name.
local LOG_POWER = { ERR_OUT_OF_MANA = 0, ERR_OUT_OF_RAGE = 1, ERR_OUT_OF_FOCUS = 2, ERR_OUT_OF_ENERGY = 3, ERR_OUT_OF_COMBO_POINTS = 4,
    ERR_OUT_OF_RUNES = 5, ERR_OUT_OF_RUNIC_POWER = 6, ERR_OUT_OF_SOUL_SHARDS = 7, ERR_OUT_OF_LUNAR_POWER = 8, ERR_OUT_OF_HOLY_POWER = 9,
    ERR_OUT_OF_MAELSTROM = 11, ERR_OUT_OF_CHI = 12, ERR_OUT_OF_INSANITY = 13, ERR_OUT_OF_FURY = 17, ERR_OUT_OF_PAIN = 18 }
local function LogCosts(msg, spellID)   -- false only when the game says this spell does not cost the resource of the message
    local ok, r = pcall(function()
        local kind
        for g, k in pairs(LOG_POWER) do if _G[g] == msg then kind = k end end
        if not kind or type(C_Spell) ~= "table" or type(C_Spell.GetSpellPowerCost) ~= "function" then return true end
        for _, c in ipairs(C_Spell.GetSpellPowerCost(spellID) or {}) do if c.type == kind then return true end end
        return false
    end)
    return not ok or r
end
-- 5.8 (Judgment, "spell not learned"): the game refuses a spell the character has. The report now says what the game knew in that moment:
-- the ID it refused, the spell it became, whether it stands in the book, what its name finds, and how long after which big cooldown.
Ronin.WHY_MSG = { "SPELL_FAILED_NOT_KNOWN", "SPELL_FAILED_SPELL_UNAVAILABLE", "SPELL_FAILED_SPELL_LEARNED" }
function Ronin.WhyAsk(tab, fn, ...)
    local t = type(_G[tab]) == "table" and _G[tab][fn] or nil
    if type(t) ~= "function" then return nil end
    local ok, v = pcall(t, ...)
    if not ok or v == nil or (Ronin.Secret and Ronin.Secret(v)) then return nil end
    return v
end
function Ronin.Why(b, msg, id)
    local hit = false
    for _, g in ipairs(Ronin.WHY_MSG) do if type(_G[g]) == "string" and _G[g] == msg then hit = true end end
    id = tonumber(id)
    if not hit or not id then return end
    if type(b.why) ~= "table" then b.why = {} end
    local w = b.why[id]
    if not w then
        local n = 0
        for _ in pairs(b.why) do n = n + 1 end
        if n >= 6 then return end
        w = { n = 0, after = {} }; b.why[id] = w
    end
    w.n = w.n + 1
    local over = tonumber(Ronin.WhyAsk("C_Spell", "GetOverrideSpell", id))
    if over and over ~= id then w.over = over; w.overN = (w.overN or 0) + 1 end
    if w.known == nil then
        w.known = Ronin.WhyAsk("C_SpellBook", "IsSpellInSpellBook", id)
        local name = LogSpellName(id)
        local info = name and Ronin.WhyAsk("C_Spell", "GetSpellInfo", name)
        w.finds = type(info) == "table" and tonumber(info.spellID) or nil
    end
    local big, t = Ronin.lastBig, Ronin.lastBigT
    if big and Now() - t <= 40 then
        local a = w.after[big] or { 0, 0 }
        a[1] = a[1] + 1; a[2] = math.max(a[2], math.floor(Now() - t + 0.5)); w.after[big] = a
    end
end
function Ronin.WhyText()
    local out = {}
    for key, b in pairs(type(DB.log) == "table" and DB.log or {}) do
        for id, w in pairs(type(b) == "table" and type(b.why) == "table" and b.why or {}) do
            local near = {}
            for big, a in pairs(w.after or {}) do near[#near + 1] = a[1] .. " up to " .. a[2] .. " s after " .. tostring(LogSpellName(big)) .. " " .. big end
            table.sort(near)
            out[#out + 1] = key .. ": " .. tostring(LogSpellName(id)) .. " " .. id .. " x" .. w.n ..
                (w.over and (", became " .. tostring(LogSpellName(w.over)) .. " " .. w.over .. " x" .. w.overN) or ", did not become another spell") ..
                ", in the spellbook " .. (w.known == nil and "?" or w.known and "yes" or "no") .. ", its name finds " .. tostring(w.finds or "nothing") ..
                (#near > 0 and (", " .. table.concat(near, ", ")) or "")
        end
    end
    if #out == 0 then return nil end
    table.sort(out)
    return "Not learned, details: " .. table.concat(out, " | ")
end
local function LogIssue(msg, spellID)
    if spellID and not LogCosts(msg, spellID) then spellID = nil end
    local key = logLast.key
    if not key or Now() - logLast.t > 0.5 then return end
    local b = LogBucket(key)
    local issue = (spellID and (LogSpellName(spellID) .. ": ") or "") .. tostring(msg)
    if b.issues[issue] == nil then
        local n = 0
        for _ in pairs(b.issues) do n = n + 1 end
        if n >= 40 then return end
    end
    b.issues[issue] = (b.issues[issue] or 0) + 1
    if spellID then pcall(Ronin.Why, b, msg, spellID) end
    logFight[key] = logFight[key] or {}
    logFight[key][issue] = (logFight[key][issue] or 0) + 1
end
-- UNIT_SPELLCAST_FAILED (spell) and UI_ERROR_MESSAGE (text) of one cast arrive in the same frame: pair them there.
local logPend, logFlushing = {}, false
local function LogFlush()
    logFlushing = false
    for _, e in ipairs(logPend) do if e.msg then LogIssue(e.msg, e.id) end end
    for i = #logPend, 1, -1 do logPend[i] = nil end
end
local function LogPend(msg, id)
    local now = Now()
    for i = #logPend, 1, -1 do
        local e = logPend[i]
        if e.t == now and ((msg and not e.msg) or (id and not e.id)) then
            e.msg = e.msg or msg; e.id = e.id or id; return
        end
    end
    logPend[#logPend + 1] = { t = now, msg = msg, id = id }
    if not logFlushing then
        logFlushing = true
        if type(C_Timer) == "table" and C_Timer.After then C_Timer.After(0, LogFlush) else LogFlush() end
    end
end
-- The GSE executor button. Older GSE names it like the sequence; GSE 3.3.x names it by the sequence ID and the global
-- "GSE" is only a small public proxy (RegisterAddon, isEmpty: GSE Plugins.lua), so the ID comes from the saved store
-- GSEStore.sequence[classid][id] = { Name = ... } (+ GSEStore.alias), like the installer's Lookup does.
local function LogFrame(name)
    local b = type(name) == "string" and _G[name] or nil
    if type(b) == "table" and type(b.HookScript) == "function" and type(b.GetAttribute) == "function" then return b end
    return nil
end
local function LogResolve(id)
    local alias = type(GSEStore) == "table" and type(GSEStore.alias) == "table" and GSEStore.alias or {}
    local n = 0
    while type(id) == "string" and alias[id] and n < 8 do id, n = alias[id], n + 1 end
    return id
end
local function LogButtonFor(key)
    local b = LogFrame(key)
    if b then return b, key end
    if type(GSE) == "table" and type(GSE.FindSequenceId) == "function" then
        local ok, id = pcall(GSE.FindSequenceId, key)
        if ok and type(id) == "string" then
            if type(GSE.ResolveSequenceId) == "function" then
                local ok2, rid = pcall(GSE.ResolveSequenceId, id); if ok2 and type(rid) == "string" then id = rid end
            end
            b = LogFrame(id)
            if b then return b, id end
        end
    end
    if type(GSEStore) == "table" and type(GSEStore.sequence) == "table" then
        for _, envs in pairs(GSEStore.sequence) do
            if type(envs) == "table" then
                for id, env in pairs(envs) do
                    if type(env) == "table" and env.Name == key then
                        local rid = LogResolve(id)
                        b = LogFrame(rid) or LogFrame(id)
                        if b then return b, rid end
                    end
                end
            end
        end
    end
    return nil
end
-- One press = one count. Newer GSE raises the button attribute "gseclickserial" on every click and then refreshes
-- the icon through GSE.GetCurrentButtonIconInfo(button) (GSE Storage, UpdateIcon): we hook that GSE function, so
-- every way of pressing (keybind, action bar override, the GSE button) is seen; the serial stops double counts.
-- Older GSE (no serial): the OnClick hook of the button counts.
local logSerial = {}
local logGSEHooked = false
local function LogKeyOf(btn)
    if logHooked[btn] then return logHooked[btn] end
    local name = type(btn) == "table" and type(btn.GetName) == "function" and btn:GetName() or nil
    if not name then return nil end
    if Ronin.Sequences[name] then return name end
    if type(GSE) == "table" and type(GSE.SequenceName) == "function" then
        local ok, label = pcall(GSE.SequenceName, name)
        if ok and type(label) == "string" and Ronin.Sequences[label] then return label end
    end
    return nil
end
local function LogPress(btn, fromHook)
    local testing = Ronin.Rhythm and Ronin.Rhythm.on   -- the rhythm test counts out of combat too
    if not testing and (not LogOn() or not InCombatLockdown()) then return end
    local key = LogKeyOf(btn)
    if not key then return end
    local raw = nil
    if type(btn.GetAttribute) == "function" then raw = btn:GetAttribute("gseclickserial") end
    local serial = raw ~= nil and tonumber(raw) or nil
    if serial then
        if logSerial[btn] == serial then return end
        logSerial[btn] = serial
    elseif fromHook == "icon" then
        return   -- old GSE: icon refreshes are not presses, the OnClick hook counts
    end
    if testing then Ronin.Rhythm.Press(key) end
    if not LogOn() or not InCombatLockdown() then return end
    Ronin.RnpSample(key)
    logLast.key, logLast.t = key, Now()
    local bk = LogBucket(key)
    bk.presses = (bk.presses or 0) + 1
    logLast.sum.presses = (logLast.sum.presses or 0) + 1
    if not logFight[key] then             -- first press of this macro in this fight: count the fight now, so
        logFight[key] = {}                -- /ronin log is right even while you are still in combat
        bk.fights = (bk.fights or 0) + 1
    end
end
local function LogHookGSE()
    if logGSEHooked or type(GSE) ~= "table" or type(hooksecurefunc) ~= "function" then return end
    if type(GSE.GetCurrentButtonIconInfo) == "function" then
        hooksecurefunc(GSE, "GetCurrentButtonIconInfo", function(btn, reseticon)
            if not reseticon and type(btn) == "table" then LogPress(btn, "icon") end
        end)
        logGSEHooked = true
    end
end
local function LogHookButtons(force)
    if (not LogOn() and force ~= true) or InCombatLockdown() then return end
    LogHookGSE()
    for key in pairs(Ronin.Sequences) do
        local b = LogButtonFor(key)
        if b and logHooked[b] == nil then
            logHooked[b] = key
            -- GSE runs self:CallMethod("UpdateIcon") on every click (after raising gseclickserial): hook the BUTTON's
            -- own method, which needs nothing from GSE's private namespace.
            if type(b.UpdateIcon) == "function" and type(hooksecurefunc) == "function" then
                hooksecurefunc(b, "UpdateIcon", function(self, reseticon) if not reseticon then LogPress(self, "icon") end end)
            end
            b:HookScript("OnClick", function(self) LogPress(self, "click") end)
        elseif b then
            logHooked[b] = key   -- the same button now runs this sequence (GSE reuses buttons)
        end
    end
end
function Ronin.LogDebug()
    local out = {}
    local gv = GSEVersionText()
    out[#out + 1] = "Ronin " .. ADDON_VERSION .. " | GSE " .. gv .. " | GSEStore " .. (type(GSEStore) == "table" and "yes" or "no") .. " | log " .. (LogOn() and "ON" or "OFF") ..
        " | GSE icon hook: " .. (logGSEHooked and "yes" or "no") .. " | in combat: " .. tostring(InCombatLockdown())
    local mine, keys = {}, {}
    for _, k in ipairs(MySequences()) do mine[k] = true end
    for k in pairs(Ronin.Sequences) do if mine[k] or LogButtonFor(k) then keys[#keys + 1] = k end end
    table.sort(keys)
    for _, k in ipairs(keys) do
        local b = LogButtonFor(k)
        local bn = b and type(b.GetName) == "function" and b:GetName() or nil
        out[#out + 1] = k .. ": button " .. (bn or "NOT FOUND") .. (b and (" | hooked " .. (logHooked[b] and "yes" or "no") ..
            " | icon method " .. (type(b.UpdateIcon) == "function" and "yes" or "no") ..
            " | clicks so far " .. tostring(b.GetAttribute and b:GetAttribute("gseclickserial") or "?")) or "") ..
            " | presses counted " .. tostring(type(DB.log) == "table" and DB.log[k] and DB.log[k].presses or 0)
    end
    return table.concat(out, "\n")
end
Ronin.LogHookButtons = LogHookButtons
-- 5.7 (Ron1n, 26 Dec 2026): the raw words of the game ("Invalid target", "You can't do that yet") look like bugs to a player. We store them as they
-- are and show them in plain words, one phrase for one kind, so we still know exactly what it was. The names of the globals are the same in every
-- client language; a message we do not know stays as the game wrote it.
do
local SOFT = {
    { "had another kind of target", { "SPELL_FAILED_BAD_TARGETS", "SPELL_FAILED_TARGET_FRIENDLY", "SPELL_FAILED_BAD_IMPLICIT_TARGETS", "ERR_GENERIC_NO_VALID_TARGETS" }, { "invalid target" } },
    { "had no target", { "ERR_GENERIC_NO_TARGET", "SPELL_FAILED_NO_VALID_TARGETS", "ERR_NO_ATTACK_TARGET" }, { "nothing to attack", "no target" } },
    { "came after the target died", { "SPELL_FAILED_TARGETS_DEAD" }, { "target is dead" } },
    { "waited for its moment", { "SPELL_FAILED_CASTER_AURASTATE", "SPELL_FAILED_TARGET_AURASTATE", "SPELL_FAILED_CANT_DO_THAT_RIGHT_NOW" }, { "can't do that yet", "can't do that right now" } },
    { "was still cooling down", { "SPELL_FAILED_NOT_READY", "ERR_ABILITY_COOLDOWN", "ERR_SPELL_COOLDOWN", "ERR_ITEM_COOLDOWN" }, { "not ready", "not yet recovered" } },
    { "was too far away", { "SPELL_FAILED_OUT_OF_RANGE", "ERR_OUT_OF_RANGE", "ERR_SPELL_OUT_OF_RANGE", "ERR_USE_TOO_FAR", "ERR_BADATTACKPOS" }, { "out of range", "too far away" } },
    { "was too close", { "SPELL_FAILED_TOO_CLOSE" }, { "too close" } },
    { "needed you to face the target", { "SPELL_FAILED_UNIT_NOT_INFRONT", "SPELL_FAILED_NOT_INFRONT", "ERR_BADATTACKFACING" }, { "in front of you", "facing" } },
    { "had no free line to the target", { "SPELL_FAILED_LINE_OF_SIGHT" }, { "line of sight" } },
    { "needed you to stand still", { "SPELL_FAILED_MOVING" }, { "while moving" } },
    { "waited for mana", { "ERR_OUT_OF_MANA" }, { "enough mana" } },
    { "waited for rage", { "ERR_OUT_OF_RAGE" }, { "enough rage" } },
    { "waited for energy", { "ERR_OUT_OF_ENERGY" }, { "enough energy" } },
    { "waited for focus", { "ERR_OUT_OF_FOCUS" }, { "enough focus" } },
    { "waited for runes", { "ERR_OUT_OF_RUNES" }, { "enough runes" } },
    { "waited for runic power", { "ERR_OUT_OF_RUNIC_POWER" }, { "enough runic power" } },
    { "waited for fury", { "ERR_OUT_OF_FURY" }, { "enough fury" } },
    { "waited for holy power", { "ERR_OUT_OF_HOLY_POWER" }, { "enough holy power" } },
    { "waited for combo points", { "ERR_OUT_OF_COMBO_POINTS", "SPELL_FAILED_NO_COMBO_POINTS" }, { "combo points" } },
}
local softOf
local function Bare(t) return (tostring(t):lower():gsub("[%.!%s]+$", "")) end
function Ronin.SoftIssue(issue)
    if not softOf then
        softOf = {}
        for _, e in ipairs(SOFT) do for _, g in ipairs(e[2]) do local t = _G[g]; if type(t) == "string" and t ~= "" and not t:find("%", 1, true) then softOf[Bare(t)] = softOf[Bare(t)] or e[1] end end end
    end
    local sp, msg = tostring(issue):match("^(.-): (.+)$"); if not sp then msg = tostring(issue) end
    local b = Bare(msg); local w = softOf[b]
    if not w then for _, e in ipairs(SOFT) do for _, k in ipairs(e[3]) do if b:find(k, 1, true) then w = e[1]; break end end if w then break end end end
    return sp, w or msg, w ~= nil
end
function Ronin.SoftList(top)
    local out = {}
    for _, t in ipairs(top) do
        local issue, n = t:match("^(.*) x(%d+)$"); local sp, w, known = Ronin.SoftIssue(issue or t)
        out[#out + 1] = (sp and (sp .. (known and " " or ": ")) or (known and "a spell " or "")) .. w .. " x" .. (n or "?")
    end
    return table.concat(out, "; ")
end
end
local function LogTop(issues, n)
    local list = {}
    for k, v in pairs(issues or {}) do list[#list + 1] = { k, v } end
    table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    local out = {}
    for i = 1, math.min(n, #list) do out[#out + 1] = list[i][1] .. " x" .. list[i][2] end
    return out, #list
end
-- 4.8.6 (Ron1n, 15 Dec 2026): opt-in fight summary (/ronin log summary on). ONE chat line after a fight of 20 s or
-- more in which a Ronin macro was pressed: duration, presses, presses without a game error, the most frequent error.
-- Only what the log already counts (presses through the button's UpdateIcon hook, the game's error messages).
function Ronin.FightSummary(issues, presses, secs)
    presses = tonumber(presses) or 0; secs = tonumber(secs) or 0
    if presses < 1 or secs < 20 then return nil end
    local errs, all = 0, {}
    for _, list in pairs(issues or {}) do
        for issue, n in pairs(list) do errs = errs + n; all[issue] = (all[issue] or 0) + n end
    end
    local clean = math.floor(100 * math.max(0, presses - errs) / presses + 0.5)
    local line = GOLD .. "Ronin:|r " .. math.floor(secs + 0.5) .. " s \194\183 " .. presses .. " presses \194\183 " .. clean .. " % clean"
    local top = LogTop(all, 1)[1]
    if top then
        local issue, n = top:match("^(.*) x(%d+)$")
        local sp, msg = Ronin.SoftIssue(issue or top)
        line = line .. " \194\183 " .. (n or "?") .. "x " .. (sp and (sp .. " ") or "") .. msg
    end
    return line
end
function Ronin.LogText(maxIssues)
    local keys = {}
    for k, b in pairs(type(DB.log) == "table" and DB.log or {}) do
        if type(b) == "table" and (b.presses or 0) > 0 then keys[#keys + 1] = k end
    end
    table.sort(keys, function(a, b) return (DB.log[a].presses or 0) > (DB.log[b].presses or 0) end)
    if #keys == 0 then return "No Ronin sequence pressed in combat yet" .. (DB.logOff and " (the log is OFF: /ronin log on)" or "") .. "." end
    local lines = {}
    for _, k in ipairs(keys) do
        local b = DB.log[k]
        local top, total = LogTop(b.issues, maxIssues or 6)
        lines[#lines + 1] = k .. ": " .. (b.presses or 0) .. " presses in " .. (b.fights or 0) .. " fights" ..
            (total == 0 and ", every press went through" or (". Skipped presses (normal): " .. Ronin.SoftList(top) .. (total > #top and " ..." or "")))
        local rnp = Ronin.RnpText and Ronin.RnpText(k, 3)
        if rnp then lines[#lines] = lines[#lines] .. " | could come more often: " .. rnp end
    end
    return table.concat(lines, "\n")
end
-- the styled log (same look as the 4.4.2 reel): white sequence, muted counts, a red bar per refusal, blue spell, gold count
function Ronin.LogRich(maxIssues, maxSeq)
    local keys = {}
    for k, b in pairs(type(DB.log) == "table" and DB.log or {}) do
        if type(b) == "table" and (b.presses or 0) > 0 then keys[#keys + 1] = k end
    end
    table.sort(keys, function(a, b) return (DB.log[a].presses or 0) > (DB.log[b].presses or 0) end)
    if #keys == 0 then
        return DIM .. "No Ronin sequence pressed in combat yet" .. (DB.logOff and " (the log is OFF: /ronin log on)" or "") .. ".|r"
    end
    local lines = {}
    for i, k in ipairs(keys) do
        if maxSeq and i > maxSeq then lines[#lines + 1] = DIM .. "... " .. (#keys - maxSeq) .. " more: press Copy text|r"; break end
        local b = DB.log[k]
        lines[#lines + 1] = WHITE_T .. k .. "|r   " .. DIM .. (b.presses or 0) .. " presses in " .. (b.fights or 0) .. " fights|r"
        local list = {}
        for issue, n in pairs(b.issues or {}) do list[#list + 1] = { issue, n } end
        table.sort(list, function(x, y) if x[2] ~= y[2] then return x[2] > y[2] end return x[1] < y[1] end)
        local rnp = Ronin.RnpText and Ronin.RnpText(k, 3)
        if rnp then lines[#lines + 1] = "      " .. GOLD .. "Could come more often:|r " .. WHITE_T .. rnp .. "|r" end
        if #list == 0 then lines[#lines + 1] = "      " .. OK_ICON .. GREEN .. "every press went through|r" end
        for j = 1, math.min(maxIssues or 6, #list) do
            local issue, n = list[j][1], list[j][2]
            local sp, msg = Ronin.SoftIssue(issue)
            lines[#lines + 1] = "      " .. LOG_BAR .. (sp and (ACCENT .. sp .. "|r " .. WHITE_T .. msg) or (WHITE_T .. msg)) ..
                "|r  " .. GOLD .. "x" .. n .. "|r"
        end
        if #list > (maxIssues or 6) then lines[#lines + 1] = "      " .. DIM .. "+" .. (#list - (maxIssues or 6)) .. " more|r" end
        lines[#lines + 1] = " "
    end
    return table.concat(lines, "\n")
end
function Ronin.ShowLog()
    local f = ShowCopy("Ronin log", "Skipped presses are normal, the next press goes on. /ronin log show: in the chat. /ronin log reset clears it.", "")
    f.text = nil; f.eb:ClearFocus()
    f.sf:Hide()
    if not f.info then
        f.info = f:CreateFontString(nil, "OVERLAY", FONT_TEXT)
        f.info:SetPoint("TOPLEFT", 20, -70); f.info:SetPoint("RIGHT", -20, 0)
        f.info:SetJustifyH("LEFT"); f.info:SetJustifyV("TOP"); f.info:SetSpacing(6)
    end
    if not f.logCopy then
        f.logCopy = MakeButton(f, "Copy text", 110, 24, true)
        f.logCopy:SetPoint("BOTTOMRIGHT", -14, 14)
        f.logCopy:SetScript("OnClick", function()
            ShowCopy("Ronin log", "Ctrl+C copies it. With the Ronin Client you do not need this: it sends it by itself after you play.", Ronin.LogText(8))
        end)
    end
    f.info:SetText(Ronin.LogRich(5, 6)); f.info:Show()
    FitInfo(f, 36)
    f.logCopy:Show()
end
-- 4.6.2 (Ron1n, 10 Dec 2026): News button on the welcome screen. The same "what is new" items as the release image
-- (social4/release/<version>.json, filled in by the build), one under the other, in the Ronin style.
Ronin.NEWS = { version = "5.7.2", headline = "Paladin repaired, and more", feedback = "Please press Update in /ronin. One fight sent with the Ronin Client (ron1n.cc/client.html) shows us if a repair is really good. Thank you!", items = {
    { "Paladin: Judgment repaired", "Hammer of Wrath comes in Avenging Wrath. Please tell us if it works for you" },
    { "Class Guide in /ronin", "How your macro plays, your keys and tips, for your spec" },
    { "Demonology Warlock", "The game's Single-Button Assistant plays between our steps" },
    { "Healers: one Heal macro", "One friend and the whole group in one, built again from zero" },
    { "WoW: Forever, leveling", "Steps wait for their spell and come by themselves" },
    { "Every spell of the guides", "All 34 Retail specs checked again, missing spells added" }
} }
function Ronin.NewsUnseen()
    local N = Ronin.NEWS
    return type(N) == "table" and N.version and DB and DB.newsSeen ~= N.version and true or false
end
function Ronin.NewsText()
    local N = Ronin.NEWS
    if type(N) ~= "table" or type(N.items) ~= "table" then return DIM .. "No news in this version.|r" end
    local out = { GOLD .. "Ronin " .. tostring(N.version) .. "|r  " .. WHITE_T .. tostring(N.headline or "") .. "|r", "" }
    for i, it in ipairs(N.items) do
        out[#out + 1] = GOLD .. string.format("%02d", i) .. "|r   " .. WHITE_T .. tostring(it[1]) .. "|r"
        out[#out + 1] = "      " .. DIM .. tostring(it[2]) .. "|r"
    end
    if type(N.feedback) == "string" and N.feedback ~= "" then
        out[#out + 1] = ""
        out[#out + 1] = GOLD .. "Feedback|r   " .. WHITE_T .. N.feedback .. "|r"
    end
    return table.concat(out, "\n")
end
function Ronin.ShowNews()
    local N = Ronin.NEWS or {}
    local f = ShowCopy("Ronin news", "What is new in this version. Every change, one by one: the changelog on CurseForge.", "")
    f.text = nil; f.eb:ClearFocus()
    f.sf:Hide()
    if not f.info then
        f.info = f:CreateFontString(nil, "OVERLAY", FONT_TEXT)
        f.info:SetPoint("TOPLEFT", 20, -70); f.info:SetPoint("RIGHT", -20, 0)
        f.info:SetJustifyH("LEFT"); f.info:SetJustifyV("TOP"); f.info:SetSpacing(6)
    end
    f.info:SetText(Ronin.NewsText()); f.info:Show()
    FitInfo(f, 12)
    if DB and N.version then DB.newsSeen = N.version end
    if Ronin.NewsBadge then Ronin.NewsBadge() end
end
-- 26 Dec 2026 (Ron1n): a plain page with the name Links, only pictures and links, no words that ask for anything (Blizzard's add-on rules, point 5: no
-- requests for donations in the game). Links cannot be clicked in game, so they stand in a box to copy. How to send fights stands on the Report page.
Ronin.DISCORD_NAME = "ron1nsoul"
Ronin.LINKS = {
    { pic = "Icon", name = "Website", link = "https://ron1n.cc" },
    { pic = "H_rep", name = "Ronin Client", link = "https://ron1n.cc/client.html" },
    { pic = "Get", name = "CurseForge", link = "https://www.curseforge.com/wow/addons/ronin" },
    { pic = "Say", name = "Discord", link = Ronin.DISCORD_NAME },
    { pic = "Cup", name = "Ko-fi", link = "https://ko-fi.com/ron1n90c" },
    { pic = "Heart", name = "Patreon", link = "https://www.patreon.com/RON1N90C" },
}
function Ronin.ShowLinks()
    CreateFrameUI()
    if not UI.pages.links then return end
    if frame:IsShown() then ShowPage("links") else UI.wanted = "links"; frame:Show() end
end
-- 5.0 (Ron1n, 19 Dec 2026): the Report panel (/ronin report, the Report button, the weekly chat line).
-- Anonymous: the report text has no character or realm name; the player pastes it on the site himself.
Ronin.REPORT_LINK = "https://ron1n.cc/report"
function Ronin.ReportPanelText()
    -- 5.3.0 (Ron1n, 21 Dec 2026): many players do not know /ronin log reset or /combatlog: the guide says both
    return table.concat({
        GOLD .. "Help make your macro better|r", "",
        WHITE_T .. "Your report shows how your Ronin macro really plays. It is anonymous and it helps every player of your class.|r", "",
        GOLD .. "01|r   " .. WHITE_T .. "After an update press |r" .. GOLD .. "Clear my log|r" .. WHITE_T .. " (= /ronin log reset): the log counts until you clear it, so old numbers go away.|r",
        GOLD .. "02|r   " .. WHITE_T .. "Play 10 or more fights with your Ronin macro.|r",
        GOLD .. "03|r   " .. WHITE_T .. "Press |r" .. GOLD .. "Open my report|r" .. WHITE_T .. " below, then Ctrl+C.|r",
        GOLD .. "04|r   " .. WHITE_T .. "Paste it on the page below (Ctrl+V), add a few words and send. You get a code to follow it.|r", "",
        GOLD .. "Even better: your combat log|r",
        WHITE_T .. "Type |r" .. GOLD .. "/combatlog|r" .. WHITE_T .. " before you play (again to stop). The game writes the file WoWCombatLog in the Logs folder of your game. Send it on the same page, tab Combat log: your browser removes every name before it is sent.|r", "",
        DIM .. "No character name, no realm, no account: only the macro, your talents and how your macros ran.|r", "",
        WHITE_T .. "This is how we take Ronin to the next level: the good macros become great, and the great ones stay that way. When everyone helps, things move faster and get better, just like a good group in Azeroth.|r", "",
        GOLD .. "Report page|r   " .. DIM .. "copy the link (Ctrl+C) and open it in your browser|r",
    }, "\n")
end
function Ronin.ClearLog()
    if DB then DB.log = {} end
    if Ronin.Outbox then Ronin.Outbox.base = 0 end      -- 29 Dec 2026: else the next fights did not reach the Ronin Client
    Print(GREEN .. "Ronin log cleared. Play a few fights, then /ronin report.|r")
end
function Ronin.ShowReportPanel()
    local f = ShowCopy("Report", "Anonymous. Helps every player of your class.", "")
    f.text = nil; f.eb:ClearFocus()
    f.sf:Hide()
    if not f.info then
        f.info = f:CreateFontString(nil, "OVERLAY", FONT_TEXT)
        f.info:SetPoint("TOPLEFT", 20, -70); f.info:SetPoint("RIGHT", -20, 0)
        f.info:SetJustifyH("LEFT"); f.info:SetJustifyV("TOP"); f.info:SetSpacing(6)
    end
    f.info:SetText(Ronin.ReportPanelText()); f.info:Show()
    if not f.repLink then
        local e = Ronin.CF("EditBox", nil, f, "BackdropTemplate")
        e:SetAutoFocus(false); e:SetFontObject(FONT_EDIT); e:SetHeight(28)
        e:SetTextInsets(10, 10, 0, 0)
        if e.SetBackdrop then
            e:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
            e:SetBackdropColor(0.04, 0.07, 0.15, 0.95); e:SetBackdropBorderColor(0.94, 0.73, 0.36, 0.9)
        end
        e:SetScript("OnEscapePressed", function() f:Hide() end)
        e:SetScript("OnTextChanged", function(self, user) if user then self:SetText(Ronin.REPORT_LINK); self:HighlightText() end end)
        e:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
        f.repLink = e
        f.repOpen = MakeButton(f, "Open my report", 160, 30, true)
        f.repOpen:SetScript("OnClick", function() Ronin.ShowReport() end)
        f.repClear = MakeButton(f, "Clear my log", 140, 30, false)
        f.repClear:SetScript("OnClick", function() Ronin.ClearLog() end)
    end
    local e = f.repLink
    e:ClearAllPoints(); e:SetPoint("TOPLEFT", f.info, "BOTTOMLEFT", 0, -12); e:SetPoint("RIGHT", -20, 0)
    e:SetText(Ronin.REPORT_LINK); e:Show(); e:SetFocus(); e:HighlightText()
    f.repOpen:ClearAllPoints(); f.repOpen:SetPoint("TOPLEFT", e, "BOTTOMLEFT", 0, -12); f.repOpen:Show()
    f.repClear:ClearAllPoints(); f.repClear:SetPoint("LEFT", f.repOpen, "RIGHT", 10, 0); f.repClear:Show()
    f.reportPanel = true
    FitInfo(f, 100)
    return f
end
-- 5.0 (Ron1n): once a week, after a fight with a Ronin macro, ONE gentle chat line (never a window). Clickable.
Ronin.ASK_EVERY = 7 * 24 * 3600
Ronin.ASK_LINE = "Ronin: thanks for your fights! Help make your macro better: "
function Ronin.ReportAskLine()
    return GOLD .. "Ronin:|r thanks for your fights! Help make your macro better: |cfff0bb5c|Hgarrmission:ronin_report|h[/ronin report]|h|r"
end
function Ronin.ReportAsk(presses)
    if not DB or DB.reportAskOff or (presses or 0) <= 0 then return false end
    local now = (type(time) == "function") and time() or 0
    if DB.reportAsk and now - DB.reportAsk < Ronin.ASK_EVERY then return false end
    DB.reportAsk = now
    print(Ronin.ReportAskLine())
    return true
end
do
    local function OnLink(link)
        if type(link) == "string" and link:find("garrmission:ronin_report", 1, true) then
            if Ronin.ShowReportPanel then Ronin.ShowReportPanel() end
        end
    end
    Ronin.OnChatLink = OnLink
    if type(hooksecurefunc) == "function" and type(SetItemRef) == "function" then
        pcall(hooksecurefunc, "SetItemRef", OnLink)
    end
end
local logFrame = Ronin.CF("Frame")
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UI_ERROR_MESSAGE" }) do
    logFrame:RegisterEvent(ev)
end
if not pcall(logFrame.RegisterUnitEvent, logFrame, "UNIT_SPELLCAST_FAILED", "player") then
    pcall(logFrame.RegisterEvent, logFrame, "UNIT_SPELLCAST_FAILED")
end
if not pcall(logFrame.RegisterUnitEvent, logFrame, "UNIT_SPELLCAST_SUCCEEDED", "player") then
    pcall(logFrame.RegisterEvent, logFrame, "UNIT_SPELLCAST_SUCCEEDED")
end
local function LogEvent(_, event, a1, a2, a3)
    if event == "PLAYER_ENTERING_WORLD" then
        if type(C_Timer) == "table" and C_Timer.After then C_Timer.After(8, LogHookButtons) else LogHookButtons() end
        return
    end
    if event == "PLAYER_REGEN_DISABLED" then
        LogHookButtons(); logFight = {}; Ronin.RnpReset()
        logLast.sum.start, logLast.sum.presses = Now(), 0
        return
    end
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if a1 == "player" and InCombatLockdown() then Ronin.RnpCast(a3) end
        return
    end
    if not LogOn() then return end
    if event == "PLAYER_REGEN_ENABLED" then
        LogFlush()
        if Ronin.ReportAsk then pcall(Ronin.ReportAsk, logLast.sum.presses or 0) end
        if DB.logSummary and Ronin.FightSummary then
            local line = Ronin.FightSummary(logFight, logLast.sum.presses or 0, logLast.sum.start and (Now() - logLast.sum.start) or 0)
            if line then print(line) end     -- plain line: it already starts with "Ronin:"
        end
        logLast.sum.start, logLast.sum.presses = nil, 0
        for key, issues in pairs(logFight) do
            local top, total = LogTop(issues, 1)
            local _, cnt = next(issues)
            if total > 0 and not logHinted[key] and DB.logChat then   -- Ron1n, 25 Dec 2026: no chat lines unless /ronin log show
                local worst = 0
                for _, v in pairs(issues) do if v > worst then worst = v end end
                if worst >= 3 then
                    logHinted[key] = true
                    Print(GOLD .. "Ronin log|r " .. key .. ": " .. top[1] .. ". See all: |cffffffff/ronin log|r. No more chat lines: |cffffffff/ronin log hide|r.")
                end
            end
        end
        logFight = {}
        LogHookButtons()
        return
    end
    if not InCombatLockdown() then return end
    if event == "UI_ERROR_MESSAGE" then
        local msg = type(a2) == "string" and a2 or (type(a1) == "string" and a1) or nil
        if msg and not LOG_IGNORE[msg] then LogPend(msg, nil) end
    elseif event == "UNIT_SPELLCAST_FAILED" then
        if a1 == "player" then LogPend(nil, a3) end
    end
end
logFrame:SetScript("OnEvent", LogEvent)
Ronin.LogEvent = function(event, ...) LogEvent(logFrame, event, ...) end
Ronin.LogFlush = LogFlush


-- ---------------------------------------------------------------------------
-- 4.6: LENGTH IN YOUR LANGUAGE. GSE stores spell IDs and writes every spell in the client's language; its editor and
-- the game count LETTERS (GSE GetMacroEditorTextLength: strlenutf8, comment lines left out) and stop at 255. A step
-- that fits in English can be longer in German, French, Russian... So Ronin measures every step of every Ronin
-- sequence the way YOUR client writes it: spell IDs -> names in your language (C_Spell.GetSpellName / GetSpellInfo).
-- ---------------------------------------------------------------------------
local function LocalName(tok)
    local id = tonumber(tok)
    if not id or id < 20 then return nil end   -- 13 / 14 = your trinkets, not spells
    if type(C_Spell) == "table" and type(C_Spell.GetSpellName) == "function" then
        local ok, n = pcall(C_Spell.GetSpellName, id); if ok and type(n) == "string" and n ~= "" then return n end
    end
    if type(GetSpellInfo) == "function" then
        local ok, n = pcall(GetSpellInfo, id); if ok and type(n) == "string" and n ~= "" then return n end
    end
    return nil
end
local function Letters(text)
    local keep = {}
    for line in (text .. "\n"):gmatch("(.-)\r?\n") do
        if not line:match("^%s*%-%-") then keep[#keep + 1] = line end
    end
    local body = table.concat(keep, "\n")
    -- GSE writes one space after the conditions and after every ;
    local more = select(2, body:gsub("%][^%s%[]", "")) + select(2, body:gsub(";%S", ""))
    if type(strlenutf8) == "function" then return strlenutf8(body) + more end
    return select(2, body:gsub("[^\128-\191]", "")) + more
end
-- the step as your client writes it: every spell ID in /cast, /castsequence, /use lines becomes its local name
function Ronin.LocalText(macro)
    local out = {}
    for raw in (tostring(macro) .. "\n"):gmatch("(.-)\n") do
        local line = raw
        local cmd, body = line:match("^(%s*/cast%S*%s+)(.*)$")
        if not cmd then cmd, body = line:match("^(%s*/use%s+)(.*)$") end
        if cmd then
            -- brackets ([form:1]) and reset=12/target keep their numbers: set them aside first
            local keep = {}
            body = body:gsub("%b[]", function(b) keep[#keep + 1] = b; return "\1" .. string.char(64 + #keep) .. "\2" end)
            body = body:gsub("reset=%S+", function(b) keep[#keep + 1] = b; return "\1" .. string.char(64 + #keep) .. "\2" end)
            body = body:gsub("%f[%w](%d+)%f[^%w]", function(num) return LocalName(num) or num end)
            body = body:gsub("\1(.)\2", function(c) return keep[c:byte() - 64] end)
            line = cmd .. body
        end
        out[#out + 1] = line
    end
    return table.concat(out, "\n")
end
local function Steps(node, out)
    if type(node) ~= "table" then return out end
    if type(node.macro) == "string" then out[#out + 1] = node.macro end
    local ks = {}
    for k in pairs(node) do if type(k) == "number" then ks[#ks + 1] = k end end
    table.sort(ks)
    for _, k in ipairs(ks) do Steps(node[k], out) end
    return out
end
-- 5.5: A STEP THAT FITS IN YOUR LANGUAGE (a player's report: 255 of 5,202 steps were too long in Italian). Before a Retail
-- sequence goes to GSE, every version is measured in the client's language: first the key line gets shorter (one Alt spell,
-- then no Ctrl), then a step that is still too long goes without its key line (the next press has it), and only then the
-- least used spell line (the last one before the filler) is left out. The rotation stays the same. English: no change.
do
local function StepNodes(node, out)
    if type(node) ~= "table" then return out end
    if type(node.macro) == "string" then out[#out + 1] = node end
    for _, v in ipairs(node) do StepNodes(v, out) end
    return out
end
local function LocalLetters(text) return Letters(Ronin.LocalText(text)) end
local KEYIDS
local function KeyLinesOf(spec)
    if KEYIDS and KEYIDS[spec] then return KEYIDS[spec] end
    local K = Ronin.KEYLINES and Ronin.KEYLINES[spec]
    if not K then return nil end
    KEYIDS = KEYIDS or {}
    local t = {}
    for i, l in ipairs(K) do t[i] = type(Ronin.MacroToIDs) == "function" and Ronin.MacroToIDs(l) or l end
    KEYIDS[spec] = t
    return t
end
-- the line to leave out: the last spell line before the filler that is not a big cooldown, a key, a sequence or the pet
local function Spare(lines)
    local casts = {}
    for i, l in ipairs(lines) do
        if l:find("^/cast") and not l:find("%[mod:") then casts[#casts + 1] = i end
    end
    for k = #casts - 1, 2, -1 do
        local l = lines[casts[k]]
        if l:find("^/cast ") and not l:find("combat", 1, true) and not l:find("form", 1, true) and not l:find("pet", 1, true) then return casts[k] end
    end
    return nil
end
function Ronin.FitLocale(seq, limit)
    limit = limit or 255
    local M = type(seq) == "table" and type(seq.MetaData) == "table" and seq.MetaData or {}
    local spec = Ronin.KEYLINES and Ronin.KEYLINES[M.Name] and M.Name or tonumber(M.SpecID)
    local K = spec and KeyLinesOf(spec)
    if not K or type(seq.Versions) ~= "table" then return 0, 0, 0 end
    local keys, cut, spells = 0, 0, 0
    for _, v in pairs(seq.Versions) do
        local nodes, over = type(v) == "table" and StepNodes(v.Actions, {}) or {}, false
        for _, a in ipairs(nodes) do if LocalLetters(a.macro) > limit then over = true break end end
        if over then
            local steps, at = {}, {}
            for _, a in ipairs(nodes) do
                for _, l in ipairs(K) do
                    local x, y = a.macro:find(l, 1, true)
                    if x and (a.macro:sub(y + 1, y + 1) == "\n" or y == #a.macro) then
                        steps[#steps + 1] = { before = a.macro:sub(1, x - 1), after = a.macro:sub(y + 1) }
                        at[#at + 1] = a
                        break
                    end
                end
            end
            -- 5.6.1: first make room in this language too, so Shift, Ctrl and Alt stay in as many steps as possible
            Ronin.MakeRoom(steps, spec, limit, v.Label == "Leveling", LocalLetters, K)
            for i, l in ipairs(Ronin.FitKeys(steps, spec, limit, LocalLetters, K)) do
                local t = steps[i].before .. l .. steps[i].after
                if t ~= at[i].macro then at[i].macro = t; keys = keys + 1 end
            end
            for _, a in ipairs(nodes) do
                while LocalLetters(a.macro) > limit do
                    local lines, d = {}, nil
                    for l in (a.macro .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = l end
                    -- the rotation comes first: this one step goes without its key line (your next press has it)
                    for i, l in ipairs(lines) do if l:find("%[mod:") and not l:find("castsequence", 1, true) then d = i break end end
                    if not d then d = Spare(lines); if d then spells = spells + 1 end end
                    if not d then break end
                    table.remove(lines, d); a.macro = table.concat(lines, "\n"); cut = cut + 1
                end
            end
        end
    end
    return keys, cut, spells
end
end
-- 4.8.6 (Ron1n, 15 Dec 2026): the modifier keys of a macro, read from its OWN lines ([mod:shift] / [mod:ctrl] /
-- [mod:alt] -> spell), so the tooltip can never disagree with what the macro does. Spells as IDs are shown in the
-- client's language (C_Spell / GetSpellInfo), English name as the fallback on Retail.
do
    local ORDER = { "shift", "ctrl", "alt" }
    local SHOWN = { shift = "Shift", ctrl = "Ctrl", alt = "Alt" }
    local NAME_OF
    local function SpellText(tok)
        local id = tonumber(tok)
        if not id then return tok end
        local n = LogSpellName(id)
        if n and n:sub(1, 1) ~= "#" then return n end
        if not NAME_OF and type(Ronin.RETAIL_IDS) == "table" then
            NAME_OF = {}
            for name, i in pairs(Ronin.RETAIL_IDS) do NAME_OF[i] = NAME_OF[i] or name end
        end
        return (NAME_OF and NAME_OF[id]) or n or tok
    end
    function Ronin.ModKeys(key)
        local seq = Ronin.Sequences and Ronin.Sequences[key]
        local out = {}
        if type(seq) ~= "table" then return out end
        local found, seen = {}, {}
        local idx = {}
        for i in pairs(seq.Versions or {}) do idx[#idx + 1] = i end
        table.sort(idx, function(a, b) return tostring(a) < tostring(b) end)
        for _, i in ipairs(idx) do
            for _, m in ipairs(Steps(seq.Versions[i].Actions or seq.Versions[i], {})) do
                for line in m:gmatch("[^\n]+") do
                    local cmd, body = line:match("^%s*/(%a+)%s+(.*)$")
                    if cmd == "cast" or cmd == "castsequence" or cmd == "use" then
                        for clause in (body .. ";"):gmatch("([^;]*);") do
                            local mods = {}
                            for cond in clause:gmatch("%[([^%]]*)%]") do
                                for part in cond:gmatch("[^,]+") do
                                    local ms = part:match("^%s*mod:([%a/]+)%s*$")
                                    if ms then for one in ms:gmatch("%a+") do mods[one:lower()] = true end end
                                end
                            end
                            local sp = clause:gsub("%b[]", ""):gsub("^%s*reset=%S+%s*", ""):gsub("^%s+", ""):gsub("%s+$", "")
                            if cmd == "castsequence" then sp = sp:match("^([^,]*)") or sp end
                            sp = sp:gsub("^!", ""):gsub("%s+$", "")
                            if sp ~= "" and sp:lower() ~= "null" then
                                for mod in pairs(mods) do
                                    if SHOWN[mod] then
                                        local txt = SpellText(sp)
                                        found[mod] = found[mod] or {}
                                        seen[mod] = seen[mod] or {}
                                        if not seen[mod][txt] then seen[mod][txt] = true; found[mod][#found[mod] + 1] = txt end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        for _, mod in ipairs(ORDER) do
            if found[mod] then out[#out + 1] = { key = SHOWN[mod], spells = found[mod] } end
        end
        return out
    end
end
-- every step over the limit in this client's language: { key, label, step, letters }
function Ronin.LocaleCheck(limit, only)   -- only = a list of macros; all 178 at once hold the game for half a second
    limit = limit or 255
    local over, n, worst = {}, 0, 0
    local keys = {}
    if only then for _, k in ipairs(only) do keys[#keys + 1] = k end else for k in pairs(Ronin.Sequences) do keys[#keys + 1] = k end end
    table.sort(keys)
    for _, key in ipairs(keys) do
        local seq = Ronin.Sequences[key]
        if type(seq) == "table" and Ronin.LEVELS[key] then seq = { MetaData = seq.MetaData, Versions = Ronin.LEVELS[key] } end
        if type(seq) == "table" and Ronin.CopySeq then seq = Ronin.CopySeq(seq); pcall(Ronin.FitLocale, seq) end   -- as GSE gets it
        for _, v in ipairs(type(seq) == "table" and seq.Versions or {}) do
            if type(v) == "table" and not v.Auto then
                for i, m in ipairs(Steps(v.Actions, {})) do
                    local len = Letters(Ronin.LocalText(m)); n = n + 1
                    if len > worst then worst = len end
                    if len > limit then over[#over + 1] = { key, tostring(v.Label), i, len } end
                end
            end
        end
    end
    return over, n, worst
end
local function ClientLocale() return type(GetLocale) == "function" and GetLocale() or "?" end
Ronin.lenKnown = {}   -- the answer for the same macros does not change until the next login
function Ronin.LocaleText(only)
    if only then
        local k = table.concat(only, " ")
        if not Ronin.lenKnown[k] then Ronin.lenKnown[k] = (Ronin.LocaleTextNow(only)) end
        return Ronin.lenKnown[k]
    end
    return Ronin.LocaleTextNow()
end
function Ronin.LocaleTextNow(only)
    local over, n, worst = Ronin.LocaleCheck(255, only)
    if #over == 0 then
        return "Length (" .. ClientLocale() .. "): all " .. n .. " steps fit (longest " .. worst .. " of 255 letters)", 0
    end
    local list = {}
    for i = 1, math.min(8, #over) do local o = over[i]; list[#list + 1] = o[1] .. " " .. o[2] .. " step " .. o[3] .. " (" .. o[4] .. ")" end
    return "Length (" .. ClientLocale() .. "): " .. #over .. " of " .. n .. " steps over 255 letters: " .. table.concat(list, "; ") ..
        (#over > 8 and " ..." or ""), #over
end

-- ---------------------------------------------------------------------------
-- 4.6: READY BUT NOT PRESSED (in game). While you press a Ronin sequence in combat, Ronin looks at the spells of that
-- sequence at every press: a spell you know that is off cooldown (the global cooldown does not count) and usable
-- (resources, range) but was not cast since the last press counts the time until it is cast. /ronin log shows the
-- spells that waited longest (seconds per minute of pressing): the spots where the macro could cast more.
-- Reads only your own spells; nothing is sent anywhere. Off with the log (/ronin log off).
-- ---------------------------------------------------------------------------
local rnpSpells = {}          -- key -> { id, ... } (plain, unmodified spells of the sequence)
local rnpState = {}           -- key -> { last = t, ready = { [id] = true } }
local rnpCast = {}            -- id -> time of the last cast
local rnpCastName = {}        -- name -> time of the last cast (another ID of the same spell)
local CastSince
local function Secret(v) return type(issecretvalue) == "function" and issecretvalue(v) end
Ronin.Secret = Secret
local function SpellIdOf(tok)
    local id = tonumber(tok)
    if id then return id end
    if type(C_Spell) == "table" and type(C_Spell.GetSpellInfo) == "function" then
        local ok, info = pcall(C_Spell.GetSpellInfo, tok)
        if ok and type(info) == "table" and info.spellID then return info.spellID end
    end
    return nil
end
local function RnpList(key)
    if rnpSpells[key] then return rnpSpells[key] end
    local seq = Ronin.Sequences[key]
    local out, seen = {}, {}
    if type(seq) == "table" then
        for _, v in ipairs(Ronin.AllVersions(key)) do
            for _, m in ipairs(Steps(type(v) == "table" and v.Actions or {}, {})) do
                for line in (m .. "\n"):gmatch("(.-)\n") do
                    local cmd, body = line:match("^%s*/(%a+)%s+(.*)$")
                    if cmd == "cast" or cmd == "castsequence" then
                        for clause in (body .. ";"):gmatch("([^;]*);") do
                            local cond = clause:match("%[(.-)%]")
                            if not (cond and cond:find("mod") and not cond:find("nomod")) then
                                local c = clause:gsub("%b[]", ""):gsub("reset=%S+", "")
                                for rawtok in c:gmatch("[^,]+") do
                                    local tok = rawtok:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^!", "")
                                    local id = tok ~= "" and tok:lower() ~= "null" and SpellIdOf(tok)
                                    if id and id ~= 1229376 and not seen[id] then seen[id] = true; out[#out + 1] = id end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    -- 4.6 beta5: only ROTATION COOLDOWNS count (base cooldown 3-60 s, or charges). A filler (Tiger Palm) is always
    -- ready by design, and big cooldowns / defensives (Fortifying Brew) are kept for the right moment on purpose.
    local rot = {}
    for _, id in ipairs(out) do if Ronin.RnpRotation(id) then rot[#rot + 1] = id end end
    rnpSpells[key] = rot
    return rot
end
function Ronin.RnpRotation(id)
    local ms
    if type(GetSpellBaseCooldown) == "function" then
        local ok, a = pcall(GetSpellBaseCooldown, id); if ok and type(a) == "number" and not Secret(a) then ms = a end
    end
    if ms and ms >= 3000 and ms <= 60000 then return true end
    if type(C_Spell) == "table" and type(C_Spell.GetSpellCharges) == "function" then
        local ok, ch = pcall(C_Spell.GetSpellCharges, id)
        if ok and type(ch) == "table" and type(ch.maxCharges) == "number" and not Secret(ch.maxCharges) and ch.maxCharges > 1 then return true end
    end
    return false
end
local function Known(id)
    if type(IsPlayerSpell) == "function" then local ok, k = pcall(IsPlayerSpell, id); if ok and k then return true end end
    if type(IsSpellKnown) == "function" then local ok, k = pcall(IsSpellKnown, id); if ok and k then return true end end
    if type(IsPlayerSpell) == "function" then
        for _, r in ipairs((Ronin.RANKIDS or {})[id] or {}) do local ok, k = pcall(IsPlayerSpell, r); if ok and k then return true end end
    end
    return false
end
-- 0 = ready (the global cooldown does not count), > 0 = on cooldown, nil = the client hides it.
-- Midnight: startTime / duration are secret in combat (SecretWhenCooldownsRestricted); isActive and isOnGCD never are.
local function CooldownLeft(id)
    if type(C_Spell) == "table" and type(C_Spell.GetSpellCooldown) == "function" then
        local ok, cd = pcall(C_Spell.GetSpellCooldown, id)
        if not ok or type(cd) ~= "table" then return nil end
        local active, ongcd = cd.isActive, cd.isOnGCD
        if active ~= nil and not Secret(active) then
            if not active then return 0 end
            if ongcd ~= nil and not Secret(ongcd) and ongcd then return 0 end
            -- active and not the GCD: on cooldown (time left only when it is readable)
            local st, du = cd.startTime, cd.duration
            if type(st) == "number" and type(du) == "number" and not Secret(st) and not Secret(du) then
                if du <= 1.6 then return 0 end
                return math.max(0.01, st + du - Now())
            end
            return 1
        end
        local st, du = cd.startTime, cd.duration
        if st == nil or Secret(st) or Secret(du) or type(st) ~= "number" or type(du) ~= "number" then return nil end
        if st == 0 or du <= 1.6 then return 0 end
        return math.max(0, st + du - Now())
    elseif type(GetSpellCooldown) == "function" then
        local ok, st, du = pcall(GetSpellCooldown, id)
        if not ok or type(st) ~= "number" then return nil end
        if st == 0 or du <= 1.6 then return 0 end
        return math.max(0, st + du - Now())
    end
    return nil
end
local function Usable(id)
    if type(C_Spell) == "table" and type(C_Spell.IsSpellUsable) == "function" then
        local ok, u = pcall(C_Spell.IsSpellUsable, id)
        if ok and not Secret(u) then return u and true or false end
        return nil
    end
    if type(IsUsableSpell) == "function" then
        local ok, u = pcall(IsUsableSpell, id); if ok then return u and true or false end
    end
    return nil
end
-- nil = no charges (normal cooldown spell), true = every charge is full, false = recharging or unreadable
local function ChargesFull(id)
    if type(C_Spell) ~= "table" or type(C_Spell.GetSpellCharges) ~= "function" then return nil end
    local ok, ch = pcall(C_Spell.GetSpellCharges, id)
    if not ok or type(ch) ~= "table" then return nil end
    local mx, cur = ch.maxCharges, ch.currentCharges
    if mx == nil or Secret(mx) or type(mx) ~= "number" or mx <= 1 then return nil end
    if cur == nil or Secret(cur) or type(cur) ~= "number" then return false end
    return cur >= mx
end
function Ronin.RnpSample(key)
    if not LogOn() or not key then return end
    local now = Now()
    local st = rnpState[key]
    if not st then st = { last = now, ready = {} }; rnpState[key] = st end
    local dt = math.min(0.6, math.max(0, now - (st.last or now)))
    local b = LogBucket(key)
    -- numbers from an older Ronin (other rules) start again
    if b.rnpVer ~= ADDON_VERSION then b.rnp, b.rnpTime, b.rnpBlind, b.rnpNoUse, b.rnpVer = {}, 0, nil, nil, ADDON_VERSION end
    b.rnp = type(b.rnp) == "table" and b.rnp or {}
    b.rnpTime = (b.rnpTime or 0) + dt
    st.cd = st.cd or {}
    -- beta7: while the global cooldown runs NOTHING can be pressed, so that time never counts as waiting
    local gcdFree = true
    if type(C_Spell) == "table" and type(C_Spell.GetSpellCooldown) == "function" then
        local okg, g = pcall(C_Spell.GetSpellCooldown, 61304)
        if okg and type(g) == "table" and g.isActive ~= nil and not Secret(g.isActive) then gcdFree = not g.isActive end
    end
    local couldPress = st.gcdFree ~= false
    st.gcdFree = gcdFree
    for _, id in ipairs(RnpList(key)) do
        local left = Known(id) and CooldownLeft(id) or nil
        -- pressed since the last sample: the cast event (ID or name), or the spell went from ready to cooldown
        local pressed = CastSince(id, st.last or 0) or (st.cd[id] == 0 and left ~= nil and left > 0)
        if couldPress and st.ready[id] and not pressed then
            b.rnp[id] = (b.rnp[id] or 0) + dt
        end
        st.cd[id] = left
        local ok = Known(id)
        if ok then
            local left, use = CooldownLeft(id), Usable(id)
            if left == nil then b.rnpBlind = true; ok = false
            else
                -- usable hidden by the client: the cooldown alone decides (marked in the log text)
                if use == nil then b.rnpNoUse = true; use = true end
                ok = (left <= 0.05) and use
                -- 4.6.1: a spell with charges (Fracture, Throw Glaive, Blood Boil, Purifying Brew) has a charge
                -- ready most of the fight while the next one recharges: that is no waste. It only waits when
                -- ALL charges are full (the recharge is lost); unreadable charges = not counted.
                if ok then
                    local full = ChargesFull(id)
                    if full ~= nil then ok = full end
                end
            end
        end
        st.ready[id] = ok or nil
    end
    st.last = now
end
-- a cast of the player (UNIT_SPELLCAST_SUCCEEDED). The event can carry another ID than the macro (talent / hero
-- override of the same spell) or, in a restricted client, a secret value: match by NAME too, and the sample also
-- treats "was ready, now on cooldown" as pressed.
function Ronin.RnpCast(id)
    if id == nil or Secret(id) then return end
    local n = tonumber(id)
    if not n then return end
    rnpCast[n] = Now()
    if type(GetSpellBaseCooldown) == "function" then      -- 5.8: the last big cooldown (30 s and more), for "Not learned, details"
        local ok, ms = pcall(GetSpellBaseCooldown, n)
        if ok and type(ms) == "number" and not Secret(ms) and ms >= 30000 then Ronin.lastBig, Ronin.lastBigT = n, Now() end
    end
    local name = LocalName and LocalName(n)
    if name then rnpCastName[name] = Now() end
end
CastSince = function(id, t)
    if (rnpCast[id] or -1) >= t then return true end
    local name = LocalName and LocalName(id)
    return name ~= nil and (rnpCastName[name] or -1) >= t
end
function Ronin.RnpReset() rnpState = {} end
function Ronin.RnpForget() rnpSpells = {} end
-- "Breath of Fire 8.2 s/min, Keg Smash 3.1 s/min"
function Ronin.RnpText(key, n)
    local b = type(DB.log) == "table" and DB.log[key]
    if not (b and type(b.rnp) == "table" and (b.rnpTime or 0) >= 5) then return nil end
    if b.rnpBlind and next(b.rnp) == nil then return "not measured (this client hides cooldowns in combat)", 0 end
    local list = {}
    for id, sec in pairs(b.rnp) do
        local per = sec * 60 / b.rnpTime
        -- 5.7.2 (R-XS4ZW49N, a level 43 Paladin): Exorcism works only on undead and demons. A spell the game refused because of the KIND of target did
        -- not wait for the macro, so it is no "could come more often".
        local name, wrong = LogSpellName(id) or ("#" .. id), 0
        for _, g in ipairs({ "SPELL_FAILED_BAD_TARGETS", "SPELL_FAILED_BAD_IMPLICIT_TARGETS", "ERR_GENERIC_NO_VALID_TARGETS" }) do
            if type(_G[g]) == "string" and type(b.issues) == "table" then wrong = wrong + (b.issues[name .. ": " .. _G[g]] or 0) end
        end
        if per >= 1 and wrong < 3 then list[#list + 1] = { name, per } end
    end
    table.sort(list, function(x, y) return x[2] > y[2] end)
    if #list == 0 then return "nothing waited" .. (b.rnpNoUse and " (cooldowns only)" or ""), 0 end
    local out = {}
    for i = 1, math.min(n or 3, #list) do out[#out + 1] = list[i][1] .. " " .. string.format("%.1f", list[i][2]) .. " s/min" end
    return table.concat(out, ", ") .. (b.rnpNoUse and " (cooldowns only)" or ""), #list
end

-- ---------------------------------------------------------------------------
-- 4.6: FIRST-RUN GUIDE. The first time /ronin opens, four short pages show how to get a Ronin macro on the bar.
-- /ronin guide opens it again.
-- ---------------------------------------------------------------------------
local GUIDE = {
    { "1 / 4   Pick your macro",
      "Press " .. GREEN .. "Quick Start|r on the welcome screen and Ronin finds the macro for your character.\n\n" ..
      "Prefer to choose? Pick " .. ACCENT .. "Retail|r or " .. ACCENT .. "WoW: Forever|r, then Tank, DPS or Heal. " ..
      "The row with the " .. GOLD .. "gold border|r fits you best: tick it and press " .. GREEN .. "Import|r.\n\n" ..
      DIM .. "Do this out of combat. GSE saves the macro a few seconds later.|r" },
    { "2 / 4   One key, that's it",
      "Type " .. WHITE_T .. "/gse|r, find your macro (its name starts with Ronin) and give it a key, or drag its icon to your bar.\n\n" ..
      "Then press " .. GOLD .. "that one key|r again and again in every fight. Ronin plays the next right spell.\n\n" ..
      GOLD .. "One button is enough.|r Shift, Ctrl and Alt can heal, interrupt or do something extra, whenever you feel ready for them." },
    { "3 / 4   It grows with you",
      GOLD .. "WoW: Forever:|r nothing to do. The macro follows your level from 1 to 60, new spells join in as you learn them.\n\n" ..
      GOLD .. "Retail:|r in dungeons and raids GSE picks the right version. For Delves, a calm start or leveling, choose it in the " ..
      "version list of the macro.\n\n" .. GOLD .. "Talents:|r the Talents button copies the exact build your macro is made for." },
    { "4 / 4   We keep it sharp together",
      WHITE_T .. "/ronin check|r  do your spells and talents fit the macro?\n" ..
      WHITE_T .. "/ronin update|r  get the newest version, your keys stay\n" ..
      WHITE_T .. "/ronin log|r  how your macros ran in your fights\n" ..
      WHITE_T .. "/ronin report|r  send it, anonymous, on ron1n.cc/report\n\n" ..
      "One hunter's report made dozens of macros better. Yours can be the next. " .. GOLD .. "Have fun in Azeroth!|r\n\n" ..
      DIM .. "/ronin guide shows these pages again.|r" },
}
-- 4.6: Auto Self Cast off while a Ronin heal macro is imported (heals then wait for a target instead of healing you)
function Ronin.SelfCastOff()
    if type(GetCVar) ~= "function" or GetCVar("autoSelfCast") ~= "0" then return false end
    for key in pairs(Ronin.Sequences) do
        if key:find("Heal") and StatusOf(key) ~= "none" then return true end
    end
    return false
end
local FONT_GTITLE = RoninFont("RoninFontGuideTitle", F_BOLD, 26, 0.94, 0.73, 0.36)
local FONT_GSTEP  = RoninFont("RoninFontGuideStep", F_MED, 14, 0.27, 0.69, 1.00)
local FONT_GBODY  = RoninFont("RoninFontGuideBody", F_MED, USE_RONIN_FONT and 17 or 18, 0.93, 0.91, 0.96)
-- the guide fills the whole Ronin window (same size as the installer), big text; Start opens the installer itself
function Ronin.ShowGuide(page)
    page = math.max(1, math.min(#GUIDE, tonumber(page) or 1))
    local main = CreateFrameUI()
    if not main:IsShown() then main.guideOpening = true; main:Show(); main.guideOpening = nil end
    local g = main.guide
    if not g then
        g = Ronin.CF("Frame", nil, main, "BackdropTemplate")
        g:SetAllPoints(main)
        g:SetFrameLevel(main:GetFrameLevel() + 30)
        g:EnableMouse(true)
        g:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 2 })
        g:SetBackdropColor(unpack(C.bg))
        g:SetBackdropBorderColor(unpack(C.gold))
        Ronin.Fights(g, 0.30)
        g.head = g:CreateFontString(nil, "OVERLAY", FONT_GSTEP)
        g.head:SetPoint("TOPLEFT", 48, -44)
        g.title = g:CreateFontString(nil, "OVERLAY", FONT_GTITLE)
        g.title:SetPoint("TOPLEFT", g.head, "BOTTOMLEFT", 0, -10)
        g.line = g:CreateTexture(nil, "ARTWORK")
        g.line:SetColorTexture(0.94, 0.73, 0.36, 0.6)
        g.line:SetHeight(2)
        g.line:SetPoint("TOPLEFT", g.title, "BOTTOMLEFT", 0, -14)
        g.line:SetPoint("RIGHT", g, "RIGHT", -48, 0)
        g.body = g:CreateFontString(nil, "OVERLAY", FONT_GBODY)
        g.body:SetPoint("TOPLEFT", g.line, "BOTTOMLEFT", 0, -26)
        g.body:SetPoint("RIGHT", g, "RIGHT", -48, 0)
        g.body:SetJustifyH("LEFT"); g.body:SetJustifyV("TOP")
        if g.body.SetSpacing then g.body:SetSpacing(9) end
        g.gNext = MakeButton(g, "Next", 150, 38, true); g.gNext:SetPoint("BOTTOMRIGHT", -32, 28)
        g.gBack = MakeButton(g, "Back", 120, 38, false); g.gBack:SetPoint("RIGHT", g.gNext, "LEFT", -12, 0)
        g.gSkip = MakeButton(g, "Skip the guide", 150, 38, false); g.gSkip:SetPoint("BOTTOMLEFT", 32, 28)
        g.dots = g:CreateFontString(nil, "OVERLAY", FONT_GSTEP)
        g.dots:SetPoint("BOTTOM", g, "BOTTOM", 0, 40)
        main.guide = g
    end
    local function Done() DB.guideSeen = true; g:Hide() end
    local p = GUIDE[page]
    local num, name = p[1]:match("^(%d+ / %d+)%s+(.*)$")
    g.head:SetText("RONIN GUIDE   " .. (num or ""))
    g.title:SetText(name or p[1])
    g.body:SetText(p[2])
    local d = {}
    for i = 1, #GUIDE do d[#d + 1] = (i == page) and (GOLD .. "|TInterface\\Buttons\\WHITE8X8:10:10|t|r") or (DIM .. "|TInterface\\Buttons\\WHITE8X8:6:6|t|r") end
    g.dots:SetText(table.concat(d, "  "))
    g.gNext.label:SetText(page < #GUIDE and "Next" or "Start")
    g.gNext:SetScript("OnClick", function() if page < #GUIDE then Ronin.ShowGuide(page + 1) else Done() end end)
    g.gBack:SetScript("OnClick", function() Ronin.ShowGuide(page - 1) end)
    g.gSkip:SetScript("OnClick", Done)
    g.gBack:SetShown(page > 1); g.gNext:Show()
    g:Show()
    DB.guideSeen = true
    return g
end

SLASH_RONIN1 = "/ronin"
SLASH_RONIN2 = "/roninforever"
SLASH_RONIN3 = "/roninretail"
SlashCmdList["RONIN"] = function(msg, editbox)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "debug" then Debug(); return end
    if msg == "update" then Ronin.UpdateAll(); return end
    if msg == "retail" or msg == "forever" then Toggle("roles_" .. msg); return end
    if msg == "check" then Ronin.ShowCheck(); return end
    if msg == "report" then Ronin.ShowReportPanel(); return end
    if msg == "quick" or msg == "quick start" or msg == "start" then Ronin.QuickStart(); return end
    if msg == "report text" then Ronin.ShowReport(); return end
    if msg == "report off" then DB.reportAskOff = true; Print("Ronin: no more weekly report line (/ronin report on brings it back)."); return end
    if msg == "report on" then DB.reportAskOff = nil; Print("Ronin: the weekly report line is on."); return end
    if msg == "combatlog" and Ronin.CombatLog then Ronin.CombatLog.Toggle(); return end
    if msg == "rhythm" and Ronin.Rhythm then CreateFrameUI(); Ronin.Rhythm.Show(); return end
    if msg == "guide" then Ronin.ShowGuide(1); return end
    if msg == "skin" or msg == "skins" then CreateFrameUI(); ShowPage("home"); frame:Show(); if Ronin.ShowSkins then Ronin.ShowSkins() end; return end
    if msg == "news" then Ronin.ShowNews(); return end
    if msg == "links" or msg == "help ronin" or msg == "send" then Ronin.ShowLinks(); return end
    if msg == "lang" or msg == "length" then
        local t, n = Ronin.LocaleText()
        Print((n == 0 and GREEN or GOLD) .. t .. "|r"); return
    end
    if msg == "log" then Ronin.ShowLog(); return end
    if msg == "log debug" then Ronin.LogHookButtons(); ShowCopy("Ronin log debug", "Send this to Ron1n if /ronin log stays empty.", Ronin.LogDebug()); return end
    if msg == "log reset" then Ronin.ClearLog(); return end
    if msg == "log hide" then DB.logChat = nil; Print("Ronin log: no more chat messages. It still counts in the background (/ronin log shows it, /ronin log show brings the messages back)."); return end
    if msg == "log show" then DB.logChat = true; Print("Ronin log: chat messages " .. GREEN .. "ON|r again."); return end
    if msg == "log off" then DB.logOff = true; Print("Ronin log " .. RED .. "OFF|r (/ronin log on starts it again)."); return end
    if msg == "log summary on" then DB.logSummary = true; Print("Ronin fight summary " .. GREEN .. "ON|r: one chat line after every fight of 20 s or more with a Ronin macro (/ronin log summary off)."); return end
    if msg == "log summary off" then DB.logSummary = nil; Print("Ronin fight summary " .. RED .. "OFF|r."); return end
    if msg == "log summary" then Print("Ronin fight summary is " .. (DB.logSummary and (GREEN .. "ON|r") or (RED .. "OFF|r")) .. ": /ronin log summary on | off"); return end
    if msg == "log on" then DB.logOff = nil; Ronin.LogHookButtons(); Print("Ronin log " .. GREEN .. "ON|r: it counts what the game refuses while your Ronin macros run (/ronin log)."); return end
    if msg == "talents warn off" then DB.talWarnOff = true; Print("Ronin talent warning " .. RED .. "OFF|r (/ronin talents warn on)."); return end
    if msg == "talents warn on" then DB.talWarnOff = nil; Print("Ronin talent warning " .. GREEN .. "ON|r: one line when you change spec or talents and your Ronin macro is made for other talents."); return end
    if msg == "talents" then
        local keys = MySequences()
        if #keys == 0 then Print(DIM .. "No Ronin sequence for your spec.|r") else Ronin.ShowTalents(keys, "Talents for your spec") end
        return
    end
    if msg == "help" then
        Print("/ronin  open the installer  |  /ronin update  |  /ronin check  spells you miss  |  /ronin talents  copy the talent string (talents warn off / on)  |  /ronin report  anonymous report for ron1n.cc/report (report off / on)  |  /ronin log  how your macros ran and which spells waited (log hide / show / on / off / reset)  |  /ronin log summary on  one line after each fight (off by default)  |  /ronin lang  step length in your language  |  /ronin news  what is new  |  /ronin guide  |  /ronin retail  |  /ronin forever")
        return
    end
    Toggle(nil)
end

-- Update everything you imported before that has a newer Ronin version (all packs).
local function AllUpdatable()
    local keys = {}
    for key in pairs(Ronin.Sequences) do keys[#keys + 1] = key end
    table.sort(keys)
    return UpdatableKeys(keys)
end
function Ronin.UpdateAll()
    if not EnsureGSE() then Print(RED .. "GSE is not loaded or too old.|r"); return end
    if InCombatLockdown() then Print(RED .. "Leave combat first.|r"); return end
    local keys = AllUpdatable()
    if #keys == 0 then Print(GREEN .. "Everything you imported is up to date.|r"); return end
    -- 4.4.3: level range only -> fix GSE's stored copy, the rest goes through the import
    local lvl, left = {}, {}
    for _, key in ipairs(keys) do if StatusOf(key) == "level" then lvl[#lvl + 1] = key else left[#left + 1] = key end end
    if #lvl > 0 then
        local _, rest = Ronin.FixLevel(lvl)
        for _, key in ipairs(rest) do left[#left + 1] = key end
    end
    keys = left
    if #keys == 0 then return end
    local byReg = {}
    for _, key in ipairs(keys) do
        local reg = PACK_OF[key] and PACK_OF[key].regkey or "Ronin"
        byReg[reg] = byReg[reg] or {}
        table.insert(byReg[reg], key)
    end
    local done = 0
    -- 4.6: in place first (no merge, no doubles), then import what GSE does not have
    local before0 = Snapshot(keys)
    local nrep, rest = Ronin.ReplaceStored(keys)
    if nrep > 0 then
        local isRest = {}
        for _, k in ipairs(rest) do isRest[k] = true end
        local repl = {}
        for _, k in ipairs(keys) do if not isRest[k] then repl[#repl + 1] = k end end
        RecordImport(repl, before0)
        Ronin.needReload = true
        Print(GREEN .. "Updated " .. nrep .. " sequence(s) in place.|r Type |cffffffff/reload|r so GSE reads them. Your binds stay the same.")
        for reg, list in pairs(byReg) do
            local keep = {}
            for _, k in ipairs(list) do if isRest[k] then keep[#keep + 1] = k end end
            byReg[reg] = #keep > 0 and keep or nil
        end
    end
    for reg, list in pairs(byReg) do
        local before = Snapshot(list)
        local ok, err = Ronin.InstallBatch(list, true, reg)
        if ok then RecordImport(list, before); AfterImportCheck(list); done = done + #list else Print(RED .. "Update failed: " .. tostring(err)) end
    end
    if done > 0 then
        Print(GREEN .. "Updated " .. done .. " sequence(s).|r Your binds stay the same.")
    end
end

local loginCheck = Ronin.CF("Frame")
loginCheck:RegisterEvent("PLAYER_LOGIN")
loginCheck:SetScript("OnEvent", function()
    if type(C_Timer) ~= "table" or not C_Timer.After then return end
    C_Timer.After(6, function()
        if not EnsureGSE() then return end
        local ok, keys = pcall(AllUpdatable)
        if ok and #keys > 0 then
            local nl = 0
            for _, key in ipairs(keys) do if StatusOf(key) == "level" then nl = nl + 1 end end
            if nl > 0 then
                Print(GOLD .. "GSE plays another level range than your level in " .. nl .. " WoW: Forever macro(s).|r Type |cffffffff/ronin update|r (out of combat).")
            end
            if #keys > nl then
                Print(GOLD .. (#keys - nl) .. " of your Ronin sequence(s) have an update.|r Type |cffffffff/ronin update|r or open |cffffffff/ronin|r and press Update.")
            end
        end
        DB.toolsHint = ADDON_VERSION   -- 4.8: the News line at login replaces the old tools hint
        -- 4.6: heal macros cast on [] (your friendly target, otherwise yourself): that needs the game's Auto Self Cast
        if Ronin.SelfCastOff and Ronin.SelfCastOff() and not DB.selfCastHint then
            DB.selfCastHint = true
            Print(GOLD .. "Your Ronin heal macros heal yourself through the game option Auto Self Cast, and it is off.|r Turn it on: Options, Combat, Auto Self Cast.")
        end
    end)
end)

-- WoW: Forever: at level 10 and 40 the macros get the next level range (Update sets it)
local levelCheck = Ronin.CF("Frame")
levelCheck:RegisterEvent("PLAYER_LEVEL_UP")
-- 4.4.4: learning Bear Form (quest) / Dire Bear Form opens the next range of the Bear macros
pcall(levelCheck.RegisterEvent, levelCheck, "LEARNED_SPELL_IN_TAB")
levelCheck:SetScript("OnEvent", function(_, event, newLevel)
    if event == "LEARNED_SPELL_IN_TAB" then
        local id = tonumber(newLevel)
        local GATED = { [5487] = 1, [9634] = 1, [768] = 1, [71] = 1, [2458] = 1, [399956] = 1, [16511] = 1, [15407] = 1, [400574] = 1 }
        if not GATED[id] then return end
        -- 4.5: the auto version switches by itself when GSE compiles again (new spell, level up, login, talents)
        if type(Ronin.AUTO) == "table" then
            Print(GOLD .. "New stance or form learned.|r Your Ronin macros use it by themselves (GSE switches out of combat).")
            return
        end
        if type(C_Timer) ~= "table" or not C_Timer.After then return end
        C_Timer.After(3, function()
            if not EnsureGSE() then return end
            local ok, keys = pcall(AllUpdatable)
            if ok and #keys > 0 then
                Print(GOLD .. "New form learned: your Bear macros can use the next level range.|r Type |cffffffff/ronin update|r (out of combat).")
            end
        end)
        return
    end
    if newLevel ~= 10 and newLevel ~= 40 then return end
    if type(C_Timer) ~= "table" or not C_Timer.After then return end
    C_Timer.After(3, function()
        if not EnsureGSE() then return end
        local ok, keys = pcall(AllUpdatable)
        if ok and #keys > 0 then
            Print(GOLD .. "Level " .. newLevel .. ": your WoW: Forever macros have a new level range.|r Type |cffffffff/ronin update|r (out of combat).")
        end
    end)
end)

-- 4.8.6 (Ron1n, 15 Dec 2026): SPEC / TALENT WARNING. After you change spec or talents (not at login, never in combat),
-- ONE chat line when a Ronin macro you imported for that spec is made for other talents: the same comparison as
-- /ronin check (your loadout against the macro's talent strings, Data_Meta.lua). WoW: Forever has no talent strings:
-- there the line comes when your talent tree now points to another Ronin macro than the one you imported.
-- /ronin talents warn off | on.
do
    local W = { frame = Ronin.CF("Frame"), ready = false, pending = false, waiting = false, last = nil }
    for _, ev in ipairs({ "PLAYER_LOGIN", "PLAYER_REGEN_ENABLED", "PLAYER_SPECIALIZATION_CHANGED", "ACTIVE_PLAYER_SPECIALIZATION_CHANGED",
        "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED" }) do
        pcall(W.frame.RegisterEvent, W.frame, ev)
    end
    function W.Imported(key)
        local ok, st = pcall(Ronin.StatusOf, key)
        return ok and st ~= nil and st ~= "none"
    end
    function Ronin.TalentWarning()
        if not EnsureGSE() then return nil end
        if IsRetailClient() then
            local okc, res = pcall(Ronin.Check)
            if not okc or type(res) ~= "table" then return nil end
            local best
            for _, r in ipairs(res) do
                if r.tal and W.Imported(r.name) and (not best or r.tal.diff < best.tal.diff) then best = r end
            end
            local sig = tostring(PlayerSpec()) .. "|" .. tostring(LoadoutString())
            if not best or best.tal.diff == 0 then return nil, sig end
            return GOLD .. "Ronin:|r your talents differ from the " .. best.name .. " build (" .. best.tal.diff .. " talents) - |cffffffff/ronin talents|r", sig
        end
        local tree, treeName, _, entry = ForeverTree()
        if not tree or type(entry) ~= "table" then return nil end
        local sig = "F" .. tostring(tree)
        for k = 2, #entry do if W.Imported(entry[k]) then return nil, sig end end
        local other
        for _, e in ipairs(FOREVER_TREES[select(2, UnitClass("player")) or ""] or {}) do
            if e ~= entry then for k = 2, #e do if not other and W.Imported(e[k]) then other = e[k] end end end
        end
        if not other then return nil, sig end
        return GOLD .. "Ronin:|r your talents now point to " .. tostring(treeName) .. ": your imported " .. other ..
            " is made for another talent tree - the Ronin macro for " .. tostring(treeName) .. " is " .. tostring(entry[2]) .. " (|cffffffff/ronin forever|r)", sig
    end
    function W.Run()
        W.waiting = false
        if InCombatLockdown() then W.pending = true; return end
        W.pending = false
        if DB.talWarnOff then return end
        local ok, line, sig = pcall(Ronin.TalentWarning)
        if not ok then return end
        if sig and sig == W.last then return end      -- once per change
        W.last = sig or W.last
        if line then print(line) end     -- plain line: it already starts with "Ronin:"
    end
    function W.OnEvent(_, event)
        if event == "PLAYER_LOGIN" then
            -- the login itself fires spec / talent events: they set the baseline, no line at login
            if type(C_Timer) == "table" and C_Timer.After then
                C_Timer.After(15, function()
                    local ok, _, sig = pcall(Ronin.TalentWarning); if ok then W.last = sig end
                    W.ready = true
                end)
            end
            return
        end
        if event == "PLAYER_REGEN_ENABLED" then
            if W.pending and W.ready and not W.waiting then W.waiting = true; C_Timer.After(2, W.Run) end
            return
        end
        if not W.ready or W.waiting or type(C_Timer) ~= "table" or not C_Timer.After then return end
        W.waiting = true
        C_Timer.After(3, W.Run)    -- the talent events come in bursts: read once when they settle
    end
    W.frame:SetScript("OnEvent", W.OnEvent)
    Ronin.TalentWarnEvent = function(event) W.OnEvent(W.frame, event) end
end

local seqCount = 0
for _ in pairs(Ronin.Sequences) do seqCount = seqCount + 1 end
-- 4.8 (Ron1n, 13 Dec 2026): after a new Ronin version the login chat says ONLY "Ronin - GSE Suite - New Update, please
-- check News" (the News button on the welcome screen); otherwise the usual one line. RoninDB is only there after
-- ADDON_LOADED, so the line is printed on PLAYER_LOGIN.
function Ronin.LoginLine()
    if Ronin.NewsUnseen and Ronin.NewsUnseen() then
        return GOLD .. "Ronin - GSE Suite|r - New Update, please check |cffffffffNews|r"
    end
    return ACCENT .. "Ronin V" .. ADDON_VERSION .. "|r loaded (" .. seqCount .. " sequences: Retail V" .. PACKS.retail.version ..
        ", Forever V" .. PACKS.forever.version .. "). Type |cffffffff/ronin|r"
end
local loginLine = Ronin.CF("Frame")
loginLine:RegisterEvent("PLAYER_LOGIN")
loginLine:SetScript("OnEvent", function() print(Ronin.LoginLine()) end)
