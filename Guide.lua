-- Copyright (c) 2026 Ron1n90c (Ron1n). All rights reserved. RONIN-AP1-2299356FE73A918DF5186BE8090E45069983149A
-- The Class Guide: how each macro plays, tips, and what is hard. Made by tools/class_guide.py.
local _, Ronin = ...
Ronin.GUIDE, Ronin.GUIDE_OF = {}, {}
local function G(how, tips, note, seqs)
    local g = { how = how, tips = tips, note = note }
    for _, k in ipairs(seqs) do if not Ronin.GUIDE_OF[k] then Ronin.GUIDE_OF[k] = g end end; Ronin.GUIDE[#Ronin.GUIDE + 1] = g
end
-- Protection Warrior, Retail
G("Shield Slam and Thunder Clap make rage, Shield Block and Ignore Pain keep you alive. All of it on one key.", { "Taunt stays your own press: put it on its own key for tank swaps.", "Charge and Heroic Leap are yours, so the macro never moves you." }, nil, { "RoninWarrior_Thane", "RoninWarrior_Colossus" })
-- Protection Paladin, Retail
G("Builds Holy Power and keeps Shield of the Righteous and Consecration going.", { "Stand in your Consecration: it is a big part of your protection.", "Hand of Reckoning stays your own press." }, nil, { "RoninPaladin_Lightsmith", "RoninPaladin_Templar" })
-- Guardian Druid, Retail
G("Mangle and Thrash make rage, Ironfur spends it. The macro shifts you into Bear Form by itself.", { "Growl stays your own press.", "Big hit coming? Shift is Frenzied Regeneration." }, nil, { "RoninDruid_Elune", "RoninDruid_Claw" })
-- Brewmaster Monk, Retail
G("Keg Smash comes as often as it can, and the brews take care of your Stagger.", { "Provoke and Roll stay yours.", "Red Stagger bar? One extra press of Purifying Brew by hand never hurts." }, nil, { "RoninBrewmaster_Harmony", "RoninBrewmaster_ShadoPan" })
-- Vengeance Demon Hunter, Retail
G("Fracture makes souls, Spirit Bomb and Soul Cleave spend them. Demon Spikes comes by itself.", { "Infernal Strike and Torment stay yours." }, nil, { "RoninDH_Vengeance_Aldrachi", "RoninDH_Vengeance_Annihil" })
-- Blood Death Knight, Retail
G("Marrowrend keeps Bone Shield up, Death Strike turns runic power into healing.", { "Took a big hit? Shift is an extra Death Strike.", "Dark Command stays your own press." }, nil, { "RoninDK_Blood_Deathbringer", "RoninDK_Blood_Sanlayn" })
-- Protection Warrior, WoW: Forever
G("Sunder Armor, Revenge and Shield Slam hold the target, Shield Block takes the hits.", { "The macro grows with you: new spells join in as you learn them.", "It keeps you in Defensive Stance. Taunt stays your own press." }, nil, { "RoninForever_Warrior", "RoninForever_Warrior_AoE" })
-- Protection Paladin, WoW: Forever
G("Keeps your seal up, uses Judgement and Holy Strike, and Holy Shield when you have it.", { "The macro grows with you: new spells join in as you learn them.", "It starts your melee swing by itself.", "Consecration costs much mana: in the normal macro it is on Alt." }, nil, { "RoninForever_Paladin", "RoninForever_Paladin_AoE" })
-- Shock Prot Paladin, WoW: Forever
G("Protection with Holy Shock: Holy Shield, Holy Strike and Holy Shock come as soon as they are ready.", { "You need the talents Holy Shock (Holy) and Holy Shield (Protection).", "More threat on one target, but it drinks much mana: keep Blessing of Wisdom up.", "Divine Favor stays your own press: right before a Holy Shock, or before a big heal." }, nil, { "RoninForever_Paladin_Shock", "RoninForever_Paladin_Shock_AoE" })
-- Feral Druid (Bear), WoW: Forever
G("Maul and Primal Bite hold the target, Lacerate bleeds it. It shifts you into Bear Form and never cancels it.", { "The macro grows with you: new spells join in as you learn them.", "Before you learn Bear Form (level 10) it casts Wrath.", "Playing Cat too? Put both macros on two buttons." }, nil, { "RoninForever_Druid", "RoninForever_Druid_AoE" })
-- Unholy Death Knight, Retail
G("Festering Strike opens wounds, Scourge Strike bursts them, Death Coil spends runic power.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Your ghoul comes by itself." }, nil, { "RoninDPS_DK_Unholy_Rider", "RoninDPS_DK_Unh_Rider_AoE", "RoninDPS_DK_Unholy_Sanlayn", "RoninDPS_DK_Unh_Sanlayn_AoE" })
-- Frost Death Knight, Retail
G("Obliterate spends runes, Frost Strike spends runic power, and Pillar of Frost comes on time.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more." }, nil, { "RoninDPS_DK_Frost_Deathbr", "RoninDPS_DK_Frost_Dbr_AoE", "RoninDPS_DK_Frost_Rider", "RoninDPS_DK_Frost_Rider_AoE" })
-- Havoc Demon Hunter, Retail
G("Eye Beam, Blade Dance and Chaos Strike in order, with Metamorphosis for the big moments.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Fel Rush and Vengeful Retreat stay yours. The Hunt flies to your target: look where you land." }, nil, { "RoninDPS_DH_Havoc_Aldrachi", "RoninDPS_DH_Hav_Aldr_AoE", "RoninDPS_DH_Havoc_FelScarred", "RoninDPS_DH_Hav_Fel_AoE" })
-- Devourer Demon Hunter, Retail
G("Consume collects souls, Reap and Void Ray spend them, Void Metamorphosis is your strong time.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Void Ray is a channel: stand still while it runs." }, "Hard for one button: Blizzard lets no macro see how many souls you have collected. Ronin plays your core spells, but in big packs a good player by hand does clearly more damage. We keep working on it.", { "RoninDPS_DH_Devourer_Annih", "RoninDPS_DH_Dev_Annih_AoE", "RoninDPS_DH_Dev_VoidScar", "RoninDPS_DH_Dev_VScar_AoE" })
-- Feral Druid, Retail
G("Keeps Rake and Rip on the target and bites with what is left. It shifts you into Cat Form.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Prowl stays yours." }, nil, { "RoninDPS_Feral_Claw", "RoninDPS_Feral_Claw_AoE", "RoninDPS_Feral_Wildstalker", "RoninDPS_Feral_Wild_AoE" })
-- Balance Druid, Retail
G("Keeps Moonfire and Sunfire up, builds Astral Power and spends it on Starsurge or Starfall.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "New target? Your DoTs start again with it." }, nil, { "RoninDPS_Balance_Keeper", "RoninDPS_Bal_Keeper_AoE", "RoninDPS_Balance_Elune", "RoninDPS_Bal_Elune_AoE" })
-- Beast Mastery Hunter, Retail
G("Everything can be played while you run. Your pet does most of the work.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Your pet is called and revived by itself (out of combat for a new one)." }, nil, { "RoninDPS_BM_PackLeader", "RoninDPS_BM_PackLeader_AoE", "RoninDPS_BM_DarkRanger", "RoninDPS_BM_DarkRanger_AoE" })
-- Marksmanship Hunter, Retail
G("Aimed Shot and Rapid Fire do the damage, Steady Shot fills your Focus between them.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Stand still for Aimed Shot. Moving is what costs this spec the most." }, "Hard for one button: Blizzard lets no macro see when Precise Shots is active and how much Focus you have. Ronin plays your core spells, but in big packs a good player by hand does clearly more damage. We keep working on it.", { "RoninDPS_MM_DarkRanger", "RoninDPS_MM_DarkRanger_AoE", "RoninDPS_MM_Sentinel", "RoninDPS_MM_Sentinel_AoE" })
-- Survival Hunter, Retail
G("A melee spec: Kill Command builds, Raptor Strike spends, Wildfire Bomb comes on time.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Stay close to your target. Harpoon and Disengage stay yours." }, nil, { "RoninDPS_SV_PackLeader", "RoninDPS_SV_PackLeader_AoE", "RoninDPS_SV_Sentinel", "RoninDPS_SV_Sentinel_AoE" })
-- Arcane Mage, Retail
G("Builds Arcane Charges and lets them go with Arcane Barrage. Surge and Touch come together.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Stand still for the big burst with Arcane Surge." }, nil, { "RoninDPS_Arc_Spellslinger", "RoninDPS_Arc_Spell_AoE", "RoninDPS_Arc_Sunfury", "RoninDPS_Arc_Sun_AoE" })
-- Fire Mage, Retail
G("Fire Blast is pressed while Fireball is cast, and Pyroblast follows with Hot Streak.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Flamestrike is placed under your cursor." }, "Hard for one button: Blizzard lets no macro see when Heating Up and Hot Streak are active. Ronin plays your core spells, but a good player by hand does clearly more damage. We keep working on it.", { "RoninDPS_Fire_Frostfire", "RoninDPS_Fire_FF_AoE", "RoninDPS_Fire_Sunfury", "RoninDPS_Fire_Sun_AoE" })
-- Frost Mage, Retail
G("Frostbolt builds, Flurry and Ice Lance use it, Glacial Spike is the big hit.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Blizzard is placed under your cursor." }, nil, { "RoninDPS_Frost_Spellslinger", "RoninDPS_Frost_Spell_AoE", "RoninDPS_Frost_Frostfire", "RoninDPS_Frost_FF_AoE" })
-- Windwalker Monk, Retail
G("Never the same spell twice in a row: this is what the spec wants, and the macro does it for you.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Fists of Fury is a channel: do not run out of range while it hits." }, "Hard for one button: Blizzard lets no macro see how much Chi you have. Ronin plays your core spells, but in big packs a good player by hand does clearly more damage. We keep working on it.", { "RoninDPS_Monk_WW_ShadoPan", "RoninDPS_Monk_WW_SPan_AoE", "RoninDPS_Monk_WW_Conduit", "RoninDPS_Monk_WW_Cond_AoE" })
-- Retribution Paladin, Retail
G("Builds Holy Power and spends it at once. In Avenging Wrath the game turns Judgment into Hammer of Wrath.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Shift is Word of Glory: it costs Holy Power, so use it when you need it." }, nil, { "RoninDPS_Paladin_Ret_Herald", "RoninDPS_Pal_Ret_Herald_AoE", "RoninDPS_Paladin_Ret_Templar", "RoninDPS_Pal_Ret_Templar_AoE" })
-- Assassination Rogue, Retail
G("Keeps Garrote and Rupture on the target, Mutilate builds, Envenom spends.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Poisons and Stealth stay yours.", "\"Not enough energy\" is normal: the macro waits and goes on." }, "Hard for one button: Blizzard lets no macro see your combo points and your energy. Ronin plays your core spells, but in big packs a good player by hand does clearly more damage. We keep working on it.", { "RoninDPS_Rogue_Assa_Fateb", "RoninDPS_Rogue_Assa_FB_AoE" })
-- Outlaw Rogue, Retail
G("Sinister Strike and Pistol Shot build, Dispatch and Between the Eyes spend.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Poisons and Stealth stay yours.", "\"Not enough energy\" is normal: the macro waits and goes on." }, "Hard for one button: Blizzard lets no macro see which Roll the Bones buffs you got and when Opportunity is active. Ronin plays your core spells, but a good player by hand does clearly more damage. We keep working on it.", { "RoninDPS_Rogue_Out_Trickst", "RoninDPS_Rogue_Out_Trick_AoE" })
-- Subtlety Rogue, Retail
G("Shadow Dance opens the strong time, Shadowstrike and Eviscerate use it.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Poisons and Stealth stay yours. Backstab hits harder from behind.", "\"Not enough energy\" is normal: the macro waits and goes on." }, nil, { "RoninDPS_Rogue_Sub_Trickst", "RoninDPS_Rogue_Sub_Trick_AoE", "RoninDPS_Rogue_Sub_Deathst", "RoninDPS_Rogue_Sub_DS_AoE" })
-- Elemental Shaman, Retail
G("Keeps Flame Shock up, builds Maelstrom and spends it on Elemental Blast or Earthquake.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Earthquake is placed under your cursor." }, nil, { "RoninDPS_Ele_Farseer", "RoninDPS_Ele_Farseer_AoE", "RoninDPS_Ele_Stormbringer", "RoninDPS_Ele_Storm_AoE" })
-- Enhancement Shaman, Retail
G("Melee hits build Maelstrom Weapon, Lightning Bolt spends it.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Weapon buffs stay yours: put them on before the pull." }, "Hard for one button: Blizzard lets no macro see how many stacks of Maelstrom Weapon you have. Ronin plays your core spells, but in big packs a good player by hand does clearly more damage. We keep working on it.", { "RoninDPS_Enh_Stormbringer", "RoninDPS_Enh_Storm_AoE", "RoninDPS_Enh_Totemic", "RoninDPS_Enh_Totemic_AoE" })
-- Affliction Warlock, Retail
G("Keeps your DoTs on the target and spends Soul Shards on Unstable Affliction.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Your Felhunter is called by itself before the pull.", "Ctrl is Command Demon: it interrupts with the Felhunter." }, nil, { "RoninDPS_Aff_Hellcaller", "RoninDPS_Aff_Hellcaller_AoE", "RoninDPS_Aff_SoulHarvester", "RoninDPS_Aff_SoulHarv_AoE" })
-- Demonology Warlock, Retail
G("Shadow Bolt makes shards, Hand of Gul'dan turns them into imps, the Tyrant makes them stronger.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Your Felguard is called by itself.", "Stand still as much as you can: most of your spells are cast.", "The Single-Button Assistant does not have to be on your bar." }, "Blizzard lets no macro see your procs and your shards. Its own Single-Button Assistant can, so it now plays between our steps. That is all Blizzard allows, and the best version we can make right now. A good player by hand still does more damage.", { "RoninDPS_Demo_Diabolist", "RoninDPS_Demo_Diab_AoE", "RoninDPS_Demo_SoulHarvester", "RoninDPS_Demo_SoulH_AoE" })
-- Destruction Warlock, Retail
G("Incinerate and Conflagrate build shards, Chaos Bolt spends them.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Your Imp is called by itself.", "Rain of Fire is placed under your cursor." }, nil, { "RoninDPS_Destro_Hellcaller", "RoninDPS_Destro_Hell_AoE", "RoninDPS_Destro_Diabolist", "RoninDPS_Destro_Diab_AoE" })
-- Fury Warrior, Retail
G("Bloodthirst and Raging Blow build rage, Rampage spends it and keeps you enraged.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Charge and Heroic Leap are yours, so the macro never moves you." }, nil, { "RoninDPS_Fury_Slayer", "RoninDPS_Fury_Slayer_AoE", "RoninDPS_Fury_Thane", "RoninDPS_Fury_Thane_AoE" })
-- Arms Warrior, Retail
G("Colossus Smash opens the strong time, Mortal Strike and Execute fill it.", { "Two macros: the normal one for one or two targets, the AoE macro for three or more.", "Charge and Heroic Leap are yours, so the macro never moves you." }, nil, { "RoninDPS_Arms_Slayer", "RoninDPS_Arms_Slayer_AoE", "RoninDPS_Arms_Colossus", "RoninDPS_Arms_Colossus_AoE" })
-- Restoration Druid, Retail
G("Puts heals over time on your friends early, so that big hits hurt less.", { "It heals the friend under your mouse, then your friendly target, then you.", "Tranquility and Ironbark stay yours: keep them for the big moments.", "Nobody hurt? Use the Damage macro." }, nil, { "RoninHeal_Resto_Keeper", "RoninHeal_Resto_Wildstalk", "RoninHeal_Resto_Damage" })
-- Mistweaver Monk, Retail
G("Heals and fights at the same time: Renewing Mist moves around, Vivify reaches everyone who has it.", { "It heals the friend under your mouse, then your friendly target, then you.", "Revival and Life Cocoon stay yours: keep them for the big moments.", "Nobody hurt? Use the Damage macro." }, nil, { "RoninHeal_Mist_Conduit", "RoninHeal_Mist_Harmony", "RoninHeal_Mist_Damage" })
-- Holy Paladin, Retail
G("Holy Shock comes as often as it can, and Holy Power goes into Word of Glory or Light of Dawn.", { "It heals the friend under your mouse, then your friendly target, then you.", "Lay on Hands, Aura Mastery and the Blessings stay yours.", "Nobody hurt? Use the Damage macro." }, nil, { "RoninHeal_Holy_Herald", "RoninHeal_Holy_Lightsmith", "RoninHeal_Holy_Damage" })
-- Restoration Shaman, Retail
G("Riptide first, then Healing Wave for one friend or Chain Heal for many.", { "It heals the friend under your mouse, then your friendly target, then you.", "Spirit Link and Healing Tide Totem stay yours: keep them for the big moments.", "Nobody hurt? Use the Damage macro." }, nil, { "RoninHeal_RShaman_Farseer", "RoninHeal_RShaman_Totemic", "RoninHeal_RShaman_Damage" })
-- Feral Druid (Cat), WoW: Forever
G("Keeps Rake and Rip up, Claw builds, Ferocious Bite spends. It shifts you into Cat Form.", { "The macro grows with you: new spells join in as you learn them.", "Before level 20 it casts Moonfire and Wrath.", "Many mobs or too much damage? Press the Bear macro.", "\"Not enough energy\" is normal: the macro waits and goes on." }, nil, { "RoninFDPS_Druid_Cat", "RoninForever_Druid_AoE" })
-- Balance Druid, WoW: Forever
G("Keeps Moonfire and Insect Swarm up and fills with Wrath and Starfire.", { "The macro grows with you: new spells join in as you learn them.", "Drink between pulls: mana is what decides here." }, nil, { "RoninFDPS_Druid_Balance", "RoninFDPS_Druid_Balance_AoE" })
-- Beast Mastery Hunter, WoW: Forever
G("Hunter's Mark and Serpent Sting first, then your shots, with your pet in front.", { "The macro grows with you: new spells join in as you learn them.", "Your pet is called and revived by itself.", "Stay out of melee range for your shots." }, nil, { "RoninFDPS_Hunter", "RoninFDPS_Hunter_AoE" })
-- Marksmanship Hunter, WoW: Forever
G("Hunter's Mark and Serpent Sting first, then Aimed Shot and Sniper Shot.", { "The macro grows with you: new spells join in as you learn them.", "Your pet is called and revived by itself.", "Stand still for Aimed Shot, and stay out of melee range." }, nil, { "RoninFDPS_Hunter_MM", "RoninFDPS_Hunter_MM_AoE" })
-- Survival Hunter, WoW: Forever
G("A melee spec: Raptor Strike, Mongoose Bite and Strider Kick, shots only on the way in.", { "The macro grows with you: new spells join in as you learn them.", "Your pet is called and revived by itself.", "Stay close to your target." }, nil, { "RoninFDPS_Hunter_Surv", "RoninFDPS_Hunter_Surv_AoE" })
-- Arcane Mage, WoW: Forever
G("Frostbolt while you level, then Arcane Blast and Arcane Missiles.", { "The macro grows with you: new spells join in as you learn them.", "Drink between pulls. Shift is Evocation when your mana is low." }, nil, { "RoninFDPS_Mage_Arcane", "RoninFDPS_Mage_Arcane_AoE" })
-- Fire Mage, WoW: Forever
G("Fireball is your main spell, Fire Blast comes where it does not block it.", { "The macro grows with you: new spells join in as you learn them.", "Fire Blast reaches only 20 yards.", "Drink between pulls. Shift is Evocation when your mana is low." }, nil, { "RoninFDPS_Mage_Fire", "RoninFDPS_Mage_Fire_AoE" })
-- Frost Mage, WoW: Forever
G("Frostbolt slows and hits, Ice Barrier protects you. A safe way to level.", { "The macro grows with you: new spells join in as you learn them.", "Alt is Frost Nova: root them, walk away, go on.", "Drink between pulls. Shift is Evocation when your mana is low." }, nil, { "RoninFDPS_Mage_Frost", "RoninFDPS_Mage_Frost_AoE" })
-- Mage Wand (any tree), WoW: Forever
G("A few spells first, then your wand finishes the target. It saves much mana while you level.", { "The macro grows with you: new spells join in as you learn them.", "You need a wand. Buy the best one you can use." }, nil, { "RoninFDPS_Mage_Wand" })
-- Retribution Paladin, WoW: Forever
G("Keeps your seal up and uses Judgement and Holy Strike as soon as they are ready.", { "The macro grows with you: new spells join in as you learn them.", "It starts your melee swing by itself.", "Consecration costs much mana: in the normal macro it is on Alt." }, nil, { "RoninFDPS_Paladin_Ret", "RoninFDPS_Paladin_Ret_AoE" })
-- Shockadin Paladin, WoW: Forever
G("Holy damage in melee: Holy Shock with Divine Favor, Judgement and Holy Strike.", { "The macro grows with you: new spells join in as you learn them.", "It starts your melee swing by itself.", "It costs more mana than Retribution. Drink between pulls." }, nil, { "RoninFDPS_Paladin_Shock", "RoninFDPS_Paladin_Shock_AoE" })
-- Priest (Damage), WoW: Forever
G("Shadow Word: Pain first, then Mind Blast and Mind Flay. Before that, Smite.", { "The macro grows with you: new spells join in as you learn them.", "Mind Flay reaches 20 yards: fight inside 20 yards.", "Alt is Power Word: Shield. Put it on before the pull." }, nil, { "RoninFDPS_Priest" })
-- Assassination Rogue, WoW: Forever
G("Builds combo points, finishes with Eviscerate, and from 40 Slice and Dice joins in.", { "The macro grows with you: new spells join in as you learn them.", "Shift is your opener from Stealth. Poisons and Stealth stay yours.", "\"Not enough energy\" is normal: the macro waits and goes on." }, nil, { "RoninFDPS_Rogue_Assassin" })
-- Combat Rogue, WoW: Forever
G("Sinister Strike builds, Eviscerate finishes, and from 40 Slice and Dice joins in.", { "The macro grows with you: new spells join in as you learn them.", "Shift is your opener from Stealth. Poisons and Stealth stay yours.", "\"Not enough energy\" is normal: the macro waits and goes on." }, nil, { "RoninFDPS_Rogue_Combat" })
-- Subtlety Rogue, WoW: Forever
G("Hemorrhage builds, Rupture and Eviscerate finish, Ghostly Strike helps you dodge.", { "The macro grows with you: new spells join in as you learn them.", "Shift is your opener from Stealth. Poisons and Stealth stay yours.", "\"Not enough energy\" is normal: the macro waits and goes on." }, nil, { "RoninFDPS_Rogue_Subtlety" })
-- Enhancement Shaman, WoW: Forever
G("Melee with Stormstrike and shocks. Lightning Bolt is there for the pull.", { "The macro grows with you: new spells join in as you learn them.", "It starts your melee swing by itself.", "Alt puts down your totems. Weapon buffs stay yours." }, nil, { "RoninFDPS_Shaman_Enh", "RoninFDPS_Shaman_Enh_AoE" })
-- Elemental Shaman, WoW: Forever
G("Flame Shock first, then Lightning Bolt, with Chain Lightning when it is ready.", { "The macro grows with you: new spells join in as you learn them.", "Flame Shock reaches only 20 yards.", "Drink between pulls: mana is what decides here." }, nil, { "RoninFDPS_Shaman_Ele", "RoninFDPS_Shaman_Ele_AoE" })
-- Affliction Warlock, WoW: Forever
G("Puts your DoTs on the target and fills with Shadow Bolt.", { "The macro grows with you: new spells join in as you learn them.", "Your demon is called by itself. Life Tap stays yours, a macro cannot see your mana.", "Leveling alone? The Wand macro saves much mana." }, nil, { "RoninFDPS_Warlock_Aff", "RoninFDPS_Warlock_Aff_AoE", "RoninFDPS_Warlock_Aff_Wand" })
-- Demonology Warlock, WoW: Forever
G("Two DoTs and Shadow Bolt, with your demon in front.", { "The macro grows with you: new spells join in as you learn them.", "Your demon is called by itself. Life Tap stays yours, a macro cannot see your mana.", "Leveling alone? The Wand macro saves much mana." }, nil, { "RoninFDPS_Warlock_Demo", "RoninFDPS_Warlock_Demo_AoE", "RoninFDPS_Warlock_Demo_Wand" })
-- Destruction Warlock, WoW: Forever
G("Immolate first, then Conflagrate and your big fire and shadow spells.", { "The macro grows with you: new spells join in as you learn them.", "Your demon is called by itself. Life Tap stays yours, a macro cannot see your mana.", "Shadowburn costs a Soul Shard: use it by hand to finish a target." }, nil, { "RoninFDPS_Warlock_Destro", "RoninFDPS_Warlock_Destro_AoE" })
-- Arms Warrior, WoW: Forever
G("Mortal Strike as often as it is ready, Overpower after a dodge, Rend stays up.", { "The macro grows with you: new spells join in as you learn them.", "It starts your melee swing by itself.", "Battle Shout comes by itself. \"Not enough rage\" is normal: the macro waits and goes on." }, nil, { "RoninFDPS_Warrior", "RoninFDPS_Warrior_AoE" })
-- Fury Warrior, WoW: Forever
G("Bloodthirst and Whirlwind first, Heroic Strike with the rage that is left.", { "The macro grows with you: new spells join in as you learn them.", "It starts your melee swing by itself.", "Battle Shout comes by itself. \"Not enough rage\" is normal: the macro waits and goes on." }, nil, { "RoninFDPS_Warrior_Fury", "RoninFDPS_Warrior_Fury_AoE" })
-- Restoration Druid, WoW: Forever
G("Rejuvenation early, Regrowth and Healing Touch for the big holes.", { "The macro grows with you: new spells join in as you learn them.", "It heals the friend under your mouse, then your friendly target, then you.", "Alone? Use the Damage macro and drink between pulls." }, nil, { "RoninFHeal_Druid", "RoninFHeal_Druid_Damage" })
-- Holy Paladin, WoW: Forever
G("Flash of Light saves mana, Holy Light and Holy Shock are for the big holes.", { "The macro grows with you: new spells join in as you learn them.", "It heals the friend under your mouse, then your friendly target, then you.", "Alone? Use the Damage macro and drink between pulls." }, nil, { "RoninFHeal_Paladin", "RoninFHeal_Paladin_Damage" })
-- Holy / Discipline Priest, WoW: Forever
G("Renew early, then the heal that fits your level.", { "The macro grows with you: new spells join in as you learn them.", "It heals the friend under your mouse, then your friendly target, then you.", "Alone? Use the Damage macro and drink between pulls." }, nil, { "RoninFHeal_Priest", "RoninFHeal_Priest_Damage" })
-- Restoration Shaman, WoW: Forever
G("Riptide first, Healing Wave for one friend, Chain Heal for many.", { "The macro grows with you: new spells join in as you learn them.", "It heals the friend under your mouse, then your friendly target, then you.", "Alone? Use the Damage macro and drink between pulls." }, nil, { "RoninFHeal_Shaman", "RoninFHeal_Shaman_Damage" })
