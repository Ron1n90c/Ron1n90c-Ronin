-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. No copying, selling or republishing without written permission. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- Made by sim/take.py, never by hand. The order that is best with the spells of your level: { spell you must have, order, more steps }. The number in front is the mark of the steps (Skill.lua).
local _, Ronin = ...
Ronin.ROUND = {
    RoninFDPS_Hunter_MM_AoE = {
        [1080027145] = { { false, "DCADEBBDABECD" } },      -- level 18 to 25
        [30060629] = { { false, "DFCBEDCAADADDDDDDCBAB" } },      -- level 26 to 39
    },
    RoninFDPS_Hunter_Surv_AoE = {
        [2029979953] = { { false, "CEECAECAEBCDCBBDBBCCADBE" } },      -- level 40 to 60
    },
    RoninFDPS_Priest = {
        [1575716321] = { { 8092, "CEECDEBCECCBCCDBECCDDE", { "/stopmacro [channeling]\n/cast [mod:shift,@player]2050;[mod:ctrl]8122;[mod:alt,@player]17\n/castsequence [nomod] reset=target 589, 8092, 8092" } } },      -- level 10 to 19
        [1597678279] = { { 8092, "FBBDDFEEFFDBEFEFDECFCDECFFEFDB", { "/stopmacro [channeling]\n/cast [mod:shift,@player]2050;[mod:ctrl]8122;[mod:alt,@player]17\n/castsequence [nomod] reset=target 589, 8092, 8092" } } },      -- level 20 to 29
        [1072153308] = { { 8092, "BBFEEFEFFDFFECEDEDDECBCFEFB", { "/stopmacro [channeling]\n/cast [mod:shift,@player]2050;[mod:ctrl]8122;[mod:alt,@player]17\n/castsequence [nomod] reset=target 589, 8092, 8092" } } },      -- level 30 to 39
    },
    RoninFDPS_Shaman_Ele_AoE = {
        [2071085832] = { { false, "DBACBBABCBEBECBDA" } },      -- level 40 to 60
    },
    RoninFDPS_Shaman_Ele = {
        [1823976755] = { { false, "ACBBCABCC" } },      -- level 32 to 39
    },
    RoninFDPS_Shaman_Enh = {
        [1372791089] = { { false, "BACDBBBBDA" } },      -- level 40 to 60
    },
    RoninFDPS_Warlock_Demo_AoE = {
        [1828472990] = { { 980, "EDBDBBCDAECDCBAABDBBACCDA", { "/stopmacro [channeling,nomod]\n/cast [mod:shift]689;[mod:ctrl]5782;[mod:alt,@cursor]5740\n/castsequence [nomod] reset=target/24 980, null\n/cast [nomod] 686" } } },      -- level 10 to 29
    },
    RoninFDPS_Warlock_Destro = {
        [818792506] = { { 980, "ABBCECEACDAAE", { "/cast [mod:shift]689;[mod:ctrl]5782;[mod:alt,@cursor]5740\n/cast [nopet,nodead]697\n/petattack\n/castsequence [nomod] reset=target 980, 686\n/cast [nomod] 686" } } },      -- level 10 to 19
        [1413750842] = { { 980, "CCECAAEEAEAACBBBADEDACABECEAAA", { "/cast [mod:shift]689;[mod:ctrl]5782;[mod:alt,@cursor]5740\n/cast [nopet,nodead]697\n/petattack\n/castsequence [nomod] reset=target 980, 686\n/cast [nomod] 686" } } },      -- level 20 to 24
        [977661419] = { { 980, "AABACAEEABBEECDEEEBCACDCEA", { "/cast [mod:shift]689;[mod:ctrl]5782;[mod:alt,@cursor]5740\n/cast [nopet,nodead]697\n/petattack\n/castsequence [nomod] reset=target 980, 686\n/cast [nomod] 686" } } },      -- level 25 to 39
    },
    RoninFDPS_Warrior_Fury = {
        [360925395] = { { 1240193, "BEBEBBEBDECEBCECDBBEEDDECDBEA", { "/targetenemy [noexists][dead]\n/cast [nostance:1] 2457\n/startattack\n/cast [mod:shift]402927;[mod:ctrl]1715;[mod:alt]5246\n/cast [nomod] 1240193\n/cast [nomod] 78" } } },      -- level 20 to 23
        [1167087664] = { { 1240193, "BEEDBECBBBDECECBBBCCCBEDDBBEA", { "/targetenemy [noexists][dead]\n/cast [nostance:1] 2457\n/startattack\n/cast [mod:shift]402927;[mod:ctrl]1715;[mod:alt]5246\n/cast [nomod] 1240193\n/cast [nomod] 78" } } },      -- level 24 to 39
    },
    RoninFDPS_Warrior = {
        [1198544171] = { { 1240193, "BACAABBADBADDADADDDDDABDDADACA", { "/targetenemy [noexists][dead]\n/cast [nostance:1] 2457\n/startattack\n/cast [mod:shift]402927;[mod:ctrl]1715;[mod:alt]5246\n/cast [nomod] 1240193\n/cast [nomod] 78" } } },      -- level 20 to 23
        [148641966] = { { 1240193, "BBDABBBBABCEBBAEBACE", { "/targetenemy [noexists][dead]\n/cast [nostance:1] 2457\n/startattack\n/cast [mod:shift]402927;[mod:ctrl]1715;[mod:alt]5246\n/cast [nomod] 1240193\n/cast [nomod] 78" } } },      -- level 24 to 39
    },
    RoninFPVP_Hunter_BM = {
        [505715560] = { { false, "ABEABGBBFBCAACADEBFEADGB" } },      -- level 40 to 60
    },
    RoninFPVP_Hunter_MM = {
        [1311326448] = { { false, "AABACACADADAAAC" } },      -- level 12 to 19
        [1254271304] = { { false, "ACBCEACD" } },      -- level 20 to 39
        [1904502990] = { { false, "AACACACDADBABAAAA" } },      -- level 6 to 11
    },
    RoninFPVP_Hunter_Surv = {
        [1079847037] = { { false, "BABBDECCCCDBBDBEBBA" } },      -- level 16 to 24
    },
    RoninFPVP_Mage_Arcane = {
        [879160878] = { { false, "CDDBCCCBCCCCAB" } },      -- level 40 to 60
    },
    RoninFPVP_Mage_Fire = {
        [2109795697] = { { false, "CCAACBABBBACCCACBBBBABABBA" } },      -- level 22 to 39
    },
    RoninFPVP_Mage_Frost = {
        [1855563012] = { { false, "CDBDADBCADBDA" } },      -- level 40 to 60
    },
    RoninFPVP_Shaman_Enh = {
        [655734723] = { { false, "BCCBCBCCBBCBBABCBBBB" } },      -- level 40 to 60
    },
    RoninFPVP_Warrior_Arms = {
        [2034082702] = { { false, "CCAEABAEDACDAB" } },      -- level 10 to 11
        [2079314409] = { { false, "FACADCFBABBDFBDBAEECBBD" } },      -- level 12 to 23
        [2025001771] = { { false, "CABDECCBDCCFB" } },      -- level 24 to 39
        [1090838253] = { { false, "DCBBDBADBDDCADACACAADB" } },      -- level 8 to 9
    },
    RoninFPVP_Warrior_Fury = {
        [948782512] = { { false, "EBCBECDDBDACDBADADBDD" } },      -- level 10 to 11
        [410789531] = { { false, "ADBEEDBBCEABCFFBCB" } },      -- level 12 to 23
        [1309420883] = { { false, "CAAADBDAADACBDCBBCABAD" } },      -- level 8 to 9
    },
}
