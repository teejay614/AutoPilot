-- Made by tools/gear_db.py. Which gear is worth having, and what the item list of the game leaves out.
-- The numbers and where things come from were looked up on BG Wiki, December 2026.
return {
-- the augments at the top rank
ranks = {
    ['abyssal beads'] = {max = 15, text = 'STR +15 "Store TP" +5 Physical Damage Limit +6%'},
    ['abyssal beads +1'] = {max = 20, text = 'STR +20 "Store TP" +6 Physical Damage Limit +8%'},
    ['abyssal beads +2'] = {max = 25, text = 'STR +25 "Store TP" +7 Physical Damage Limit +10%'},
    ['acuity belt +1'] = {max = 15, text = 'Magic Accuracy +15 INT +10'},
    ['agwu\'s cap'] = {max = 30, text = '"Magic Atk. Bonus"+25 Magic Damage+15 Accuracy+15 Mag. Acc.+15 Enmity-5'},
    ['agwu\'s gages'] = {max = 30, text = '"Magic Atk. Bonus"+25 Magic burst damage II +6 Accuracy+15 Mag. Acc.+15 MND+5'},
    ['agwu\'s pigaches'] = {max = 30, text = '"Magic Atk. Bonus"+25 "Drain" and "Aspir" potency +15 Accuracy+15 Mag. Acc.+15 Spell interruption rate down 10%'},
    ['agwu\'s robe'] = {max = 30, text = '"Magic Atk. Bonus"+25 Enmity-8 Accuracy+15 Mag. Acc.+15 Magic Damage+10'},
    ['agwu\'s slops'] = {max = 30, text = '"Magic Atk. Bonus"+25 Damage taken -10% Accuracy+15 Mag. Acc.+15 INT+5'},
    ['apeile ring +1'] = {max = 15, text = 'DEF +20 Magic Def. Bonus +5'},
    ['argute stole'] = {max = 15, text = 'INT+10 MND+10 Magic Damage +15 Helix eff. Duration +6%'},
    ['argute stole +1'] = {max = 20, text = 'INT+12 MND+12 Magic Damage +20 Helix eff. Duration +8%'},
    ['argute stole +2'] = {max = 25, text = 'INT+15 MND+15 Magic Damage +25 Helix eff. Duration +10%'},
    ['asn. gorget +1'] = {max = 20, text = 'DEX+12 AGI+12 Evasion +20 "Triple Attack" +3%'},
    ['asn. gorget +2'] = {max = 25, text = 'DEX+15 AGI+15 Evasion +25 "Triple Attack" +4%'},
    ['assassin\'s gorget'] = {max = 15, text = 'DEX+10 AGI+10 Evasion +15 "Triple Attack" +2%'},
    ['aurist\'s cape +1'] = {max = 15, text = 'Accuracy+25 Magic Accuracy+25 INT+25 MND+25'},
    ['bagua charm'] = {max = 15, text = 'MP +30 Luopan Duration +15% Luopan: Absorbs Damage +6%'},
    ['bagua charm +1'] = {max = 20, text = 'MP +40 Luopan Duration +20% Luopan: Absorbs Damage +8%'},
    ['bagua charm +2'] = {max = 25, text = 'MP +50 Luopan Duration +25% Luopan: Absorbs Damage +10%'},
    ['bard\'s charm'] = {max = 15, text = 'DEX+15 CHR+15 "Store TP" +5 Physical Damage Limit +6%'},
    ['bard\'s charm +1'] = {max = 20, text = 'DEX+20 CHR+20 "Store TP" +6 Physical Damage Limit +8%'},
    ['bard\'s charm +2'] = {max = 25, text = 'DEX+25 CHR+25 "Store TP" +7 Physical Damage Limit +10%'},
    ['bathy choker +1'] = {max = 15, text = 'Evasion +15 "Counter" +10'},
    ['beastmaster collar'] = {max = 15, text = 'STR+10 DEX+10 Physical Damage Limit +6% Pet: "Double Attack" +15%'},
    ['bst. collar +1'] = {max = 20, text = 'STR+12 DEX+12 Physical Damage Limit +8% Pet: "Double Attack" +20%'},
    ['bst. collar +2'] = {max = 25, text = 'STR+15 DEX+15 Physical Damage Limit +10% Pet: "Double Attack" +25%'},
    ['cacoethic ring +1'] = {max = 15, text = 'DEX +10 AGI +10'},
    ['cleric\'s torque'] = {max = 15, text = 'INT+10 MND+10 Enmity -15 "Fast Cast" +6%'},
    ['clr. torque +1'] = {max = 20, text = 'INT+12 MND+12 Enmity -20 "Fast Cast" +8%'},
    ['clr. torque +2'] = {max = 25, text = 'INT+15 MND+15 Enmity -25 "Fast Cast" +10%'},
    ['comm. charm +1'] = {max = 20, text = 'STR+12 AGI+12 Magic Damage +20 "Magic Atk. Bonus" +6'},
    ['comm. charm +2'] = {max = 25, text = 'STR+15 AGI+15 Magic Damage +25 "Magic Atk. Bonus" +7'},
    ['commodore charm'] = {max = 15, text = 'STR+10 AGI+10 Magic Damage +15 "Magic Atk. Bonus" +5'},
    ['dgn. collar +1'] = {max = 20, text = 'STR+12 VIT+12 Physical Damage Limit +8% Wyvern: Damage Taken -20%'},
    ['dgn. collar +2'] = {max = 25, text = 'STR+15 VIT+15 Physical Damage Limit +10% Wyvern: Damage Taken -25%'},
    ['dls. torque +1'] = {max = 20, text = 'INT+12 MND+12 Enh. Mag. eff. dur. +20% Enf. Mag. eff. dur. +20%'},
    ['dls. torque +2'] = {max = 25, text = 'INT+15 MND+15 Enh. Mag. eff. dur. +25% Enf. Mag. eff. dur. +25%'},
    ['dragoon\'s collar'] = {max = 15, text = 'STR+10 VIT+10 Physical Damage Limit +6% Wyvern: Damage Taken -15%'},
    ['duelist\'s torque'] = {max = 15, text = 'INT+10 MND+10 Enh. Mag. eff. dur. +15% Enf. Mag. eff. dur. +15%'},
    ['etoile gorget'] = {max = 15, text = 'DEX+15 CHR+15 "Store TP" +5 Physical Damage Limit +6%'},
    ['etoile gorget +1'] = {max = 20, text = 'DEX+20 CHR+20 "Store TP" +6 Physical Damage Limit +8%'},
    ['etoile gorget +2'] = {max = 25, text = 'DEX+25 CHR+25 "Store TP" +7 Physical Damage Limit +10%'},
    ['fi follet cape +1'] = {max = 15, text = '"Fast Cast" +10% Spell Interruption Rate -5%'},
    ['futhark torque'] = {max = 15, text = 'HP +30 STR+10 MND+10 Damage taken -5%'},
    ['futhark torque +1'] = {max = 20, text = 'HP +45 STR+12 MND+12 Damage taken -6%'},
    ['futhark torque +2'] = {max = 25, text = 'HP +60 STR+15 MND+15 Damage taken -7%'},
    ['gelatinous ring +1'] = {max = 15, text = 'VIT +15 HP +100'},
    ['handler\'s earring +1'] = {max = 15, text = 'Accuracy +10 Pet: Accuracy+15 Magic Accuracy+15'},
    ['ikenga\'s clogs'] = {max = 30, text = 'Rng. Atk.+30 "True Shot"+10 Rng. Acc.+15 Mag. Acc.+15 AGI+5'},
    ['ikenga\'s gloves'] = {max = 30, text = 'Rng. Atk.+30 "Subtle Blow"+15 Rng. Acc.+15 Mag. Acc.+15 "Recycle"+10'},
    ['ikenga\'s hat'] = {max = 30, text = 'Rng. Atk.+30 "Magic Atk. Bonus"+45 Rng. Acc.+15 Mag. Acc.+15 "Subtle Blow II"+5'},
    ['ikenga\'s trousers'] = {max = 30, text = 'Rng. Atk.+30 Damage taken -10% Rng. Acc.+15 Mag. Acc.+15 STR+5'},
    ['ikenga\'s vest'] = {max = 30, text = 'Rng. Atk.+30 TP Bonus+200 Rng. Acc.+15 Mag. Acc.+15 Critical hit rate +5%'},
    ['kentarch belt +1'] = {max = 15, text = 'STR +10 DEX +10'},
    ['kgt. beads +1'] = {max = 20, text = 'HP +45 VIT+12 MND+12 Damage taken -6%'},
    ['kgt. beads +2'] = {max = 25, text = 'HP +60 VIT+15 MND+15 Damage taken -7%'},
    ['knight\'s beads'] = {max = 15, text = 'HP +30 VIT+10 MND+10 Damage taken -5%'},
    ['lugra earring +1'] = {max = 15, text = 'DEF +20 STR+8 DEX+8 VIT+8 INT+8'},
    ['mephitas\'s ring +1'] = {max = 15, text = '"Conserve MP" +15 INT +5'},
    ['metamor. ring +1'] = {max = 15, text = 'Magic Accuracy +10 INT+10 MND+10 CHR+10'},
    ['mirage stole'] = {max = 15, text = 'STR+15 DEX+15 "Store TP" +5 Critical hit rate +3%'},
    ['mirage stole +1'] = {max = 20, text = 'STR+20 DEX+20 "Store TP" +6 Critical hit rate +4%'},
    ['mirage stole +2'] = {max = 25, text = 'STR+25 DEX+25 "Store TP" +7 Critical hit rate +5%'},
    ['mnk. nodowa +1'] = {max = 20, text = 'DEX+12 MND+12 Kick Attacks +20 Physical Damage Limit +8%'},
    ['mnk. nodowa +2'] = {max = 25, text = 'DEX+15 MND+15 Kick Attacks +25 Physical Damage Limit +10%'},
    ['monk\'s nodowa'] = {max = 15, text = 'DEX+10 MND+10 Kick Attacks +15 Physical Damage Limit +6%'},
    ['mpaca\'s boots'] = {max = 30, text = 'Attack+30 "Magic Atk. Bonus"+45 Accuracy+15 Mag. Acc.+15 AGI+5'},
    ['mpaca\'s cap'] = {max = 30, text = 'Attack+30 Skillchain Bonus +15% Accuracy+15 Mag. Acc.+15 "Double Attack"+5%'},
    ['mpaca\'s doublet'] = {max = 30, text = 'Attack+30 "Store TP"+8 Accuracy+15 Mag. Acc.+15 "Regen"+3'},
    ['mpaca\'s gloves'] = {max = 30, text = 'Attack+30 "Triple Attack" damage +10% Accuracy+15 Mag. Acc.+15 DEX+5'},
    ['mpaca\'s hose'] = {max = 30, text = 'Attack+30 Physical damage limit +8% Accuracy+15 Mag. Acc.+15 Mag. Evasion+10'},
    ['ninja nodowa'] = {max = 15, text = 'DEX+10 AGI+10 Daken +15 Physical Damage Limit +6%'},
    ['ninja nodowa +1'] = {max = 20, text = 'DEX+12 AGI+12 Daken +20 Physical Damage Limit +8%'},
    ['ninja nodowa +2'] = {max = 25, text = 'DEX+15 AGI+15 Daken +25 Physical Damage Limit +10%'},
    ['pup. collar'] = {max = 15, text = 'DEX+10 AGI+10 Physical Damage Limit +6% Automaton: "Magic Atk. Bonus" +15'},
    ['pup. collar +1'] = {max = 20, text = 'DEX+12 AGI+12 Physical Damage Limit +8% Automaton: "Magic Atk. Bonus" +20'},
    ['pup. collar +2'] = {max = 25, text = 'DEX+15 AGI+15 Physical Damage Limit +10% Automaton: "Magic Atk. Bonus" +25'},
    ['sam. nodowa +1'] = {max = 20, text = 'STR +20 "Store TP" +6 Physical damage limit +8%'},
    ['sam. nodowa +2'] = {max = 25, text = 'STR +25 "Store TP" +7 Physical damage limit +10%'},
    ['samurai\'s nodowa'] = {max = 15, text = 'STR +15 "Store TP" +5 Physical damage limit +6%'},
    ['schere earring'] = {max = 30, text = 'Accuracy+15 Attack+15 "Store TP"+5'},
    ['scout\'s gorget'] = {max = 15, text = 'AGI +15 "Store TP" +5 Physical Damage Limit +6%'},
    ['scout\'s gorget +1'] = {max = 20, text = 'AGI +20 "Store TP" +6 Physical Damage Limit +8%'},
    ['scout\'s gorget +2'] = {max = 25, text = 'AGI +25 "Store TP" +7 Physical Damage Limit +10%'},
    ['shinjutsu-no-obi +1'] = {max = 15, text = '"Conserve MP" +15 "Fast Cast" +5%'},
    ['smn. collar +1'] = {max = 20, text = 'MP +40 Avatar: All Base Stats +20 Blood Pact Damage +8%'},
    ['smn. collar +2'] = {max = 25, text = 'MP +50 Avatar: All Base Stats +25 Blood Pact Damage +10%'},
    ['sorcerer\'s stole'] = {max = 15, text = 'INT+10 MND+10 Magic burst damage +6% Magic Burst ACC +15'},
    ['src. stole +1'] = {max = 20, text = 'INT+12 MND+12 Magic burst damage +8% Magic Burst ACC +20'},
    ['src. stole +2'] = {max = 25, text = 'INT+15 MND+15 Magic burst damage +10% Magic Burst ACC +25'},
    ['summoner\'s collar'] = {max = 15, text = 'MP +30 Avatar: All Base Stats +15 Blood Pact Damage +6%'},
    ['unmoving collar +1'] = {max = 15, text = 'DEF +30 HP +200'},
    ['war. beads +1'] = {max = 20, text = 'HP +75 STR+12 DEX+12 "Double Attack" +6%'},
    ['war. beads +2'] = {max = 25, text = 'HP +100 STR+15 DEX+15 "Double Attack" +7%'},
    ['warrior\'s beads'] = {max = 15, text = 'HP +50 STR+10 DEX+10 "Double Attack" +5%'},
    ['zwazo earring +1'] = {max = 15, text = 'HP +45 Shield Block Rate +3'},
},
-- pieces with a choice of augments
augments = {
    ['adhe. gamashes +1'] = {'AGI+12 DEX+12 Accuracy+20', 'STR+12 DEX+12 Attack+20', 'AGI+12 Ranged Accuracy+20 Ranged Attack+20', 'HP+65 "Store TP"+7 Snapshot+10'},
    ['adhemar bonnet'] = {'AGI+10 DEX+10 Accuracy+15', 'STR+10 DEX+10 Attack+15', 'AGI+10 Ranged Accuracy+15 Ranged Attack+15', 'HP+80 Attack+10 Physical Damage Taken-3%'},
    ['adhemar bonnet +1'] = {'AGI+12 DEX+12 Accuracy+20', 'STR+12 DEX+12 Attack+20', 'AGI+12 Ranged Accuracy+20 Ranged Attack+20', 'HP+105 Attack+13 Physical damage taken-4%'},
    ['adhemar gamashes'] = {'AGI+10 DEX+10 Accuracy+15', 'STR+10 DEX+10 Attack+15', 'AGI+10 Ranged Accuracy+15 Ranged Attack+15', 'HP+50 "Store TP"+6 Snapshot+8'},
    ['adhemar jacket'] = {'AGI+10 DEX+10 Accuracy+15', 'STR+10 DEX+10 Attack+15', 'AGI+10 Ranged Accuracy+15 Ranged Attack+15', 'HP+80 "Fast Cast"+7% Magic Damage Taken-3%'},
    ['adhemar jacket +1'] = {'AGI+12 DEX+12 Accuracy+20', 'STR+12 DEX+12 Attack+20', 'AGI+12 Ranged Accuracy+20 Ranged Attack+20', 'HP+105 Fast Cast+10 Magic damage taken-4%'},
    ['adhemar kecks'] = {'AGI+10 DEX+10 Accuracy+15', 'STR+10 DEX+10 Attack+15', 'AGI+10 Ranged Accuracy+15 Ranged Attack+15', 'AGI+10 "Rapid Shot"+10 Enmity-5'},
    ['adhemar kecks +1'] = {'AGI+12 DEX+12 Accuracy+20', 'STR+12 DEX+12 Attack+20', 'AGI+12 Ranged Accuracy+20 Ranged Attack+20', 'AGI+12 Rapid Shot+13 Enmity-6'},
    ['adhemar wrist. +1'] = {'AGI+12 DEX+12 Accuracy+20', 'STR+12 DEX+12 Attack+20', 'AGI+12 Ranged Accuracy+20 Ranged Attack+20', 'Accuracy+20 Attack+20 Subtle Blow+8'},
    ['adhemar wristbands'] = {'AGI+10 DEX+10 Accuracy+15', 'STR+10 DEX+10 Attack+15', 'AGI+10 Ranged Accuracy+15 Ranged Attack+15', 'Accuracy+15 Attack+15 Subtle Blow+7'},
    ['amalric coif'] = {'MP+60 Magic Accuracy+15 "Magic Atk. Bonus"+15', 'MP+60 INT+10 Enmity-5', 'INT+10 "Elemental Magic Skill"+15 "Dark Magic Skill"+15', 'INT+10 Magic Accuracy+20 Enmity-5'},
    ['amalric coif +1'] = {'MP+80 Magic Accuracy+20 "Magic Atk. Bonus"+20', 'MP+80 INT+12 Enmity-6', 'INT+12 "Elemental Magic Skill"+20 "Dark Magic Skill"+20', 'INT+12 Magic Accuracy+25 Enmity-6'},
    ['amalric doublet'] = {'MP+60 Magic Accuracy+15 "Magic Atk. Bonus"+15', 'MP+60 INT+10 Enmity-5', 'INT+10 "Elemental Magic Skill"+15 "Dark Magic Skill"+15', 'MP+60 "Magic Atk. Bonus"+20 "Fast Cast"+3'},
    ['amalric doublet +1'] = {'MP+80 Magic Accuracy+20 "Magic Atk. Bonus"+20', 'MP+80 INT+12 Enmity-6', 'INT+12 "Elemental Magic Skill"+20 "Dark Magic Skill"+20', 'MP+80 "Magic Atk. Bonus"+25 "Fast Cast"+4'},
    ['amalric gages'] = {'MP+60 Magic Accuracy+15 "Magic Atk. Bonus"+15', 'MP+60 INT+10 Enmity-5', 'INT+10 "Elemental Magic Skill"+15 "Dark Magic Skill"+15', 'INT+10 Magic Accuracy+15 "Magic Atk. Bonus"+15'},
    ['amalric gages +1'] = {'MP+80 Magic Accuracy+20 "Magic Atk. Bonus"+20', 'MP+80 INT+12 Enmity-6', 'INT+12 "Elemental Magic Skill"+20 "Dark Magic Skill"+20', 'INT+12 Magic Accuracy+20 "Magic Atk. Bonus"+20'},
    ['amalric nails'] = {'MP+60 Magic Accuracy+15 "Magic Atk. Bonus"+15', 'MP+60 INT+10 Enmity-5', 'INT+10 "Elemental Magic Skill"+15 "Dark Magic Skill"+15', 'Magic Accuracy+15 "Magic Atk. Bonus"+15 Conserve MP+6'},
    ['amalric nails +1'] = {'MP+80 Magic Accuracy+20 "Magic Atk. Bonus"+20', 'MP+80 INT+12 Enmity-6', 'INT+12 "Elemental Magic Skill"+20 "Dark Magic Skill"+20', 'Magic Accuracy+20 "Magic Atk. Bonus"+20 Conserve MP+7'},
    ['amalric slops'] = {'MP+60 Magic Accuracy+15 "Magic Atk. Bonus"+15', 'MP+60 INT+10 Enmity-5', 'INT+10 "Elemental Magic Skill"+15 "Dark Magic Skill"+15', 'MP+60 "Magic Atk. Bonus"+20 Enmity-5'},
    ['amalric slops +1'] = {'MP+80 Magic Accuracy+20 "Magic Atk. Bonus"+20', 'MP+80 INT+12 Enmity-6', 'INT+12 "Elemental Magic Skill"+20 "Dark Magic Skill"+20', 'MP+80 "Magic Atk. Bonus"+25 Enmity-6'},
    ['apo. dalmatica +1'] = {'MP+80 Pet: "Magic Atk. Bonus"+35 "Blood Pact" damage +8', 'MP+80 Pet: Attack+35 "Blood Pact" damage +8', 'Pet: Attack+25 Pet: "Magic Atk. Bonus"+25 "Blood Pact" damage +8', 'Summoning Magic Skill+20 Enmity-6 Pet: Damage Taken-4%'},
    ['apogee crown'] = {'MP+60 Pet: "Magic Atk. Bonus"+30 "Blood Pact" damage +7', 'MP+60 Pet: Attack+30 "Blood Pact" damage +7', 'Pet: Attack+20 Pet: "Magic Atk. Bonus"+20 "Blood Pact" damage +7', 'Avatar Perpetuation Cost-5 Pet: Accuracy+20 Pet: Damage Taken-3%'},
    ['apogee crown +1'] = {'MP+80 Pet: "Magic Atk. Bonus"+35 "Blood Pact" damage +8', 'MP+80 Pet: Attack+35 "Blood Pact" damage +8', 'Pet: Attack+25 Pet: "Magic Atk. Bonus"+25 "Blood Pact" damage +8', 'Avatar Perpetuation Cost-7 Pet: Accuracy+25 Pet: Damage Taken-4%'},
    ['apogee dalmatica'] = {'MP+60 Pet: "Magic Atk. Bonus"+30 "Blood Pact" damage +7', 'MP+60 Pet: Attack+30 "Blood Pact" damage +7', 'Pet: Attack+20 Pet: "Magic Atk. Bonus"+20 "Blood Pact" damage +7', 'Summoning Magic Skill+15 Enmity-5 Pet: Damage Taken-3%'},
    ['apogee mitts'] = {'MP+60 Pet: "Magic Atk. Bonus"+30 "Blood Pact" damage +7', 'MP+60 Pet: Attack+30 "Blood Pact" damage +7', 'Pet: Attack+20 Pet: "Magic Atk. Bonus"+20 "Blood Pact" damage +7', 'Pet: Magic Accuracy+20 "Blood Pact" ability delay-5 "Blood Pact" damage +7'},
    ['apogee mitts +1'] = {'MP+80 Pet: "Magic Atk. Bonus"+35 "Blood Pact" damage +8', 'MP+80 Pet: Attack+35 "Blood Pact" damage +8', 'Pet: Attack+25 Pet: "Magic Atk. Bonus"+25 "Blood Pact" damage +8', 'Pet: Magic Accuracy+25 "Blood Pact" ability delay-7 "Blood Pact" damage +8'},
    ['apogee pumps'] = {'MP+60 Pet: "Magic Atk. Bonus"+30 "Blood Pact" damage +7', 'MP+60 Pet: Attack+30 "Blood Pact" damage +7', 'Pet: Attack+20 Pet: "Magic Atk. Bonus"+20 "Blood Pact" damage +7', 'MP+70 Summoning Magic Skill+15 "Blood Pact" damage +7'},
    ['apogee pumps +1'] = {'MP+80 Pet: "Magic Atk. Bonus"+35 "Blood Pact" damage +8', 'MP+80 Pet: Attack+35 "Blood Pact" damage +8', 'Pet: Attack+25 Pet: "Magic Atk. Bonus"+25 "Blood Pact" damage +8', 'MP+80 Summoning Magic Skill+20 "Blood Pact" damage +8'},
    ['apogee slacks'] = {'MP+60 Pet: "Magic Atk. Bonus"+30 "Blood Pact" damage +7', 'MP+60 Pet: Attack+30 "Blood Pact" damage +7', 'Pet: Attack+20 Pet: "Magic Atk. Bonus"+20 "Blood Pact" damage +7', 'Pet: STR+15 Pet: "Double Attack"+3% "Blood Pact" damage +13'},
    ['apogee slacks +1'] = {'MP+80 Pet: "Magic Atk. Bonus"+35 "Blood Pact" damage +8', 'MP+80 Pet: Attack+35 "Blood Pact" damage +8', 'Pet: Attack+25 Pet: "Magic Atk. Bonus"+25 "Blood Pact" damage +8', 'Pet: STR+20 Pet: "Double Attack"+4% "Blood Pact" damage +14'},
    ['argosy breeches'] = {'STR+10 DEX+10 Attack+15', 'HP+50 Accuracy+10 Attack+15', 'HP+50 STR+12 Physical Damage Taken-3%', 'STR+10 Attack+20 "Store TP"+5'},
    ['argosy breeches +1'] = {'STR+12 DEX+12 Attack+20', 'HP+65 Accuracy+13 Attack+20', 'HP+65 STR+15 Physical Damage Taken-4%', 'STR+12 Attack+25 "Store TP"+6'},
    ['argosy celata'] = {'STR+10 DEX+10 Attack+15', 'HP+50 Accuracy+10 Attack+15', 'HP+50 STR+12 Physical Damage Taken-3%', 'DEX+10 Accuracy+15 Double Attack+2%'},
    ['argosy celata +1'] = {'STR+12 DEX+12 Attack+20', 'HP+65 Accuracy+13 Attack+20', 'HP+65 STR+15 Physical Damage Taken-4%', 'DEX+12 Accuracy+20 Double Attack+3%'},
    ['argosy hauberk'] = {'STR+10 DEX+10 Attack+15', 'HP+50 Accuracy+10 Attack+15', 'HP+50 STR+12 Physical Damage Taken-3%', 'STR+10 Attack+15 "Store TP"+5'},
    ['argosy hauberk +1'] = {'STR+12 DEX+12 Attack+20', 'HP+65 Accuracy+13 Attack+20', 'HP+65 STR+15 Physical Damage Taken-4%', 'STR+12 Attack+20 "Store TP"+6'},
    ['argosy mufflers'] = {'STR+10 DEX+10 Attack+15', 'HP+50 Accuracy+10 Attack+15', 'HP+50 STR+12 Physical Damage Taken-3%', 'STR+15 Double Attack+2 Haste+2%'},
    ['argosy mufflers +1'] = {'STR+12 DEX+12 Attack+20', 'HP+65 Accuracy+13 Attack+20', 'HP+65 STR+15 Physical Damage Taken-4%', 'STR+20 Double Attack+3% Haste+3%'},
    ['argosy sollerets'] = {'STR+10 DEX+10 Attack+15', 'HP+50 Accuracy+10 Attack+15', 'HP+50 STR+12 Physical Damage Taken-3%', 'HP+60 Double Attack+2% "Store TP"+3'},
    ['argosy sollerets +1'] = {'STR+12 DEX+12 Attack+20', 'HP+65 Accuracy+13 Attack+20', 'HP+65 STR+15 Physical Damage Taken-4%', 'HP+65 Double Attack+3% "Store TP"+5'},
    ['carm. sc. mail +1'] = {'HP+80 STR+12 INT+12', 'Accuracy+12 DEX+12 MND+20', 'MP+80 INT+12 MND+12', 'Attack+20 Magic Atk. Bonus+12 Double Attack+4'},
    ['carm. scale mail'] = {'HP+60 STR+10 INT+10', 'Accuracy+10 DEX+10 MND+15', 'MP+60 INT+10 MND+10', 'Attack+15 Magic Atk. Bonus+10 Double Attack+2%'},
    ['carmine cuisses'] = {'HP+60 STR+10 INT+10', 'Accuracy+10 DEX+10 MND+15', 'MP+60 INT+10 MND+10', 'Accuracy+15 Attack+10 "Dual Wield"+5'},
    ['carmine cuisses +1'] = {'HP+80 STR+12 INT+12', 'Accuracy+12 DEX+12 MND+20', 'MP+80 INT+12 MND+12', 'Accuracy+20 Attack+12 "Dual Wield"+6'},
    ['carmine fin. ga.'] = {'HP+60 STR+10 INT+10', 'Accuracy+10 DEX+10 MND+15', 'MP+60 INT+10 MND+10', 'Ranged Attack+15 "Magic Atk. Bonus"+10 "Store TP"+5'},
    ['carmine fin. ga. +1'] = {'HP+80 STR+12 INT+12', 'Accuracy+12 DEX+12 MND+20', 'MP+80 INT+12 MND+12', 'Ranged Attack+20 Magic Atk. Bonus+12 "Store TP"+6'},
    ['carmine greaves'] = {'HP+60 STR+10 INT+10', 'Accuracy+10 DEX+10 MND+15', 'MP+60 INT+10 MND+10', 'HP+60 MP+60 Physical Damage Taken -3%'},
    ['carmine greaves +1'] = {'HP+80 STR+12 INT+12', 'Accuracy+12 DEX+12 MND+20', 'MP+80 INT+12 MND+12', 'HP+80 MP+80 Physical Damage Taken-4%'},
    ['carmine mask'] = {'HP+60 STR+10 INT+10', 'Accuracy+10 DEX+10 MND+15', 'MP+60 INT+10 MND+10', 'Accuracy+15 Magic Accuracy+10 Fast Cast +3'},
    ['carmine mask +1'] = {'HP+80 STR+12 INT+12', 'Accuracy+12 DEX+12 MND+20', 'MP+80 INT+12 MND+12', 'Accuracy+20 Magic Accuracy+12 Fast Cast+4%'},
    ['emi. gambieras +1'] = {'HP+65 STR+12 Attack+20', 'HP+65 DEX+12 Accuracy+20', 'Pet: Accuracy+20 Pet: Attack+20 Pet: "Double Attack"+4', 'Attack+25 "Subtle Blow"+5 Pet: Attack+30'},
    ['emi. gauntlets +1'] = {'HP+65 STR+12 Attack+20', 'HP+65 DEX+12 Accuracy+20', 'Pet: Accuracy+20 Pet: Attack+20 Pet: "Double Attack"+4', 'Accuracy+25 "Dual Wield"+6 Pet: Accuracy+25'},
    ['emicho coronet'] = {'HP+50 STR+10 Attack+15', 'HP+50 DEX+10 Accuracy+15', 'Pet: Accuracy+15 Pet: Attack+15 Pet: "Double Attack"+3', 'Attack+20 "Store TP"+6 Pet: STR+15'},
    ['emicho coronet +1'] = {'HP+65 STR+12 Attack+20', 'HP+65 DEX+12 Accuracy+20', 'Pet: Accuracy+20 Pet: Attack+20 Pet: "Double Attack"+4', 'Attack+25 "Store TP"+7 Pet: STR+20'},
    ['emicho gambieras'] = {'HP+50 STR+10 Attack+15', 'HP+50 DEX+10 Accuracy+15', 'Pet: Accuracy+15 Pet: Attack+15 Pet: "Double Attack"+3', 'Attack+20 "Subtle Blow"+4 Pet: Attack+25'},
    ['emicho gauntlets'] = {'HP+50 STR+10 Attack+15', 'HP+50 DEX+10 Accuracy+15', 'Pet: Accuracy+15 Pet: Attack+15 Pet: "Double Attack"+3', 'Accuracy+20 "Dual Wield"+5 Pet: Accuracy+20'},
    ['emicho haubert'] = {'HP+50 STR+10 Attack+15', 'HP+50 DEX+10 Accuracy+15', 'Pet: Accuracy+15 Pet: Attack+15 Pet: "Double Attack"+3', 'Pet: HP+100 Pet: INT+15 Pet: "Regen"+2'},
    ['emicho haubert +1'] = {'HP+65 STR+12 Attack+20', 'HP+65 DEX+12 Accuracy+20', 'Pet: Accuracy+20 Pet: Attack+20 Pet: "Double Attack"+4', 'Pet: HP+125 Pet: INT+20 Pet: "Regen"+3'},
    ['emicho hose'] = {'HP+50 STR+10 Attack+15', 'HP+50 DEX+10 Accuracy+15', 'Pet: Accuracy+15 Pet: Attack+15 Pet: "Double Attack"+3', 'STR+10 Accuracy+20 Attack+20'},
    ['emicho hose +1'] = {'HP+65 STR+12 Attack+20', 'HP+65 DEX+12 Accuracy+20', 'Pet: Accuracy+20 Pet: Attack+20 Pet: "Double Attack"+4', 'STR+12 Accuracy+25 Attack+25'},
    ['kaykaus bliaut'] = {'MP+60 MND+10 Magic Accuracy+15', 'MP+60 "Cure" Spellcasting Time-5% Enmity-5', 'MP+60 Spell Interruption Rate-10% "Cure" Spellcasting Time-5%', 'MP+60 "Cure Potency"+5% "Conserve MP"+6'},
    ['kaykaus bliaut +1'] = {'MP+80 MND+12 Magic Accuracy+20', 'MP+80 "Cure" Spellcasting Time-7% Enmity-6', 'MP+80 Spell Interruption Rate-12% "Cure" Spellcasting Time-7%', 'MP+80 "Cure" potency+6% "Conserve MP"+7'},
    ['kaykaus boots'] = {'MP+60 MND+10 Magic Accuracy+15', 'MP+60 "Cure" Spellcasting Time-5% Enmity-5', 'MP+60 Spell Interruption Rate-10% "Cure" Spellcasting Time-5%', 'Magic Accuracy+15 "Cure Potency"+5% "Fast Cast"+3'},
    ['kaykaus boots +1'] = {'MP+80 MND+12 Magic Accuracy+20', 'MP+80 "Cure" Spellcasting Time-7% Enmity-6', 'MP+80 Spell Interruption Rate-12% "Cure" Spellcasting Time-7%', '"Magic Accuracy"+20 "Cure" Potency+6% "Fast Cast"+4%'},
    ['kaykaus cuffs'] = {'MP+60 MND+10 Magic Accuracy+15', 'MP+60 "Cure" Spellcasting Time-5% Enmity-5', 'MP+60 Spell Interruption Rate-10% "Cure" Spellcasting Time-5%', 'MP+60 "Conserve MP"+6 "Fast Cast"+3'},
    ['kaykaus cuffs +1'] = {'MP+80 MND+12 Magic Accuracy+20', 'MP+80 "Cure" Spellcasting Time-7% Enmity-6', 'MP+80 Spell Interruption Rate-12% "Cure" Spellcasting Time-7%', 'MP+80 "Conserve MP"+7 "Fast Cast"+4'},
    ['kaykaus mitra'] = {'MP+60 MND+10 Magic Accuracy+15', 'MP+60 "Cure" Spellcasting Time-5% Enmity-5', 'MP+60 Spell Interruption Rate-10% "Cure" Spellcasting Time-5%', 'MND+10 Magic Accuracy+15 "Magic Atk. Bonus"+15'},
    ['kaykaus mitra +1'] = {'MP+80 MND+12 Magic Accuracy+20', 'MP+80 "Cure" Spellcasting Time-7% Enmity-6', 'MP+80 Spell Interruption Rate-12% "Cure" Spellcasting Time-7%', 'MND+12 Magic Accuracy+20 "Magic Atk. Bonus"+20'},
    ['kaykaus tights'] = {'MP+60 MND+10 Magic Accuracy+15', 'MP+60 "Cure" Spellcasting Time-5% Enmity-5', 'MP+60 Spell Interruption Rate-10% "Cure" Spellcasting Time-5%', 'INT+10 "Magic Atk. Bonus"+15 Enmity-5'},
    ['kaykaus tights +1'] = {'MP+80 MND+12 Magic Accuracy+20', 'MP+80 "Cure" Spellcasting Time-7% Enmity-6', 'MP+80 Spell Interruption Rate-12% "Cure" Spellcasting Time-7%', 'INT+12 "Magic Atk. Bonus"+20 Enmity-6'},
    ['lustr. harness +1'] = {'Attack+20 STR+8 "Double Attack"+3', 'Accuracy+20 DEX+8 Critical Hit Rate+3%', 'Accuracy+10 "Store TP"+5 Attack+10', 'Accuracy+10 Attack+13"Double Attack"+4%'},
    ['lustr. mittens +1'] = {'Attack+20 STR+8 "Double Attack"+3', 'Accuracy+20 DEX+8 Critical Hit Rate+3%', 'Accuracy+10 "Store TP"+5 Attack+10', 'Accuracy+30 VIT+13 DEX+10'},
    ['lustr. subligar +1'] = {'Attack+20 STR+8 "Double Attack"+3', 'Accuracy+20 DEX+8 Critical Hit Rate+3%', 'Accuracy+10 "Store TP"+5 Attack+10', 'HP+65 Attack+30 Enmity-6'},
    ['lustra. leggings +1'] = {'Attack+20 STR+8 "Double Attack"+3', 'Accuracy+20 DEX+8 Critical Hit Rate+3%', 'Accuracy+10 "Store TP"+5 Attack+10', 'HP+65 STR+15 DEX+15'},
    ['lustratio cap'] = {'Attack+15 STR+5 "Double Attack"+2', 'Accuracy+15 DEX+5 "Critical Hit Rate"+2', 'Accuracy+8 "Store TP"+4 Attack+8', 'INT+30 STR+5 DEX+5'},
    ['lustratio cap +1'] = {'Attack+20 STR+8 "Double Attack"+3', 'Accuracy+20 DEX+8 Critical Hit Rate+3%', 'Accuracy+10 "Store TP"+5 Attack+10', 'STR+8 DEX+8 INT+35'},
    ['lustratio harness'] = {'Attack+15 STR+5 "Double Attack"+2', 'Accuracy+15 DEX+5 "Critical Hit Rate"+2', 'Accuracy+8 "Store TP"+4 Attack+8', 'Accuracy+8 Attack+10 "Double Attack"+2'},
    ['lustratio leggings'] = {'Attack+15 STR+5 "Double Attack"+2', 'Accuracy+15 DEX+5 "Critical Hit Rate"+2', 'Accuracy+8 "Store TP"+4 Attack+8', 'HP+50 STR+10 DEX+10'},
    ['lustratio mittens'] = {'Attack+15 STR+5 "Double Attack"+2', 'Accuracy+15 DEX+5 "Critical Hit Rate"+2', 'Accuracy+8 "Store TP"+4 Attack+8', 'Accuracy+25 VIT+10 DEX+7'},
    ['lustratio subligar'] = {'Attack+15 STR+5 "Double Attack"+2', 'Accuracy+15 DEX+5 "Critical Hit Rate"+2', 'Accuracy+8 "Store TP"+4 Attack+8', 'HP+50 Attack+25 Enmity-5'},
    ['souv. cuirass +1'] = {'Accuracy+13 Attack+12 Enmity+5', 'HP+65 STR+13 Accuracy+13', 'HP+105 Enmity+9 "Cure" effect received+15%', 'VIT+12 Attack+25 Refresh+3'},
    ['souv. diechlings +1'] = {'Accuracy+13 Attack+12 Enmity+5', 'HP+65 STR+13 Accuracy+13', 'HP+105 Enmity+9 "Cure" effect received+15%', 'STR+12 VIT+12 Accuracy+20'},
    ['souv. handsch. +1'] = {'Accuracy+13 Attack+12 Enmity+5', 'HP+65 STR+13 Accuracy+13', 'HP+105 Enmity+9 "Cure" effect received+15%', 'HP+65 Shield Skill+15 Physical Damage Taken-4%'},
    ['souv. handschuhs'] = {'Accuracy+10 Attack+10 Enmity+4', 'HP+50 STR+10 Accuracy+10', 'HP+80 Enmity+7 "Cure" effect received+10%', 'HP+50 Shield Skill+10 Physical damage taken-3%'},
    ['souv. schaller +1'] = {'Accuracy+13 Attack+12 Enmity+5', 'HP+65 STR+13 Accuracy+13', 'HP+105 Enmity+9 "Cure" effect received+15%', 'HP+105 VIT+12 Physical Damage Taken-4%'},
    ['souveran cuirass'] = {'Accuracy+10 Attack+10 Enmity+4', 'HP+50 STR+10 Accuracy+10', 'HP+80 Enmity+7 "Cure" effect received+10%', 'VIT+10 Attack+20 Refresh+2'},
    ['souveran diechlings'] = {'Accuracy+10 Attack+10 Enmity+4', 'HP+50 STR+10 Accuracy+10', 'HP+80 Enmity+7 "Cure" effect received+10%', 'STR+10 VIT+10 Accuracy+15'},
    ['souveran schaller'] = {'Accuracy+10 Attack+10 Enmity+4', 'HP+50 STR+10 Accuracy+10', 'HP+80 Enmity+7 "Cure" effect received+10%', 'HP+80 VIT+10 Physical Damage Taken -3%'},
    ['souveran schuhs'] = {'Accuracy+10 Attack+10 Enmity+4', 'HP+50 STR+10 Accuracy+10', 'HP+80 Enmity+7 "Cure" effect received+10%', 'HP+50 Attack+20 Magic Damage Taken-3%'},
    ['souveran schuhs +1'] = {'Accuracy+13 Attack+12 Enmity+5', 'HP+65 STR+13 Accuracy+13', 'HP+105 Enmity+9 "Cure" effect received+15%', 'HP+65 Attack+25 Magic Damage Taken-4%'},
    ['taeon boots'] = {'"Fast Cast"+5 "Phalanx" +3', '"Snapshot"+5 "Phalanx" +3'},
    ['taeon chapeau'] = {'"Fast Cast"+5 "Phalanx" +3', '"Snapshot"+5 "Phalanx" +3'},
    ['taeon gloves'] = {'"Fast Cast"+5 "Phalanx" +3', '"Snapshot"+5 "Phalanx" +3'},
    ['taeon tabard'] = {'"Fast Cast"+5 "Phalanx" +3', '"Snapshot"+5 "Phalanx" +3'},
    ['taeon tights'] = {'"Fast Cast"+5 "Phalanx" +3', '"Snapshot"+5 "Phalanx" +3'},
    ['telchine braconi'] = {'Enh. Mag. eff. dur. +10 "Fast Cast"+5'},
    ['telchine cap'] = {'Enh. Mag. eff. dur. +10 "Fast Cast"+5'},
    ['telchine chas.'] = {'Enh. Mag. eff. dur. +10 "Fast Cast"+5'},
    ['telchine gloves'] = {'Enh. Mag. eff. dur. +10 "Fast Cast"+5'},
    ['telchine pigaches'] = {'Enh. Mag. eff. dur. +10 "Fast Cast"+5'},
},
-- where a piece comes from
from = {
    [10769] = 'Unity Wanted', -- Gelatinous Ring +1
    [10771] = 'Unity Wanted', -- Cacoethic Ring +1
    [22252] = 'Geas Fete', -- Sapience Orb
    [22280] = 'Omen', -- Yamarang
    [23040] = 'Reforged armor', -- Pummeler's Mask +2
    [23041] = 'Reforged armor', -- Anch. Crown +2
    [23042] = 'Reforged armor', -- Theophany Cap +2
    [23043] = 'Reforged armor', -- Spae. Petasos +2
    [23044] = 'Reforged armor', -- Atro. Chapeau +2
    [23045] = 'Reforged armor', -- Pill. Bonnet +2
    [23046] = 'Reforged armor', -- Rev. Coronet +2
    [23047] = 'Reforged armor', -- Ig. Burgeonet +2
    [23048] = 'Reforged armor', -- Totemic Helm +2
    [23049] = 'Reforged armor', -- Brioso Roundlet +2
    [23050] = 'Reforged armor', -- Orion Beret +2
    [23051] = 'Reforged armor', -- Wakido Kabuto +2
    [23052] = 'Reforged armor', -- Hachiya Hatsu. +2
    [23053] = 'Reforged armor', -- Vishap Armet +2
    [23055] = 'Reforged armor', -- Assim. Keffiyeh +2
    [23056] = 'Reforged armor', -- Laksa. Tricorne +2
    [23057] = 'Reforged armor', -- Foire Taj +2
    [23058] = 'Reforged armor', -- Maxixi Tiara +2
    [23060] = 'Reforged armor', -- Acad. Mortar. +2
    [23061] = 'Reforged armor', -- Geo. Galero +2
    [23062] = 'Reforged armor', -- Rune. Bandeau +2
    [23085] = 'Reforged armor', -- Boii Mask +2
    [23087] = 'Reforged armor', -- Ebers Cap +2
    [23089] = 'Reforged armor', -- Leth. Chappel +2
    [23107] = 'Reforged armor', -- Pumm. Lorica +2
    [23108] = 'Reforged armor', -- Anch. Cyclas +2
    [23109] = 'Reforged armor', -- Theo. Bliaut +2
    [23110] = 'Reforged armor', -- Spaekona's Coat +2
    [23111] = 'Reforged armor', -- Atrophy Tabard +2
    [23112] = 'Reforged armor', -- Pillager's Vest +2
    [23113] = 'Reforged armor', -- Rev. Surcoat +2
    [23114] = 'Reforged armor', -- Ignominy Cuirass +2
    [23115] = 'Reforged armor', -- Tot. Jackcoat +2
    [23116] = 'Reforged armor', -- Brioso Justau. +2
    [23117] = 'Reforged armor', -- Orion Jerkin +2
    [23118] = 'Reforged armor', -- Wakido Domaru +2
    [23119] = 'Reforged armor', -- Hachiya Chain. +2
    [23120] = 'Reforged armor', -- Vishap Mail +2
    [23121] = 'Reforged armor', -- Con. Doublet +2
    [23122] = 'Reforged armor', -- Assim. Jubbah +2
    [23123] = 'Reforged armor', -- Laksa. Frac +2
    [23124] = 'Reforged armor', -- Foire Tobe +2
    [23125] = 'Reforged armor', -- Maxixi Casaque +2
    [23127] = 'Reforged armor', -- Acad. Gown +2
    [23128] = 'Reforged armor', -- Geomancy Tunic +2
    [23129] = 'Reforged armor', -- Runeist Coat +2
    [23152] = 'Reforged armor', -- Boii Lorica +2
    [23154] = 'Reforged armor', -- Ebers Bliaut +2
    [23156] = 'Reforged armor', -- Lethargy Sayon +2
    [23174] = 'Reforged armor', -- Pumm. Mufflers +2
    [23175] = 'Reforged armor', -- Anchor. Gloves +2
    [23176] = 'Reforged armor', -- Theophany Mitts +2
    [23177] = 'Reforged armor', -- Spae. Gloves +2
    [23178] = 'Reforged armor', -- Atrophy Gloves +2
    [23179] = 'Reforged armor', -- Pill. Armlets +2
    [23180] = 'Reforged armor', -- Rev. Gauntlets +2
    [23181] = 'Reforged armor', -- Ig. Gauntlets +2
    [23182] = 'Reforged armor', -- Totemic Gloves +2
    [23183] = 'Reforged armor', -- Brioso Cuffs +2
    [23184] = 'Reforged armor', -- Orion Bracers +2
    [23185] = 'Reforged armor', -- Wakido Kote +2
    [23186] = 'Reforged armor', -- Hachiya Tekko +2
    [23187] = 'Reforged armor', -- Vis. Fng. Gaunt. +2
    [23189] = 'Reforged armor', -- Assim. Bazu. +2
    [23190] = 'Reforged armor', -- Laksa. Gants +2
    [23191] = 'Reforged armor', -- Foire Dastanas +2
    [23192] = 'Reforged armor', -- Maxixi Bangles +2
    [23194] = 'Reforged armor', -- Acad. Bracers +2
    [23195] = 'Reforged armor', -- Geo. Mitaines +2
    [23196] = 'Reforged armor', -- Runeist Mitons +2
    [23219] = 'Reforged armor', -- Boii Mufflers +2
    [23221] = 'Reforged armor', -- Ebers Mitts +2
    [23223] = 'Reforged armor', -- Leth. Ganth. +2
    [23241] = 'Reforged armor', -- Pumm. Cuisses +2
    [23242] = 'Reforged armor', -- Anch. Hose +2
    [23243] = 'Reforged armor', -- Th. Pantaloons +2
    [23244] = 'Reforged armor', -- Spae. Tonban +2
    [23245] = 'Reforged armor', -- Atrophy Tights +2
    [23246] = 'Reforged armor', -- Pill. Culottes +2
    [23247] = 'Reforged armor', -- Rev. Breeches +2
    [23248] = 'Reforged armor', -- Ig. Flanchard +2
    [23249] = 'Reforged armor', -- Tot. Trousers +2
    [23250] = 'Reforged armor', -- Brioso Cannions +2
    [23251] = 'Reforged armor', -- Orion Braccae +2
    [23252] = 'Reforged armor', -- Wakido Haidate +2
    [23253] = 'Reforged armor', -- Hachiya Hakama +2
    [23254] = 'Reforged armor', -- Vishap Brais +2
    [23256] = 'Reforged armor', -- Assim. Shalwar +2
    [23257] = 'Reforged armor', -- Laksa. Trews +2
    [23258] = 'Reforged armor', -- Foire Churidars +2
    [23259] = 'Reforged armor', -- Maxixi Tights +2
    [23261] = 'Reforged armor', -- Acad. Pants +2
    [23262] = 'Reforged armor', -- Geomancy Pants +2
    [23263] = 'Reforged armor', -- Rune. Trousers +2
    [23286] = 'Reforged armor', -- Boii Cuisses +2
    [23290] = 'Reforged armor', -- Leth. Fuseau +2
    [23308] = 'Reforged armor', -- Pumm. Calligae +2
    [23309] = 'Reforged armor', -- Anch. Gaiters +2
    [23310] = 'Reforged armor', -- Theo. Duckbills +2
    [23311] = 'Reforged armor', -- Spae. Sabots +2
    [23312] = 'Reforged armor', -- Atro. Boots +2
    [23313] = 'Reforged armor', -- Pill. Poulaines +2
    [23314] = 'Reforged armor', -- Rev. Leggings +2
    [23315] = 'Reforged armor', -- Ig. Sollerets +2
    [23316] = 'Reforged armor', -- Tot. Gaiters +2
    [23317] = 'Reforged armor', -- Brioso Slippers +2
    [23318] = 'Reforged armor', -- Orion Socks +2
    [23319] = 'Reforged armor', -- Wakido Sune. +2
    [23320] = 'Reforged armor', -- Hachiya Kyahan +2
    [23321] = 'Reforged armor', -- Vishap Greaves +2
    [23323] = 'Reforged armor', -- Assim. Charuqs +2
    [23324] = 'Reforged armor', -- Laksa. Bottes +2
    [23325] = 'Reforged armor', -- Foire Babouches +2
    [23326] = 'Reforged armor', -- Maxixi Toe Shoes +2
    [23328] = 'Reforged armor', -- Acad. Loafers +2
    [23329] = 'Reforged armor', -- Geo. Sandals +2
    [23330] = 'Reforged armor', -- Runeist Bottes +2
    [23353] = 'Reforged armor', -- Boii Calligae +2
    [23355] = 'Reforged armor', -- Ebers Duckbills +2
    [23357] = 'Reforged armor', -- Leth. Houseaux +2
    [23362] = 'Reforged armor', -- Fili Cothurnes +2
    [23366] = 'Reforged armor', -- Pelt. Schyn. +2
    [23377] = 'Reforged armor', -- Theophany Cap +3
    [23379] = 'Reforged armor', -- Atrophy Chapeau +3
    [23382] = 'Reforged armor', -- Ig. Burgeonet +3
    [23385] = 'Reforged armor', -- Orion Beret +3
    [23397] = 'Reforged armor', -- Rune. Bandeau +3
    [23400] = 'Reforged armor', -- Piety Cap +3
    [23409] = 'Reforged armor', -- Sakonji Kabuto +3
    [23419] = 'Reforged armor', -- Fu. Bandeau +3
    [23420] = 'Reforged armor', -- Boii Mask +3
    [23421] = 'Reforged armor', -- Bhikku Crown +3
    [23422] = 'Reforged armor', -- Ebers Cap +3
    [23423] = 'Reforged armor', -- Wicce Petasos +3
    [23424] = 'Reforged armor', -- Leth. Chappel +3
    [23425] = 'Reforged armor', -- Skulker's Bonnet +3
    [23426] = 'Reforged armor', -- Chev. Armet +3
    [23427] = 'Reforged armor', -- Heath. Bur. +3
    [23428] = 'Reforged armor', -- Nuk. Cabasset +3
    [23429] = 'Reforged armor', -- Fili Calot +3
    [23430] = 'Reforged armor', -- Amini Gapette +3
    [23431] = 'Reforged armor', -- Kasuga Kabuto +3
    [23432] = 'Reforged armor', -- Hattori Zukin +3
    [23433] = 'Reforged armor', -- Peltast's Mezail +3
    [23434] = 'Reforged armor', -- Beckoner's Horn +3
    [23435] = 'Reforged armor', -- Hashishin Kavuk +3
    [23436] = 'Reforged armor', -- Chass. Tricorne +3
    [23437] = 'Reforged armor', -- Kara. Cappello +3
    [23438] = 'Reforged armor', -- Maculele Tiara +3
    [23439] = 'Reforged armor', -- Arbatel Bonnet +3
    [23440] = 'Reforged armor', -- Azimuth Hood +3
    [23441] = 'Reforged armor', -- Erilaz Galea +3
    [23446] = 'Reforged armor', -- Atrophy Tabard +3
    [23448] = 'Reforged armor', -- Rev. Surcoat +3
    [23453] = 'Reforged armor', -- Wakido Domaru +3
    [23458] = 'Reforged armor', -- Laksa. Frac +3
    [23467] = 'Reforged armor', -- Piety Bliaut +3
    [23475] = 'Reforged armor', -- Arc. Jerkin +3
    [23486] = 'Reforged armor', -- Futhark Coat +3
    [23487] = 'Reforged armor', -- Boii Lorica +3
    [23488] = 'Reforged armor', -- Bhikku Cyclas +3
    [23489] = 'Reforged armor', -- Ebers Bliaut +3
    [23490] = 'Reforged armor', -- Wicce Coat +3
    [23491] = 'Reforged armor', -- Lethargy Sayon +3
    [23492] = 'Reforged armor', -- Skulker's Vest +3
    [23493] = 'Reforged armor', -- Chev. Cuirass +3
    [23494] = 'Reforged armor', -- Heath. Cuirass +3
    [23495] = 'Reforged armor', -- Nukumi Gausape +3
    [23496] = 'Reforged armor', -- Fili Hongreline +3
    [23497] = 'Reforged armor', -- Amini Caban +3
    [23498] = 'Reforged armor', -- Kasuga Domaru +3
    [23499] = 'Reforged armor', -- Hattori Ningi +3
    [23500] = 'Reforged armor', -- Pelt. Plackart +3
    [23501] = 'Reforged armor', -- Beck. Doublet +3
    [23502] = 'Reforged armor', -- Hashishin Mintan +3
    [23503] = 'Reforged armor', -- Chasseur's Frac +3
    [23504] = 'Reforged armor', -- Kara. Farsetto +3
    [23505] = 'Reforged armor', -- Macu. Casaque +3
    [23506] = 'Reforged armor', -- Arbatel Gown +3
    [23507] = 'Reforged armor', -- Azimuth Coat +3
    [23508] = 'Reforged armor', -- Erilaz Surcoat +3
    [23513] = 'Reforged armor', -- Atrophy Gloves +3
    [23524] = 'Reforged armor', -- Assim. Bazu. +3
    [23529] = 'Reforged armor', -- Acad. Bracers +3
    [23537] = 'Reforged armor', -- Plun. Armlets +3
    [23548] = 'Reforged armor', -- Lanun Gants +3
    [23554] = 'Reforged armor', -- Boii Mufflers +3
    [23555] = 'Reforged armor', -- Bhikku Gloves +3
    [23556] = 'Reforged armor', -- Ebers Mitts +3
    [23557] = 'Reforged armor', -- Wicce Gloves +3
    [23558] = 'Reforged armor', -- Leth. Ganth. +3
    [23559] = 'Reforged armor', -- Skulk. Armlets +3
    [23560] = 'Reforged armor', -- Chev. Gauntlets +3
    [23561] = 'Reforged armor', -- Heath. Gauntlets +3
    [23562] = 'Reforged armor', -- Nukumi Manoplas +3
    [23563] = 'Reforged armor', -- Fili Manchettes +3
    [23564] = 'Reforged armor', -- Amini Glove. +3
    [23565] = 'Reforged armor', -- Kasuga Kote +3
    [23566] = 'Reforged armor', -- Hattori Tekko +3
    [23567] = 'Reforged armor', -- Pel. Vambraces +3
    [23568] = 'Reforged armor', -- Beck. Bracers +3
    [23569] = 'Reforged armor', -- Hashi. Bazu. +3
    [23570] = 'Reforged armor', -- Chasseur's Gants +3
    [23571] = 'Reforged armor', -- Karagoz Guanti +3
    [23572] = 'Reforged armor', -- Macu. Bangles +3
    [23573] = 'Reforged armor', -- Arbatel Bracers +3
    [23574] = 'Reforged armor', -- Azimuth Gloves +3
    [23575] = 'Reforged armor', -- Erilaz Gauntlets +3
    [23578] = 'Reforged armor', -- Th. Pant. +3
    [23586] = 'Reforged armor', -- Orion Braccae +3
    [23592] = 'Reforged armor', -- Laksa. Trews +3
    [23620] = 'Reforged armor', -- Futhark Trousers +3
    [23621] = 'Reforged armor', -- Boii Cuisses +3
    [23622] = 'Reforged armor', -- Bhikku Hose +3
    [23623] = 'Reforged armor', -- Ebers Pant. +3
    [23624] = 'Reforged armor', -- Wicce Chausses +3
    [23625] = 'Reforged armor', -- Leth. Fuseau +3
    [23626] = 'Reforged armor', -- Skulk. Culottes +3
    [23627] = 'Reforged armor', -- Chev. Cuisses +3
    [23628] = 'Reforged armor', -- Heath. Flanchard +3
    [23629] = 'Reforged armor', -- Nukumi Quijotes +3
    [23630] = 'Reforged armor', -- Fili Rhingrave +3
    [23631] = 'Reforged armor', -- Amini Bragues +3
    [23632] = 'Reforged armor', -- Kasuga Haidate +3
    [23633] = 'Reforged armor', -- Hattori Hakama +3
    [23634] = 'Reforged armor', -- Pelt. Cuissots +3
    [23635] = 'Reforged armor', -- Beck. Spats +3
    [23636] = 'Reforged armor', -- Hashishin Tayt +3
    [23637] = 'Reforged armor', -- Chas. Culottes +3
    [23638] = 'Reforged armor', -- Kara. Pantaloni +3
    [23639] = 'Reforged armor', -- Maculele Tights +3
    [23640] = 'Reforged armor', -- Arbatel Pants +3
    [23641] = 'Reforged armor', -- Azimuth Tights +3
    [23642] = 'Reforged armor', -- Eri. Leg Guards +3
    [23645] = 'Reforged armor', -- Theo. Duckbills +3
    [23648] = 'Reforged armor', -- Pill. Poulaines +3
    [23652] = 'Reforged armor', -- Brioso Slippers +3
    [23653] = 'Reforged armor', -- Orion Socks +3
    [23664] = 'Reforged armor', -- Geo. Sandals +3
    [23676] = 'Reforged armor', -- Arcadian Socks +3
    [23688] = 'Reforged armor', -- Boii Calligae +3
    [23689] = 'Reforged armor', -- Bhikku Gaiters +3
    [23690] = 'Reforged armor', -- Ebers Duckbills +3
    [23691] = 'Reforged armor', -- Wicce Sabots +3
    [23692] = 'Reforged armor', -- Leth. Houseaux +3
    [23693] = 'Reforged armor', -- Skulk. Poulaines +3
    [23694] = 'Reforged armor', -- Chev. Sabatons +3
    [23695] = 'Reforged armor', -- Heath. Sollerets +3
    [23696] = 'Reforged armor', -- Nukumi Ocreae +3
    [23697] = 'Reforged armor', -- Fili Cothurnes +3
    [23698] = 'Reforged armor', -- Amini Bottillons +3
    [23699] = 'Reforged armor', -- Kas. Sune-Ate +3
    [23700] = 'Reforged armor', -- Hattori Kyahan +3
    [23701] = 'Reforged armor', -- Pelt. Schyn. +3
    [23702] = 'Reforged armor', -- Beck. Pigaches +3
    [23703] = 'Reforged armor', -- Hashi. Basmak +3
    [23704] = 'Reforged armor', -- Chass. Bottes +3
    [23705] = 'Reforged armor', -- Karagoz Scarpe +3
    [23706] = 'Reforged armor', -- Macu. Toe Sh. +3
    [23707] = 'Reforged armor', -- Arbatel Loafers +3
    [23708] = 'Reforged armor', -- Azimuth Gaiters +3
    [23709] = 'Reforged armor', -- Erilaz Greaves +3
    [23715] = 'Dynamis Divergence', -- Volte Harness
    [23719] = 'Dynamis Divergence', -- Volte Mittens
    [23723] = 'Dynamis Divergence', -- Volte Tights
    [23726] = 'Dynamis Divergence', -- Volte Gaiters
    [23727] = 'Dynamis Divergence', -- Volte Spats
    [23755] = 'Odyssey', -- Ikenga's Hat
    [23756] = 'Odyssey', -- Gleti's Mask
    [23757] = 'Odyssey', -- Sakpata's Helm
    [23758] = 'Odyssey', -- Mpaca's Cap
    [23759] = 'Odyssey', -- Agwu's Cap
    [23760] = 'Odyssey', -- Bunzi's Hat
    [23761] = 'Odyssey', -- Nyame Helm
    [23762] = 'Odyssey', -- Ikenga's Vest
    [23763] = 'Odyssey', -- Gleti's Cuirass
    [23764] = 'Odyssey', -- Sakpata's Plate
    [23765] = 'Odyssey', -- Mpaca's Doublet
    [23766] = 'Odyssey', -- Agwu's Robe
    [23767] = 'Odyssey', -- Bunzi's Robe
    [23768] = 'Odyssey', -- Nyame Mail
    [23769] = 'Odyssey', -- Ikenga's Gloves
    [23770] = 'Odyssey', -- Gleti's Gauntlets
    [23771] = 'Odyssey', -- Sakpata's Gauntlets
    [23772] = 'Odyssey', -- Mpaca's Gloves
    [23773] = 'Odyssey', -- Agwu's Gages
    [23774] = 'Odyssey', -- Bunzi's Gloves
    [23775] = 'Odyssey', -- Nyame Gauntlets
    [23776] = 'Odyssey', -- Ikenga's Trousers
    [23777] = 'Odyssey', -- Gleti's Breeches
    [23778] = 'Odyssey', -- Sakpata's Cuisses
    [23779] = 'Odyssey', -- Mpaca's Hose
    [23780] = 'Odyssey', -- Agwu's Slops
    [23781] = 'Odyssey', -- Bunzi's Pants
    [23782] = 'Odyssey', -- Nyame Flanchard
    [23783] = 'Odyssey', -- Ikenga's Clogs
    [23784] = 'Odyssey', -- Gleti's Boots
    [23785] = 'Odyssey', -- Sakpata's Leggings
    [23786] = 'Odyssey', -- Mpaca's Boots
    [23787] = 'Odyssey', -- Agwu's Pigaches
    [23788] = 'Odyssey', -- Bunzi's Sabots
    [23789] = 'Odyssey', -- Nyame Sollerets
    [23895] = 'Reforged armor', -- Pumm. Mask +4
    [23896] = 'Reforged armor', -- Anchor. Crown +4
    [23897] = 'Reforged armor', -- Theo. Cap +4
    [23898] = 'Reforged armor', -- Spae. Petasos +4
    [23899] = 'Reforged armor', -- Atro. Chapeau +4
    [23900] = 'Reforged armor', -- Pill. Bonnet +4
    [23901] = 'Reforged armor', -- Rev. Coronet +4
    [23902] = 'Reforged armor', -- Ig. Burgeonet +4
    [23903] = 'Reforged armor', -- Totemic Helm +4
    [23904] = 'Reforged armor', -- Brioso Roundlet +4
    [23905] = 'Reforged armor', -- Orion Beret +4
    [23906] = 'Reforged armor', -- Wakido Kabuto +4
    [23907] = 'Reforged armor', -- Hachi. Hatsu. +4
    [23908] = 'Reforged armor', -- Vishap Armet +4
    [23910] = 'Reforged armor', -- Assim. Keffiyeh +4
    [23911] = 'Reforged armor', -- Laksa. Tricorne +4
    [23912] = 'Reforged armor', -- Foire Taj +4
    [23913] = 'Reforged armor', -- Maxixi Tiara +4
    [23915] = 'Reforged armor', -- Acad. Mortar. +4
    [23916] = 'Reforged armor', -- Geo. Galero +4
    [23917] = 'Reforged armor', -- Runeist Bandeau +4
    [23918] = 'Reforged armor', -- Agoge Mask +4
    [23919] = 'Reforged armor', -- Hes. Crown +4
    [23920] = 'Reforged armor', -- Piety Cap +4
    [23921] = 'Reforged armor', -- Arch. Petasos +4
    [23922] = 'Reforged armor', -- Viti. Chapeau +4
    [23923] = 'Reforged armor', -- Plun. Bonnet +4
    [23924] = 'Reforged armor', -- Cab. Coronet +4
    [23925] = 'Reforged armor', -- Fall. Burgeonet +4
    [23926] = 'Reforged armor', -- Ankusa Helm +4
    [23927] = 'Reforged armor', -- Bihu Roundlet +4
    [23929] = 'Reforged armor', -- Sakonji Kabuto +4
    [23930] = 'Reforged armor', -- Mochi. Hatsu. +4
    [23931] = 'Reforged armor', -- Ptero. Armet +4
    [23932] = 'Reforged armor', -- Glyphic Horn +4
    [23933] = 'Reforged armor', -- Luhlaza Keffiyeh +4
    [23934] = 'Reforged armor', -- Lanun Tricorne +4
    [23935] = 'Reforged armor', -- Pitre Taj +4
    [23936] = 'Reforged armor', -- Horos Tiara +4
    [23937] = 'Reforged armor', -- Peda. Mortar. +4
    [23938] = 'Reforged armor', -- Bagua Galero +4
    [23939] = 'Reforged armor', -- Fu. Bandeau +4
    [23940] = 'Reforged armor', -- Pumm. Lorica +4
    [23941] = 'Reforged armor', -- Anch. Cyclas +4
    [23942] = 'Reforged armor', -- Theo. Bliaut +4
    [23943] = 'Reforged armor', -- Spae. Coat +4
    [23944] = 'Reforged armor', -- Atrophy Tabard +4
    [23945] = 'Reforged armor', -- Pill. Vest +4
    [23946] = 'Reforged armor', -- Rev. Surcoat +4
    [23947] = 'Reforged armor', -- Ig. Cuirass +4
    [23948] = 'Reforged armor', -- Tot. Jackcoat +4
    [23949] = 'Reforged armor', -- Brioso Just. +4
    [23950] = 'Reforged armor', -- Orion Jerkin +4
    [23951] = 'Reforged armor', -- Wakido Domaru +4
    [23952] = 'Reforged armor', -- Hachi. Chain. +4
    [23953] = 'Reforged armor', -- Vishap Mail +4
    [23954] = 'Reforged armor', -- Con. Doublet +4
    [23955] = 'Reforged armor', -- Assim. Jubbah +4
    [23956] = 'Reforged armor', -- Laksa. Frac +4
    [23957] = 'Reforged armor', -- Foire Tobe +4
    [23958] = 'Reforged armor', -- Maxixi Casaque +4
    [23960] = 'Reforged armor', -- Acad. Gown +4
    [23961] = 'Reforged armor', -- Geo. Tunic +4
    [23962] = 'Reforged armor', -- Runeist Coat +4
    [23964] = 'Reforged armor', -- Hesy. Cyclas +4
    [23965] = 'Reforged armor', -- Piety Bliaut +4
    [23966] = 'Reforged armor', -- Arch. Coat +4
    [23967] = 'Reforged armor', -- Viti. Tabard +4
    [23968] = 'Reforged armor', -- Plunderer's Vest +4
    [23969] = 'Reforged armor', -- Cab. Surcoat +4
    [23970] = 'Reforged armor', -- Fall. Cuirass +4
    [23972] = 'Reforged armor', -- Bihu Just. +4
    [23974] = 'Reforged armor', -- Sakonji Do. +4
    [23975] = 'Reforged armor', -- Mochi. Chainmail +4
    [23976] = 'Reforged armor', -- Ptero. Mail +4
    [23977] = 'Reforged armor', -- Glyphic Doublet +4
    [23978] = 'Reforged armor', -- Luhlaza Jubbah +4
    [23979] = 'Reforged armor', -- Lanun Frac +4
    [23980] = 'Reforged armor', -- Pitre Tobe +4
    [23981] = 'Reforged armor', -- Horos Casaque +4
    [23982] = 'Reforged armor', -- Peda. Gown +4
    [23983] = 'Reforged armor', -- Bagua Tunic +4
    [23984] = 'Reforged armor', -- Futhark Coat +4
    [23985] = 'Reforged armor', -- Pumm. Mufflers +4
    [23986] = 'Reforged armor', -- Anch. Gloves +4
    [23987] = 'Reforged armor', -- Theo. Mitts +4
    [23988] = 'Reforged armor', -- Spae. Gloves +4
    [23989] = 'Reforged armor', -- Atro. Gloves +4
    [23990] = 'Reforged armor', -- Pill. Armlets +4
    [23991] = 'Reforged armor', -- Rev. Gauntlets +4
    [23992] = 'Reforged armor', -- Ig. Fin. Gaunt. +4
    [23993] = 'Reforged armor', -- Tot. Gloves +4
    [23994] = 'Reforged armor', -- Brioso Cuffs +4
    [23995] = 'Reforged armor', -- Orion Bracers +4
    [23997] = 'Reforged armor', -- Hachiya Tekko +4
    [23998] = 'Reforged armor', -- Vish. Fin. +4
    [23999] = 'Reforged armor', -- Con. Bracers +4
    [24000] = 'Reforged armor', -- Assim. Bazu. +4
    [24001] = 'Reforged armor', -- Lak. Gants +4
    [24002] = 'Reforged armor', -- Foire Dastanas +4
    [24003] = 'Reforged armor', -- Maxixi Bangles +4
    [24005] = 'Reforged armor', -- Acad. Bracers +4
    [24006] = 'Reforged armor', -- Geo. Mitaines +4
    [24007] = 'Reforged armor', -- Rune. Mitons +4
    [24008] = 'Reforged armor', -- Agoge Mufflers +4
    [24009] = 'Reforged armor', -- Hesy. Gloves +4
    [24010] = 'Reforged armor', -- Piety Mitts +4
    [24011] = 'Reforged armor', -- Arch. Gloves +4
    [24012] = 'Reforged armor', -- Viti. Gloves +4
    [24014] = 'Reforged armor', -- Cab. Gauntlets +4
    [24015] = 'Reforged armor', -- Fall. Fin. Gaunt. +4
    [24017] = 'Reforged armor', -- Bihu Cuffs +4
    [24019] = 'Reforged armor', -- Sakonji Kote +4
    [24020] = 'Reforged armor', -- Mochi. Tekko +4
    [24021] = 'Reforged armor', -- Ptero. Fin. G. +4
    [24022] = 'Reforged armor', -- Glyph. Bracers +4
    [24023] = 'Reforged armor', -- Luh. Bazu. +4
    [24024] = 'Reforged armor', -- Lanun Gants +4
    [24025] = 'Reforged armor', -- Pitre Dastanas +4
    [24026] = 'Reforged armor', -- Horos Bangles +4
    [24027] = 'Reforged armor', -- Peda. Bracers +4
    [24028] = 'Reforged armor', -- Bagua Mitaines +4
    [24029] = 'Reforged armor', -- Futhark Mitons +4
    [24030] = 'Reforged armor', -- Pumm. Cuisses +4
    [24031] = 'Reforged armor', -- Anch. Hose +4
    [24032] = 'Reforged armor', -- Theo. Pant. +4
    [24033] = 'Reforged armor', -- Spae. Tonban +4
    [24034] = 'Reforged armor', -- Atro. Tights +4
    [24035] = 'Reforged armor', -- Pill. Culottes +4
    [24036] = 'Reforged armor', -- Rev. Breeches +4
    [24037] = 'Reforged armor', -- Ig. Flanchard +4
    [24038] = 'Reforged armor', -- Tot. Trousers +4
    [24039] = 'Reforged armor', -- Brios. Cann. +4
    [24041] = 'Reforged armor', -- Wakido Haidate +4
    [24042] = 'Reforged armor', -- Hachiya Hakama +4
    [24043] = 'Reforged armor', -- Vishap Brais +4
    [24044] = 'Reforged armor', -- Con. Spats +4
    [24045] = 'Reforged armor', -- Assim. Shalwar +4
    [24046] = 'Reforged armor', -- Laksa. Trews +4
    [24047] = 'Reforged armor', -- Foire Churidars +4
    [24048] = 'Reforged armor', -- Maxixi Tights +4
    [24050] = 'Reforged armor', -- Acad. Pants +4
    [24051] = 'Reforged armor', -- Geo. Pants +4
    [24052] = 'Reforged armor', -- Rune. Trousers +4
    [24054] = 'Reforged armor', -- Hesy. Hose +4
    [24055] = 'Reforged armor', -- Piety Panta. +4
    [24056] = 'Reforged armor', -- Arch. Tonban +4
    [24057] = 'Reforged armor', -- Viti. Tights +4
    [24058] = 'Reforged armor', -- Plun. Culottes +4
    [24059] = 'Reforged armor', -- Cab. Breeches +4
    [24060] = 'Reforged armor', -- Fall. Flanchard +4
    [24061] = 'Reforged armor', -- An. Trousers +4
    [24062] = 'Reforged armor', -- Bihu Cann. +4
    [24063] = 'Reforged armor', -- Arc. Braccae +4
    [24065] = 'Reforged armor', -- Mochi. Hakama +4
    [24066] = 'Reforged armor', -- Ptero. Brais +4
    [24067] = 'Reforged armor', -- Glyph. Spats +4
    [24068] = 'Reforged armor', -- Luh. Shalwar +4
    [24069] = 'Reforged armor', -- Lanun Trews +4
    [24071] = 'Reforged armor', -- Horos Tights +4
    [24072] = 'Reforged armor', -- Peda. Pants +4
    [24073] = 'Reforged armor', -- Bagua Pants +4
    [24074] = 'Reforged armor', -- Futh. Trousers +4
    [24075] = 'Reforged armor', -- Pumm. Calligae +4
    [24076] = 'Reforged armor', -- Anch. Gaiters +4
    [24077] = 'Reforged armor', -- Theo. Duckbills +4
    [24078] = 'Reforged armor', -- Spae. Sabots +4
    [24079] = 'Reforged armor', -- Atro. Boots +4
    [24080] = 'Reforged armor', -- Pill. Poulaines +4
    [24081] = 'Reforged armor', -- Rev. Leggings +4
    [24082] = 'Reforged armor', -- Ig. Sollerets +4
    [24083] = 'Reforged armor', -- Tot. Gaiters +4
    [24084] = 'Reforged armor', -- Brioso Slippers +4
    [24085] = 'Reforged armor', -- Orion Socks +4
    [24086] = 'Reforged armor', -- Wakido Sune. +4
    [24087] = 'Reforged armor', -- Hachiya Kyahan +4
    [24088] = 'Reforged armor', -- Vishap Greaves +4
    [24089] = 'Reforged armor', -- Con. Pigaches +4
    [24090] = 'Reforged armor', -- Assim. Charuqs +4
    [24091] = 'Reforged armor', -- Laksa. Bottes +4
    [24092] = 'Reforged armor', -- Foire Babouches +4
    [24093] = 'Reforged armor', -- Maxixi Toe Sh. +4
    [24095] = 'Reforged armor', -- Acad. Loafers +4
    [24096] = 'Reforged armor', -- Geo. Sandals +4
    [24097] = 'Reforged armor', -- Runeist Boots +4
    [24099] = 'Reforged armor', -- Hesy. Gaiters +4
    [24100] = 'Reforged armor', -- Piety Duckbills +4
    [24101] = 'Reforged armor', -- Arch. Sabots +4
    [24102] = 'Reforged armor', -- Viti. Boots +4
    [24103] = 'Reforged armor', -- Plun. Poulaines +4
    [24104] = 'Reforged armor', -- Cab. Leggings +4
    [24105] = 'Reforged armor', -- Fallen's So. +4
    [24106] = 'Reforged armor', -- Ankusa Gaiters +4
    [24107] = 'Reforged armor', -- Bihu Slippers +4
    [24108] = 'Reforged armor', -- Arc. Socks +4
    [24109] = 'Reforged armor', -- Sakonji Sune. +4
    [24110] = 'Reforged armor', -- Mochi. Kyahan +4
    [24111] = 'Reforged armor', -- Ptero. Greaves +4
    [24112] = 'Reforged armor', -- Glyph. Pigaches +4
    [24113] = 'Reforged armor', -- Luhlaza Ch. +4
    [24114] = 'Reforged armor', -- Lanun Bottes +4
    [24115] = 'Reforged armor', -- Pitre Babouches +4
    [24117] = 'Reforged armor', -- Peda. Loafers +4
    [24119] = 'Reforged armor', -- Futh. Boots +4
    [24122] = 'Limbus', -- Revelation Masque
    [24140] = 'Limbus', -- Sworn Platemail
    [24143] = 'Limbus', -- Sworn Gauntlets
    [24146] = 'Limbus', -- Sworn Brais
    [24149] = 'Limbus', -- Sworn Sabatons
    [24161] = 'Limbus', -- Indom. Tonban
    [24182] = 'Limbus', -- Clemen. Somen
    [24185] = 'Limbus', -- Clemen. Hara.
    [24188] = 'Limbus', -- Clemency Kote
    [24191] = 'Limbus', -- Clem. Haidate
    [24324] = 'Adoulin monsters with a chest', -- Caligo Harness
    [24326] = 'Adoulin monsters with a chest', -- Caligo Brais
    [24345] = 'Adoulin monsters with a chest', -- Slate Mitts
    [24347] = 'Adoulin monsters with a chest', -- Slate Clogs
    [25419] = 'Dynamis Divergence', -- War. Beads +2
    [25425] = 'Dynamis Divergence', -- Mnk. Nodowa +2
    [25431] = 'Dynamis Divergence', -- Clr. Torque +2
    [25437] = 'Dynamis Divergence', -- Src. Stole +2
    [25443] = 'Dynamis Divergence', -- Dls. Torque +2
    [25449] = 'Dynamis Divergence', -- Asn. Gorget +2
    [25453] = 'Dynamis Divergence', -- Knight's Beads
    [25454] = 'Dynamis Divergence', -- Kgt. Beads +1
    [25455] = 'Dynamis Divergence', -- Kgt. Beads +2
    [25461] = 'Dynamis Divergence', -- Abyssal Beads +2
    [25467] = 'Dynamis Divergence', -- Bst. Collar +2
    [25473] = 'Dynamis Divergence', -- Bard's Charm +2
    [25479] = 'Dynamis Divergence', -- Scout's Gorget +2
    [25485] = 'Dynamis Divergence', -- Sam. Nodowa +2
    [25491] = 'Dynamis Divergence', -- Ninja Nodowa +2
    [25497] = 'Dynamis Divergence', -- Dgn. Collar +2
    [25503] = 'Dynamis Divergence', -- Smn. Collar +2
    [25509] = 'Dynamis Divergence', -- Mirage Stole +2
    [25515] = 'Dynamis Divergence', -- Comm. Charm +2
    [25521] = 'Dynamis Divergence', -- Pup. Collar +2
    [25527] = 'Dynamis Divergence', -- Etoile Gorget +2
    [25533] = 'Dynamis Divergence', -- Argute Stole +2
    [25539] = 'Dynamis Divergence', -- Bagua Charm +2
    [25543] = 'Dynamis Divergence', -- Futhark Torque
    [25544] = 'Dynamis Divergence', -- Futhark Torque +1
    [25545] = 'Dynamis Divergence', -- Futhark Torque +2
    [25556] = 'Reforged armor', -- Ratri Sallet +1
    [25562] = 'Reforged armor', -- Mousai Turban +1
    [25566] = 'Reforged armor', -- Baayami Hat +1
    [25569] = 'Ambuscade', -- Flam. Zucchetto +2
    [25570] = 'Ambuscade', -- Mummu Bonnet +2
    [25571] = 'Ambuscade', -- Mall. Chapeau +2
    [25572] = 'Ambuscade', -- Aya. Zucchetto +2
    [25573] = 'Ambuscade', -- Tali'ah Turban +2
    [25575] = 'Ambuscade', -- Meghanada Visor +2
    [25577] = 'Ambuscade', -- Inyanga Tiara +2
    [25578] = 'Ambuscade', -- Jhakri Coronal +2
    [25593] = 'Walk of Echoes', -- C. Palug Crown
    [25610] = 'Abjuration, crafted', -- Emicho Coronet +1
    [25614] = 'Abjuration, crafted', -- Adhemar Bonnet +1
    [25616] = 'Abjuration, crafted', -- Amalric Coif +1
    [25618] = 'Abjuration, crafted', -- Kaykaus Mitra +1
    [25636] = 'Unity Wanted', -- Loess Barbuta +1
    [25642] = 'Domain Invasion', -- Herculean Helm
    [25687] = 'Abjuration, crafted', -- Adhemar Jacket +1
    [25689] = 'Abjuration, crafted', -- Amalric Doublet +1
    [25691] = 'Abjuration, crafted', -- Kaykaus Bliaut +1
    [25728] = 'Geas Fete', -- Zendik Robe
    [25767] = 'Walk of Echoes', -- Sacro Breastplate
    [25790] = 'Ambuscade', -- Sulevia's Plate. +2
    [25791] = 'Ambuscade', -- Meg. Cuirie +2
    [25792] = 'Ambuscade', -- Hiza. Haramaki +2
    [25793] = 'Ambuscade', -- Inyanga Jubbah +2
    [25794] = 'Ambuscade', -- Jhakri Robe +2
    [25795] = 'Ambuscade', -- Ayanmo Corazza +2
    [25796] = 'Ambuscade', -- Tali'ah Manteel +2
    [25798] = 'Ambuscade', -- Mummu Jacket +2
    [25799] = 'Ambuscade', -- Mallquis Saio +2
    [25824] = 'Omen', -- Regal Gauntlets
    [25827] = 'Omen', -- Regal Cuffs
    [25828] = 'Ambuscade', -- Sulev. Gauntlets +2
    [25829] = 'Ambuscade', -- Meg. Gloves +2
    [25830] = 'Ambuscade', -- Hizamaru Kote +2
    [25831] = 'Ambuscade', -- Inyan. Dastanas +2
    [25832] = 'Ambuscade', -- Jhakri Cuffs +2
    [25833] = 'Ambuscade', -- Aya. Manopolas +2
    [25834] = 'Ambuscade', -- Tali'ah Gages +2
    [25835] = 'Ambuscade', -- Flam. Manopolas +2
    [25836] = 'Ambuscade', -- Mummu Wrists +2
    [25853] = 'Geas Fete', -- Querkening Brais
    [25854] = 'Geas Fete', -- Arjuna Breeches
    [25879] = 'Ambuscade', -- Sulev. Cuisses +2
    [25880] = 'Ambuscade', -- Meg. Chausses +2
    [25881] = 'Ambuscade', -- Hiza. Hizayoroi +2
    [25882] = 'Ambuscade', -- Inyanga Shalwar +2
    [25883] = 'Ambuscade', -- Jhakri Slops +2
    [25884] = 'Ambuscade', -- Aya. Cosciales +2
    [25885] = 'Ambuscade', -- Tali'ah Sera. +2
    [25886] = 'Ambuscade', -- Flamma Dirs +2
    [25887] = 'Ambuscade', -- Mummu Kecks +2
    [25900] = 'Crafted', -- Pinga Pants +1
    [25902] = 'Reforged armor', -- Mou. Seraweels +1
    [25906] = 'Reforged armor', -- Baayami Slops +1
    [25946] = 'Ambuscade', -- Sulev. Leggings +2
    [25947] = 'Ambuscade', -- Meg. Jam. +2
    [25948] = 'Ambuscade', -- Hiza. Sune-Ate +2
    [25949] = 'Ambuscade', -- Inyan. Crackows +2
    [25950] = 'Ambuscade', -- Jhakri Pigaches +2
    [25951] = 'Ambuscade', -- Aya. Gambieras +2
    [25952] = 'Ambuscade', -- Tali'ah Crackows +2
    [25953] = 'Ambuscade', -- Flam. Gambieras +2
    [25954] = 'Ambuscade', -- Mummu Gamash. +2
    [25955] = 'Ambuscade', -- Mallquis Clogs +2
    [25962] = 'Crafted', -- Ratri Sollerets
    [25963] = 'Reforged armor', -- Rat. Sollerets +1
    [25969] = 'Reforged armor', -- Mou. Crackows +1
    [25973] = 'Reforged armor', -- Baaya. Sabots +1
    [25983] = 'Reforged armor', -- Rat. Gadlings +1
    [25987] = 'Crafted', -- Pinga Mittens +1
    [25993] = 'Reforged armor', -- Baayami Cuffs +1
    [26003] = 'Geas Fete', -- Baetyl Pendant
    [26013] = 'Crafted', -- Henic Torque
    [26033] = 'Crafted', -- Mnbw. Whistle +1
    [26039] = 'Walk of Echoes', -- Sacro Gorget
    [26094] = 'Domain Invasion', -- Mani Earring
    [26095] = 'Domain Invasion', -- Mimir Earring
    [26098] = 'Domain Invasion', -- Meili Earring
    [26099] = 'Domain Invasion', -- Lodurr Earring
    [26108] = 'Domain Invasion', -- Odr Earring
    [26109] = 'Domain Invasion', -- Snotra Earring
    [26110] = 'Domain Invasion', -- Sjofn Earring
    [26116] = 'Odyssey', -- Schere Earring
    [26187] = 'Omen', -- Dingir Ring
    [26191] = 'Omen', -- Regal Ring
    [26198] = 'Seekers of Adoulin', -- Haverton Ring +1
    [26201] = 'Seekers of Adoulin', -- Thur. Ring +1
    [26204] = 'Ambuscade', -- Sulevia's Ring
    [26205] = 'Ambuscade', -- Meghanada Ring
    [26206] = 'Ambuscade', -- Hizamaru Ring
    [26207] = 'Ambuscade', -- Inyanga Ring
    [26208] = 'Ambuscade', -- Jhakri Ring
    [26209] = 'Ambuscade', -- Ayanmo Ring
    [26210] = 'Ambuscade', -- Tali'ah Ring
    [26211] = 'Ambuscade', -- Flamma Ring
    [26213] = 'Ambuscade', -- Mallquis Ring
    [26214] = 'A.M.A.N. Trove', -- Epaminondas's Ring
    [26215] = 'A.M.A.N. Trove', -- Menelaus's Ring
    [26221] = 'A.M.A.N. Trove', -- Sroda Ring
    [26225] = 'The Voracious Resurgence', -- Medada's Ring
    [26226] = 'The Voracious Resurgence', -- Gurebu's Ring
    [26227] = 'The Voracious Resurgence', -- Cornelia's Ring
    [26229] = 'The Voracious Resurgence', -- Lehko's Ring
    [26231] = 'The Voracious Resurgence', -- Ephramad's Ring
    [26241] = 'Geas Fete', -- Scintillating Cape
    [26246] = 'Ambuscade', -- Cichol's Mantle
    [26247] = 'Ambuscade', -- Segomo's Mantle
    [26248] = 'Ambuscade', -- Alaunus's Cape
    [26249] = 'Ambuscade', -- Taranus's Cape
    [26250] = 'Ambuscade', -- Sucellos's Cape
    [26251] = 'Ambuscade', -- Toutatis's Cape
    [26252] = 'Ambuscade', -- Rudianos's Mantle
    [26253] = 'Ambuscade', -- Ankou's Mantle
    [26254] = 'Ambuscade', -- Artio's Mantle
    [26255] = 'Ambuscade', -- Intarabus's Cape
    [26256] = 'Ambuscade', -- Belenus's Cape
    [26257] = 'Ambuscade', -- Smertrios's Mantle
    [26258] = 'Ambuscade', -- Andartia's Mantle
    [26259] = 'Ambuscade', -- Brigantia's Mantle
    [26260] = 'Ambuscade', -- Campestres's Cape
    [26261] = 'Ambuscade', -- Rosmerta's Cape
    [26262] = 'Ambuscade', -- Camulus's Mantle
    [26263] = 'Ambuscade', -- Visucius's Mantle
    [26264] = 'Ambuscade', -- Senuna's Mantle
    [26265] = 'Ambuscade', -- Lugh's Cape
    [26266] = 'Ambuscade', -- Nantosuelta's Cape
    [26267] = 'Ambuscade', -- Ogma's Cape
    [26269] = 'Crafted', -- Moonlight Cape
    [26332] = 'Crafted', -- Tempus Fugit +1
    [26341] = 'Crafted', -- Moonbow Belt +1
    [26354] = 'Domain Invasion', -- Embla Sash
    [26364] = 'A.M.A.N. Trove', -- Sroda Belt
    [26526] = 'Crafted', -- Oshosi Vest +1
    [26536] = 'Crafted', -- Pinga Tunic +1
    [26538] = 'Reforged armor', -- Mou. Manteel +1
    [26542] = 'Reforged armor', -- Baayami Robe +1
    [26665] = 'Reforged armor', -- Bagua Galero +1
    [26669] = 'Abjuration, crafted', -- Lustratio Cap +1
    [26671] = 'Abjuration, crafted', -- Souv. Schaller +1
    [26673] = 'Abjuration, crafted', -- Argosy Celata +1
    [26679] = 'Abjuration, crafted', -- Carmine Mask +1
    [26769] = 'Reforged armor', -- Beckoner's Horn +1
    [26847] = 'Abjuration, crafted', -- Souv. Cuirass +1
    [26855] = 'Abjuration, crafted', -- Carm. Sc. Mail +1
    [26869] = 'Unity Wanted', -- Ros. Jaseran +1
    [26972] = 'Sinister Reign', -- Jumalik Mail
    [27021] = 'Abjuration, crafted', -- Lustr. Mittens +1
    [27023] = 'Abjuration, crafted', -- Souv. Handsch. +1
    [27025] = 'Abjuration, crafted', -- Argosy Mufflers +1
    [27031] = 'Abjuration, crafted', -- Carmine Fin. Ga. +1
    [27047] = 'Skirmish', -- Taeon Gloves
    [27100] = 'Geas Fete', -- Rawhide Gloves
    [27114] = 'Abjuration, crafted', -- Emi. Gauntlets +1
    [27118] = 'Abjuration, crafted', -- Adhemar Wrist. +1
    [27120] = 'Abjuration, crafted', -- Amalric Gages +1
    [27122] = 'Abjuration, crafted', -- Kaykaus Cuffs +1
    [27134] = 'Geas Fete', -- Kurys Gloves
    [27135] = 'Sinister Reign', -- Leyline Gloves
    [27136] = 'Sinister Reign', -- Fanatic Gloves
    [27142] = 'Domain Invasion', -- Chironic Gloves
    [27197] = 'Abjuration, crafted', -- Lustr. Subligar +1
    [27199] = 'Abjuration, crafted', -- Souv. Diechlings +1
    [27207] = 'Abjuration, crafted', -- Carmine Cuisses +1
    [27234] = 'Skirmish', -- Taeon Tights
    [27280] = 'Reforged armor', -- Eri. Leg Guards +1
    [27301] = 'Abjuration, crafted', -- Ryuo Hakama +1
    [27303] = 'Abjuration, crafted', -- Adhemar Kecks +1
    [27305] = 'Abjuration, crafted', -- Amalric Slops +1
    [27307] = 'Abjuration, crafted', -- Kaykaus Tights +1
    [27373] = 'Abjuration, crafted', -- Lustra. Leggings +1
    [27375] = 'Abjuration, crafted', -- Souveran Schuhs +1
    [27379] = 'Abjuration, crafted', -- Rao Sune-Ate +1
    [27383] = 'Abjuration, crafted', -- Carmine Greaves +1
    [27404] = 'Skirmish', -- Taeon Boots
    [27408] = 'Reforged armor', -- Hygieia Clogs +1
    [27436] = 'Reforged armor', -- Hattori Kyahan +1
    [27463] = 'Geas Fete', -- Vanya Clogs
    [27470] = 'Abjuration, crafted', -- Emi. Gambieras +1
    [27474] = 'Abjuration, crafted', -- Adhe. Gamashes +1
    [27476] = 'Abjuration, crafted', -- Amalric Nails +1
    [27478] = 'Abjuration, crafted', -- Kaykaus Boots +1
    [27494] = 'Domain Invasion', -- Odyssean Greaves
    [27509] = 'Unity Wanted', -- Unmoving Collar +1
    [27518] = 'Unity Wanted', -- Bathy Choker +1
    [27535] = 'Geas Fete', -- Halasz Earring
    [27559] = 'Unity Wanted', -- Mephitas's Ring +1
    [27561] = 'Unity Wanted', -- Apeile Ring +1
    [27563] = 'Unity Wanted', -- Metamor. Ring +1
    [27583] = 'Seekers of Adoulin', -- Janniston Ring
    [27589] = 'Seekers of Adoulin', -- Thurandaut Ring
    [27610] = 'Unity Wanted', -- Fi Follet Cape +1
    [27620] = 'Unity Wanted', -- Aurist's Cape +1
    [27751] = 'Crafted', -- Haruspex Hat +1
    [27992] = 'Crafted', -- Reveal. Mitts +1
    [28191] = 'Sinister Reign', -- Founder's Hose
    [28413] = 'Unity Wanted', -- Kentarch Belt +1
    [28424] = 'Unity Wanted', -- Shinjutsu-no-Obi +1
    [28430] = 'Unity Wanted', -- Acuity Belt +1
    [28435] = 'Walk of Echoes', -- Acerbic Sash +1
    [28472] = 'Walk of Echoes', -- Freke Ring
    [28473] = 'Walk of Echoes', -- C. Palug Ring
    [28474] = 'Geas Fete', -- Mendi. Earring
    [28482] = 'Unity Wanted', -- Lugra Earring +1
    [28491] = 'Unity Wanted', -- Handler's Earring +1
    [28494] = 'Walk of Echoes', -- Enchntr. Earring +1
    [28514] = 'Reives', -- Friomisi Earring
    [28605] = 'Delve', -- Samanisi Cape
},
-- what is in a best set of each job, or comes close (tools/bis.py)
jobs = {
    WAR = {10280, 10769, 10771, 10834, 10844, 10846, 18471, 21358, 21362, 21371, 21373, 21379, 21380, 21385, 21431, 22252, 22255, 22262, 22271, 22279, 22281, 22298, 22299, 22300, 22302, 22311, 23040, 23085, 23107, 23152, 23174, 23219, 23241, 23286, 23308, 23353, 23420, 23487, 23554, 23621, 23688, 23713, 23717, 23720, 23721, 23724, 23725, 23728, 23729, 23757, 23761, 23764, 23768, 23771, 23775, 23778, 23782, 23785, 23789, 23798, 23861, 23895, 23918, 23940, 23985, 24008, 24030, 24075, 24122, 24125, 24128, 24131, 24134, 24270, 24276, 24283, 24290, 24297, 24305, 24313, 24314, 24315, 24316, 24317, 25414, 25415, 25419, 25422, 25558, 25592, 25766, 25767, 25835, 25849, 25854, 25879, 25898, 25946, 25985, 26002, 26003, 26017, 26019, 26022, 26023, 26037, 26042, 26081, 26086, 26107, 26112, 26116, 26117, 26119, 26182, 26185, 26190, 26191, 26192, 26193, 26194, 26197, 26202, 26204, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26246, 26269, 26274, 26275, 26323, 26327, 26328, 26332, 26334, 26355, 26357, 26366, 26367, 26534, 26671, 26847, 26972, 27023, 27135, 27199, 27222, 27375, 27457, 27470, 27494, 27509, 27518, 27522, 27535, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27561, 27563, 27577, 27590, 27615, 27728, 28179, 28191, 28351, 28365, 28402, 28408, 28410, 28413, 28414, 28415, 28428, 28435, 28437, 28445, 28450, 28467, 28474, 28475, 28477, 28478, 28482, 28483, 28491, 28494, 28496, 28514, 28515, 28516, 28545, 28584, 28611, 28639},
    MNK = {10479, 10637, 10767, 10771, 10798, 18471, 18472, 19782, 21344, 21362, 21371, 21373, 21380, 21389, 21431, 22252, 22253, 22271, 22279, 22281, 22296, 22298, 22299, 22300, 22302, 22311, 23041, 23108, 23175, 23242, 23309, 23421, 23488, 23555, 23622, 23689, 23713, 23717, 23721, 23725, 23729, 23732, 23733, 23734, 23735, 23736, 23758, 23761, 23765, 23768, 23772, 23775, 23779, 23782, 23786, 23789, 23861, 23896, 23919, 23941, 23964, 23986, 24009, 24031, 24054, 24076, 24099, 24167, 24170, 24173, 24176, 24179, 24270, 24276, 24283, 24290, 24297, 24306, 24324, 24325, 24326, 24327, 25415, 25425, 25552, 25570, 25614, 25629, 25642, 25653, 25687, 25786, 25792, 25798, 25830, 25881, 25920, 25948, 25959, 26002, 26003, 26017, 26023, 26029, 26035, 26037, 26042, 26081, 26084, 26086, 26108, 26116, 26117, 26119, 26182, 26185, 26186, 26191, 26192, 26193, 26194, 26197, 26202, 26206, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26247, 26269, 26274, 26275, 26323, 26341, 26355, 26357, 26361, 26366, 26367, 26528, 26871, 27118, 27134, 27135, 27234, 27404, 27509, 27518, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27563, 27590, 27751, 27856, 28351, 28402, 28403, 28408, 28415, 28417, 28430, 28431, 28435, 28440, 28442, 28450, 28456, 28471, 28474, 28475, 28477, 28478, 28483, 28492, 28494, 28496, 28514, 28515, 28516, 28527, 28545, 28579, 28584, 28611, 28639},
    WHM = {10298, 10329, 10640, 10769, 10771, 10835, 10911, 18470, 18471, 18472, 21341, 21344, 21359, 21362, 21363, 21366, 21373, 21380, 22252, 22262, 22268, 22271, 22279, 22300, 22302, 22311, 23042, 23087, 23109, 23154, 23176, 23221, 23243, 23310, 23355, 23377, 23400, 23422, 23467, 23489, 23556, 23578, 23623, 23645, 23690, 23760, 23761, 23767, 23774, 23775, 23781, 23782, 23788, 23789, 23861, 23897, 23920, 23942, 23965, 23987, 24010, 24032, 24055, 24077, 24100, 24137, 24140, 24143, 24146, 24149, 24270, 24275, 24276, 24283, 24290, 24297, 24307, 24343, 24344, 24345, 24346, 24347, 25415, 25431, 25434, 25572, 25577, 25618, 25644, 25691, 25728, 25793, 25795, 25827, 25831, 25882, 25884, 25900, 25949, 25951, 25987, 25997, 26002, 26004, 26012, 26013, 26017, 26023, 26030, 26042, 26081, 26085, 26086, 26088, 26094, 26095, 26096, 26098, 26115, 26117, 26119, 26160, 26182, 26184, 26188, 26192, 26193, 26194, 26195, 26199, 26202, 26207, 26209, 26214, 26215, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26245, 26248, 26269, 26274, 26275, 26323, 26329, 26351, 26354, 26363, 26365, 26366, 26367, 26536, 26736, 26790, 26869, 26894, 27048, 27122, 27136, 27142, 27235, 27307, 27321, 27405, 27408, 27463, 27478, 27507, 27509, 27511, 27518, 27521, 27524, 27535, 27537, 27539, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27559, 27563, 27583, 27587, 27590, 27610, 27620, 28021, 28034, 28300, 28351, 28357, 28359, 28365, 28402, 28408, 28411, 28415, 28424, 28430, 28435, 28440, 28442, 28452, 28456, 28460, 28474, 28476, 28477, 28478, 28480, 28485, 28494, 28496, 28506, 28545, 28584, 28598, 28611, 28639, 28640},
    BLM = {10329, 10368, 10518, 10542, 10769, 10771, 10798, 10834, 10835, 10838, 10839, 10911, 18471, 18472, 21341, 21344, 21359, 21362, 21363, 21366, 21373, 21380, 21386, 22252, 22262, 22263, 22271, 22279, 22300, 22302, 22311, 23043, 23110, 23177, 23244, 23311, 23423, 23490, 23557, 23624, 23691, 23714, 23718, 23722, 23726, 23759, 23761, 23766, 23768, 23773, 23775, 23780, 23782, 23787, 23789, 23861, 23898, 23921, 23943, 23966, 23988, 24011, 24033, 24056, 24078, 24101, 24155, 24158, 24161, 24164, 24270, 24275, 24276, 24283, 24290, 24297, 24304, 24307, 24343, 24344, 24345, 24346, 24347, 25414, 25415, 25437, 25440, 25571, 25578, 25593, 25602, 25616, 25689, 25728, 25787, 25794, 25799, 25827, 25832, 25853, 25883, 25950, 25997, 26002, 26003, 26004, 26012, 26014, 26017, 26023, 26030, 26042, 26081, 26082, 26085, 26086, 26088, 26094, 26095, 26096, 26115, 26117, 26119, 26160, 26182, 26184, 26188, 26192, 26193, 26194, 26195, 26199, 26202, 26208, 26213, 26214, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26249, 26269, 26274, 26275, 26323, 26329, 26351, 26354, 26365, 26366, 26367, 26530, 26736, 26790, 26869, 26894, 27048, 27104, 27120, 27235, 27305, 27324, 27405, 27463, 27476, 27509, 27511, 27518, 27521, 27524, 27526, 27535, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27549, 27554, 27559, 27563, 27583, 27587, 27590, 27610, 27620, 27775, 27992, 28059, 28080, 28274, 28351, 28359, 28365, 28381, 28402, 28408, 28409, 28415, 28424, 28430, 28435, 28440, 28442, 28452, 28460, 28474, 28475, 28478, 28494, 28496, 28506, 28516, 28545, 28584, 28611, 28639, 28640},
    RDM = {10329, 10439, 10640, 10769, 10771, 10798, 10835, 18471, 18472, 21358, 21359, 21362, 21367, 21371, 21379, 21380, 21396, 21431, 22252, 22268, 22271, 22279, 22296, 22298, 22299, 22300, 22302, 22311, 23044, 23089, 23111, 23156, 23178, 23223, 23245, 23290, 23312, 23357, 23379, 23424, 23446, 23491, 23513, 23558, 23625, 23692, 23713, 23717, 23721, 23722, 23723, 23725, 23727, 23729, 23732, 23733, 23734, 23735, 23736, 23760, 23761, 23767, 23768, 23774, 23775, 23781, 23782, 23788, 23789, 23861, 23899, 23922, 23944, 23967, 23989, 24012, 24034, 24057, 24079, 24102, 24137, 24140, 24143, 24146, 24149, 24270, 24275, 24276, 24283, 24290, 24297, 24304, 24307, 24344, 24345, 24346, 24347, 25414, 25415, 25416, 25443, 25446, 25554, 25572, 25578, 25616, 25618, 25644, 25689, 25691, 25728, 25827, 25832, 25833, 25849, 25883, 25884, 25894, 25951, 25997, 26002, 26003, 26012, 26017, 26020, 26023, 26029, 26030, 26042, 26081, 26084, 26085, 26086, 26088, 26094, 26095, 26096, 26109, 26110, 26112, 26115, 26117, 26119, 26160, 26182, 26184, 26188, 26192, 26193, 26194, 26195, 26197, 26198, 26199, 26202, 26208, 26209, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26234, 26236, 26245, 26250, 26269, 26274, 26275, 26323, 26324, 26325, 26329, 26332, 26351, 26354, 26357, 26361, 26363, 26365, 26366, 26367, 26679, 26735, 26736, 26790, 26869, 26893, 27031, 27047, 27048, 27120, 27122, 27142, 27207, 27234, 27235, 27289, 27305, 27307, 27321, 27404, 27405, 27476, 27478, 27509, 27511, 27512, 27518, 27521, 27524, 27537, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27559, 27563, 27577, 27583, 27586, 27587, 27615, 27620, 28080, 28351, 28359, 28365, 28379, 28381, 28401, 28402, 28403, 28408, 28409, 28411, 28413, 28415, 28424, 28428, 28430, 28435, 28437, 28440, 28442, 28447, 28450, 28452, 28456, 28472, 28474, 28475, 28477, 28478, 28479, 28491, 28494, 28496, 28506, 28514, 28516, 28517, 28527, 28545, 28579, 28584, 28639, 28640},
    THF = {10326, 10369, 10771, 10834, 18471, 21358, 21371, 21373, 21379, 21380, 21385, 21431, 22252, 22255, 22271, 22279, 22280, 22286, 22296, 22298, 22299, 22302, 22311, 23045, 23112, 23179, 23246, 23313, 23425, 23492, 23537, 23559, 23626, 23648, 23693, 23713, 23717, 23725, 23733, 23734, 23735, 23736, 23756, 23761, 23763, 23768, 23770, 23775, 23777, 23782, 23784, 23789, 23861, 23900, 23923, 23945, 23968, 23990, 24035, 24058, 24080, 24103, 24167, 24173, 24176, 24179, 24270, 24275, 24276, 24283, 24290, 24297, 24306, 24323, 24324, 24325, 24326, 24327, 25414, 25415, 25416, 25449, 25452, 25568, 25570, 25575, 25614, 25642, 25687, 25727, 25786, 25829, 25849, 25880, 25908, 25920, 25947, 25954, 25975, 25995, 25997, 26002, 26003, 26023, 26027, 26029, 26042, 26081, 26084, 26086, 26108, 26117, 26119, 26182, 26187, 26190, 26191, 26192, 26193, 26194, 26197, 26202, 26205, 26214, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26251, 26269, 26274, 26275, 26323, 26328, 26332, 26357, 26365, 26366, 26367, 26871, 27118, 27134, 27135, 27234, 27404, 27460, 27474, 27509, 27511, 27513, 27515, 27518, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27563, 27590, 27615, 27751, 28002, 28351, 28403, 28408, 28413, 28415, 28428, 28431, 28435, 28437, 28442, 28445, 28447, 28450, 28456, 28471, 28474, 28475, 28477, 28478, 28483, 28494, 28496, 28514, 28515, 28516, 28517, 28545, 28584, 28611, 28639},
    PLD = {10396, 10767, 10769, 10771, 10798, 10846, 18471, 18472, 19782, 21344, 21358, 21359, 21362, 21363, 21371, 21380, 21431, 22252, 22262, 22263, 22268, 22271, 22279, 22298, 22299, 22300, 22302, 22311, 23046, 23113, 23180, 23247, 23314, 23426, 23448, 23493, 23560, 23627, 23694, 23713, 23716, 23717, 23721, 23725, 23729, 23757, 23761, 23764, 23768, 23771, 23775, 23778, 23782, 23785, 23789, 23861, 23901, 23924, 23946, 23969, 23991, 24014, 24036, 24059, 24081, 24104, 24137, 24140, 24143, 24146, 24149, 24270, 24283, 24290, 24297, 24305, 24313, 24314, 24315, 24316, 24317, 25415, 25416, 25453, 25454, 25455, 25458, 25558, 25569, 25592, 25636, 25761, 25766, 25767, 25790, 25824, 25828, 25835, 25879, 25898, 25946, 25953, 25985, 26002, 26003, 26004, 26012, 26019, 26022, 26023, 26037, 26042, 26081, 26086, 26095, 26096, 26107, 26115, 26117, 26119, 26182, 26188, 26190, 26191, 26192, 26193, 26194, 26195, 26197, 26199, 26202, 26204, 26211, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26245, 26252, 26269, 26274, 26275, 26323, 26327, 26328, 26329, 26332, 26355, 26357, 26364, 26365, 26366, 26367, 26534, 26671, 26679, 26847, 26855, 26972, 27023, 27114, 27199, 27207, 27375, 27383, 27470, 27494, 27505, 27509, 27513, 27518, 27521, 27522, 27535, 27537, 27538, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27559, 27561, 27563, 27583, 27590, 27615, 27892, 27994, 28179, 28191, 28359, 28363, 28402, 28408, 28410, 28413, 28415, 28428, 28430, 28431, 28434, 28435, 28442, 28447, 28450, 28474, 28475, 28476, 28477, 28478, 28483, 28484, 28485, 28496, 28506, 28514, 28515, 28516, 28527, 28545, 28584, 28611, 28639},
    DRK = {10396, 10769, 10771, 10834, 10844, 10846, 11054, 18471, 21359, 21362, 21371, 21373, 21379, 21380, 21385, 21431, 22252, 22255, 22262, 22263, 22271, 22279, 22281, 22298, 22299, 22300, 22302, 22311, 23047, 23114, 23181, 23248, 23315, 23382, 23427, 23494, 23561, 23628, 23695, 23712, 23713, 23716, 23717, 23721, 23724, 23725, 23729, 23757, 23761, 23764, 23768, 23771, 23775, 23778, 23782, 23785, 23789, 23798, 23861, 23902, 23925, 23947, 23970, 23992, 24015, 24037, 24060, 24082, 24105, 24137, 24140, 24143, 24146, 24149, 24270, 24283, 24297, 24305, 24313, 24314, 24315, 24316, 24317, 25414, 25416, 25461, 25464, 25556, 25569, 25592, 25766, 25767, 25790, 25825, 25828, 25835, 25879, 25946, 25953, 25962, 25963, 25982, 25983, 25997, 26002, 26003, 26004, 26012, 26014, 26017, 26019, 26022, 26030, 26042, 26081, 26086, 26088, 26094, 26095, 26096, 26107, 26116, 26117, 26119, 26160, 26182, 26184, 26185, 26188, 26190, 26191, 26193, 26194, 26197, 26202, 26204, 26211, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26253, 26269, 26274, 26275, 26323, 26327, 26328, 26332, 26334, 26357, 26366, 26367, 26673, 26679, 26790, 26855, 26971, 26972, 27025, 27207, 27222, 27383, 27470, 27494, 27509, 27513, 27518, 27521, 27522, 27523, 27535, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27563, 27590, 27615, 27892, 28137, 28179, 28191, 28359, 28363, 28402, 28408, 28413, 28415, 28428, 28431, 28434, 28435, 28437, 28442, 28447, 28450, 28474, 28475, 28477, 28478, 28482, 28494, 28496, 28506, 28516, 28545, 28584, 28611},
    BST = {10771, 10834, 10846, 18471, 18472, 21344, 21362, 21371, 21373, 21380, 21431, 22252, 22271, 22279, 22296, 22298, 22300, 22302, 22311, 23048, 23115, 23182, 23249, 23316, 23428, 23495, 23562, 23629, 23696, 23723, 23732, 23733, 23734, 23735, 23736, 23756, 23761, 23763, 23768, 23770, 23775, 23777, 23782, 23784, 23789, 23798, 23861, 23903, 23926, 23948, 23993, 24038, 24061, 24083, 24106, 24167, 24170, 24173, 24176, 24179, 24270, 24276, 24283, 24290, 24297, 24306, 24324, 24325, 24326, 24327, 25467, 25470, 25573, 25610, 25767, 25788, 25791, 25796, 25829, 25854, 25880, 25904, 25947, 25952, 25971, 26002, 26003, 26017, 26020, 26026, 26028, 26029, 26042, 26081, 26083, 26084, 26086, 26107, 26117, 26119, 26182, 26190, 26191, 26192, 26193, 26194, 26201, 26202, 26205, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26254, 26269, 26274, 26275, 26323, 26327, 26328, 26332, 26336, 26357, 26365, 26366, 26367, 26540, 26735, 26972, 27025, 27114, 27135, 27234, 27404, 27503, 27509, 27518, 27522, 27527, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27563, 27589, 27590, 27595, 28351, 28402, 28403, 28408, 28413, 28415, 28418, 28428, 28435, 28442, 28447, 28451, 28463, 28471, 28473, 28474, 28475, 28477, 28478, 28494, 28496, 28514, 28516, 28545, 28584, 28611, 28625, 28639},
    BRD = {10298, 10329, 10493, 10769, 10771, 10835, 10911, 18471, 18472, 21341, 21344, 21358, 21359, 21362, 21363, 21367, 21371, 21373, 21380, 21431, 22252, 22262, 22263, 22271, 22279, 22298, 22299, 22300, 22302, 22311, 23049, 23116, 23183, 23250, 23317, 23362, 23429, 23496, 23563, 23630, 23652, 23697, 23713, 23714, 23717, 23721, 23722, 23723, 23725, 23726, 23729, 23760, 23761, 23767, 23768, 23774, 23775, 23781, 23782, 23788, 23789, 23861, 23904, 23927, 23949, 23972, 23994, 24017, 24039, 24062, 24084, 24107, 24122, 24125, 24128, 24131, 24134, 24270, 24283, 24290, 24297, 24304, 24307, 24343, 24344, 24345, 24346, 24347, 25414, 25415, 25416, 25473, 25476, 25562, 25572, 25593, 25618, 25629, 25691, 25728, 25786, 25793, 25831, 25849, 25882, 25884, 25902, 25949, 25951, 25969, 25997, 26002, 26003, 26004, 26012, 26013, 26017, 26020, 26023, 26033, 26042, 26081, 26085, 26086, 26095, 26096, 26098, 26101, 26112, 26115, 26117, 26119, 26182, 26186, 26188, 26190, 26192, 26193, 26194, 26195, 26197, 26199, 26202, 26207, 26209, 26214, 26215, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26245, 26255, 26269, 26274, 26275, 26320, 26323, 26324, 26325, 26328, 26329, 26332, 26354, 26357, 26361, 26366, 26367, 26538, 26669, 26736, 26869, 26886, 26894, 27021, 27048, 27122, 27142, 27197, 27235, 27307, 27318, 27321, 27324, 27373, 27405, 27463, 27478, 27509, 27513, 27518, 27524, 27531, 27535, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27559, 27563, 27577, 27583, 27590, 27610, 27620, 27721, 27775, 27936, 28079, 28300, 28351, 28365, 28402, 28408, 28409, 28413, 28415, 28424, 28428, 28430, 28435, 28437, 28440, 28442, 28443, 28450, 28456, 28474, 28475, 28476, 28477, 28478, 28491, 28494, 28496, 28506, 28514, 28516, 28517, 28527, 28545, 28584, 28596, 28598, 28626, 28639, 28640},
    RNG = {10769, 10771, 23050, 23117, 23184, 23251, 23318, 23385, 23430, 23475, 23497, 23564, 23586, 23631, 23653, 23676, 23698, 23713, 23717, 23721, 23725, 23729, 23732, 23733, 23734, 23735, 23736, 23755, 23761, 23762, 23768, 23769, 23775, 23776, 23782, 23783, 23789, 23861, 23905, 23950, 23995, 24063, 24085, 24108, 24182, 24185, 24188, 24191, 24194, 24270, 24275, 24276, 24283, 24290, 24297, 24306, 24333, 24334, 24335, 24337, 25414, 25415, 25416, 25479, 25482, 25570, 25614, 25687, 25708, 25727, 25791, 25798, 25829, 25836, 25880, 25887, 25947, 25954, 25977, 25997, 26002, 26003, 26017, 26023, 26027, 26029, 26042, 26081, 26084, 26086, 26108, 26111, 26117, 26119, 26182, 26187, 26191, 26192, 26193, 26194, 26197, 26198, 26199, 26202, 26205, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26256, 26269, 26274, 26275, 26323, 26324, 26328, 26332, 26338, 26357, 26366, 26367, 26526, 26679, 26855, 27031, 27118, 27135, 27207, 27234, 27303, 27324, 27383, 27460, 27474, 27509, 27513, 27515, 27518, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27563, 27586, 27587, 27615, 28002, 28351, 28359, 28365, 28403, 28408, 28411, 28413, 28415, 28428, 28430, 28435, 28437, 28440, 28442, 28443, 28450, 28456, 28474, 28475, 28477, 28478, 28479, 28494, 28496, 28514, 28516, 28517, 28527, 28545, 28584, 28611},
    SAM = {10347, 10364, 10637, 10767, 10769, 10771, 10798, 10834, 18471, 18472, 19782, 21344, 21358, 21362, 21363, 21367, 21371, 21380, 21382, 21431, 22252, 22262, 22271, 22279, 22281, 22298, 22299, 22300, 22302, 22311, 23051, 23118, 23185, 23252, 23319, 23409, 23431, 23453, 23498, 23565, 23632, 23699, 23713, 23715, 23717, 23719, 23721, 23723, 23725, 23727, 23729, 23758, 23761, 23765, 23768, 23772, 23775, 23779, 23782, 23786, 23789, 23798, 23861, 23906, 23929, 23951, 23974, 24019, 24041, 24086, 24109, 24182, 24185, 24188, 24191, 24194, 24270, 24275, 24276, 24283, 24290, 24297, 24305, 24313, 24314, 24315, 24316, 24317, 25415, 25416, 25485, 25488, 25552, 25569, 25629, 25634, 25636, 25767, 25792, 25830, 25835, 25854, 25881, 25892, 25948, 25953, 25959, 25979, 26002, 26003, 26023, 26035, 26042, 26081, 26086, 26107, 26116, 26117, 26119, 26182, 26185, 26191, 26192, 26193, 26194, 26197, 26198, 26202, 26206, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26257, 26269, 26274, 26275, 26323, 26328, 26332, 26334, 26357, 26361, 26366, 26367, 26528, 26959, 27134, 27135, 27222, 27231, 27283, 27397, 27503, 27509, 27511, 27512, 27518, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27563, 27586, 27590, 27994, 28351, 28359, 28365, 28402, 28408, 28411, 28413, 28415, 28428, 28431, 28435, 28440, 28449, 28450, 28456, 28467, 28474, 28475, 28477, 28478, 28479, 28482, 28483, 28492, 28493, 28494, 28496, 28514, 28515, 28516, 28517, 28545, 28584, 28611, 28639},
    NIN = {10767, 10769, 10771, 10798, 10834, 11054, 18471, 21362, 21371, 21373, 21379, 21380, 21385, 21431, 22252, 22255, 22263, 22271, 22279, 22280, 22286, 22296, 22298, 22299, 22302, 22311, 23052, 23119, 23186, 23253, 23320, 23432, 23499, 23566, 23633, 23700, 23713, 23717, 23721, 23725, 23729, 23732, 23733, 23734, 23735, 23736, 23758, 23761, 23765, 23768, 23772, 23775, 23779, 23782, 23786, 23789, 23861, 23907, 23930, 23952, 23975, 23997, 24020, 24042, 24065, 24087, 24110, 24122, 24125, 24128, 24131, 24134, 24270, 24276, 24283, 24290, 24297, 24306, 24323, 24324, 24325, 24326, 24327, 25415, 25416, 25491, 25494, 25552, 25570, 25629, 25642, 25687, 25708, 25786, 25792, 25830, 25836, 25854, 25881, 25887, 25920, 25948, 25959, 25979, 26002, 26003, 26012, 26023, 26027, 26035, 26037, 26042, 26081, 26086, 26095, 26096, 26108, 26115, 26117, 26119, 26182, 26187, 26188, 26191, 26192, 26193, 26194, 26197, 26202, 26206, 26214, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26258, 26269, 26270, 26274, 26275, 26323, 26328, 26332, 26355, 26357, 26361, 26366, 26367, 26528, 26871, 27118, 27134, 27135, 27231, 27234, 27324, 27404, 27436, 27509, 27515, 27518, 27521, 27537, 27538, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27559, 27563, 27590, 27615, 27856, 27994, 28007, 28313, 28351, 28365, 28403, 28408, 28413, 28414, 28415, 28428, 28435, 28440, 28442, 28447, 28450, 28455, 28456, 28471, 28474, 28475, 28476, 28477, 28478, 28482, 28483, 28494, 28496, 28506, 28514, 28515, 28516, 28517, 28545, 28584, 28611},
    DRG = {10326, 10769, 10771, 10834, 10844, 10846, 11054, 18471, 18472, 21344, 21362, 21371, 21373, 21380, 21431, 22252, 22271, 22279, 22281, 22296, 22298, 22299, 22300, 22302, 22311, 23053, 23120, 23187, 23254, 23321, 23366, 23433, 23500, 23567, 23634, 23701, 23713, 23717, 23721, 23725, 23727, 23729, 23756, 23761, 23763, 23768, 23770, 23775, 23777, 23782, 23784, 23789, 23797, 23798, 23861, 23908, 23931, 23953, 23976, 23998, 24021, 24043, 24066, 24088, 24111, 24182, 24185, 24188, 24191, 24194, 24270, 24274, 24283, 24290, 24297, 24305, 24314, 24315, 24316, 24317, 25414, 25415, 25497, 25500, 25558, 25569, 25592, 25766, 25767, 25790, 25828, 25835, 25879, 25886, 25898, 25946, 25953, 25965, 25985, 26002, 26003, 26012, 26017, 26022, 26026, 26028, 26029, 26042, 26078, 26081, 26083, 26084, 26086, 26095, 26096, 26107, 26117, 26119, 26182, 26184, 26185, 26190, 26191, 26192, 26193, 26194, 26197, 26201, 26202, 26204, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26245, 26259, 26269, 26274, 26275, 26323, 26327, 26328, 26332, 26334, 26336, 26357, 26365, 26366, 26367, 26534, 26679, 26715, 26855, 26971, 26972, 27135, 27207, 27234, 27383, 27509, 27518, 27521, 27522, 27523, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27559, 27563, 27589, 27590, 27595, 28137, 28351, 28359, 28402, 28403, 28408, 28413, 28415, 28418, 28428, 28431, 28435, 28447, 28449, 28450, 28451, 28467, 28473, 28474, 28475, 28476, 28477, 28478, 28494, 28496, 28506, 28516, 28545, 28584, 28611, 28630, 28639},
    SMN = {10329, 10368, 10372, 10518, 10542, 10769, 10771, 10834, 10835, 10839, 10911, 11054, 18470, 18471, 18472, 21341, 21344, 21359, 21361, 21362, 21363, 21366, 21373, 21380, 21386, 21395, 22252, 22262, 22263, 22271, 22279, 22299, 22300, 22302, 22311, 23121, 23434, 23501, 23568, 23635, 23702, 23713, 23717, 23718, 23721, 23722, 23725, 23726, 23729, 23760, 23761, 23767, 23774, 23775, 23781, 23782, 23788, 23789, 23861, 23932, 23954, 23977, 23999, 24022, 24044, 24067, 24089, 24112, 24158, 24161, 24164, 24270, 24275, 24283, 24290, 24297, 24304, 24307, 24343, 24344, 24345, 24346, 24347, 25414, 25415, 25503, 25506, 25566, 25573, 25577, 25593, 25602, 25616, 25689, 25728, 25788, 25793, 25827, 25831, 25834, 25882, 25885, 25906, 25949, 25952, 25973, 25993, 25997, 26002, 26003, 26004, 26012, 26023, 26026, 26028, 26042, 26081, 26082, 26083, 26086, 26087, 26088, 26095, 26096, 26098, 26099, 26115, 26117, 26119, 26182, 26188, 26192, 26193, 26194, 26195, 26197, 26199, 26201, 26202, 26207, 26210, 26214, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26241, 26245, 26260, 26269, 26274, 26275, 26320, 26323, 26329, 26336, 26342, 26354, 26357, 26365, 26366, 26367, 26542, 26736, 26769, 26790, 26869, 26894, 27048, 27104, 27120, 27235, 27289, 27321, 27405, 27476, 27509, 27511, 27518, 27524, 27535, 27537, 27539, 27541, 27543, 27544, 27545, 27549, 27554, 27559, 27563, 27583, 27587, 27589, 27590, 27605, 27610, 27620, 27775, 27992, 28059, 28274, 28292, 28351, 28359, 28365, 28402, 28408, 28415, 28418, 28424, 28430, 28435, 28440, 28442, 28450, 28460, 28473, 28474, 28477, 28478, 28494, 28496, 28506, 28514, 28516, 28519, 28524, 28527, 28545, 28584, 28605, 28611, 28631, 28639, 28640},
    BLU = {10329, 10368, 10407, 10439, 10479, 10518, 10542, 10769, 10771, 10798, 18471, 18472, 21344, 21358, 21359, 21362, 21371, 21380, 21389, 21431, 22252, 22253, 22263, 22264, 22270, 22271, 22279, 22298, 22299, 22300, 22302, 22311, 23055, 23122, 23189, 23256, 23323, 23435, 23502, 23524, 23569, 23636, 23703, 23713, 23717, 23721, 23723, 23725, 23729, 23732, 23733, 23734, 23735, 23736, 23756, 23761, 23763, 23768, 23770, 23775, 23777, 23782, 23784, 23789, 23861, 23910, 23933, 23955, 23978, 24000, 24023, 24045, 24068, 24090, 24113, 24137, 24140, 24143, 24146, 24149, 24270, 24290, 24306, 24344, 24345, 24346, 24347, 25414, 25415, 25509, 25512, 25560, 25572, 25578, 25614, 25616, 25687, 25689, 25727, 25795, 25832, 25849, 25883, 25884, 25900, 25950, 25951, 25967, 25987, 26002, 26003, 26012, 26020, 26023, 26042, 26081, 26085, 26086, 26095, 26096, 26098, 26104, 26108, 26117, 26119, 26182, 26188, 26192, 26193, 26194, 26195, 26196, 26197, 26199, 26202, 26208, 26209, 26214, 26215, 26218, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26245, 26261, 26269, 26274, 26275, 26323, 26324, 26328, 26329, 26332, 26351, 26361, 26366, 26367, 26536, 26679, 26736, 26894, 27048, 27100, 27104, 27118, 27120, 27207, 27235, 27324, 27383, 27405, 27460, 27474, 27476, 27503, 27505, 27509, 27511, 27513, 27518, 27523, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27563, 27583, 27584, 27587, 27590, 27610, 27615, 27620, 28351, 28402, 28408, 28409, 28413, 28415, 28421, 28428, 28430, 28431, 28434, 28435, 28437, 28440, 28442, 28450, 28456, 28474, 28475, 28476, 28477, 28478, 28494, 28496, 28506, 28516, 28527, 28538, 28545, 28579, 28584, 28604, 28611, 28639, 28640},
    COR = {10769, 10771, 10834, 23056, 23123, 23190, 23257, 23324, 23436, 23458, 23503, 23548, 23570, 23592, 23637, 23704, 23713, 23717, 23721, 23725, 23729, 23732, 23733, 23734, 23735, 23736, 23755, 23761, 23762, 23768, 23769, 23775, 23776, 23782, 23783, 23789, 23861, 23911, 23934, 23956, 23979, 24001, 24024, 24046, 24069, 24091, 24114, 24182, 24185, 24188, 24191, 24194, 24270, 24275, 24276, 24283, 24290, 24297, 24306, 24333, 24334, 24335, 24337, 25414, 25415, 25416, 25515, 25570, 25575, 25614, 25687, 25727, 25791, 25798, 25829, 25836, 25849, 25880, 25947, 25957, 25997, 26002, 26003, 26004, 26017, 26023, 26027, 26042, 26081, 26086, 26108, 26111, 26115, 26117, 26119, 26182, 26187, 26191, 26192, 26193, 26194, 26197, 26198, 26199, 26202, 26205, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26262, 26269, 26274, 26275, 26323, 26328, 26332, 26338, 26357, 26361, 26366, 26367, 26679, 26855, 27031, 27118, 27135, 27207, 27234, 27303, 27383, 27460, 27474, 27509, 27518, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27563, 27586, 27587, 27615, 28002, 28351, 28359, 28365, 28402, 28403, 28408, 28411, 28413, 28415, 28428, 28435, 28437, 28440, 28442, 28445, 28447, 28450, 28456, 28468, 28474, 28475, 28477, 28478, 28479, 28494, 28496, 28514, 28516, 28517, 28527, 28545, 28584, 28611},
    PUP = {10771, 18471, 18472, 21344, 21362, 21367, 21380, 21389, 22252, 22253, 22264, 22271, 22279, 22296, 22300, 22302, 22311, 23057, 23124, 23191, 23258, 23325, 23437, 23504, 23571, 23638, 23705, 23723, 23727, 23732, 23733, 23734, 23735, 23736, 23758, 23761, 23765, 23768, 23772, 23775, 23779, 23782, 23786, 23789, 23861, 23912, 23935, 23957, 23980, 24002, 24025, 24047, 24092, 24115, 24167, 24170, 24173, 24176, 24179, 24270, 24274, 24276, 24283, 24290, 24297, 24306, 24324, 24325, 24326, 24327, 25521, 25564, 25573, 25642, 25704, 25728, 25792, 25830, 25881, 25948, 25971, 25997, 26002, 26003, 26004, 26017, 26026, 26042, 26081, 26086, 26115, 26116, 26117, 26119, 26182, 26185, 26191, 26192, 26193, 26194, 26202, 26206, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26263, 26269, 26274, 26275, 26323, 26341, 26357, 26366, 26367, 26540, 26893, 27047, 27234, 27289, 27301, 27379, 27404, 27509, 27513, 27518, 27537, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27563, 27590, 27620, 27751, 28135, 28351, 28402, 28403, 28408, 28415, 28430, 28431, 28435, 28440, 28442, 28471, 28474, 28475, 28477, 28478, 28494, 28496, 28514, 28516, 28527, 28545, 28584, 28639, 28640, 28642},
    DNC = {10369, 10479, 10767, 10769, 10771, 10798, 10834, 10844, 18471, 19782, 21358, 21362, 21371, 21380, 21431, 22252, 22253, 22264, 22271, 22279, 22280, 22286, 22296, 22298, 22299, 22302, 22311, 23058, 23125, 23192, 23259, 23326, 23438, 23505, 23572, 23639, 23706, 23713, 23717, 23721, 23725, 23729, 23732, 23733, 23734, 23735, 23736, 23756, 23761, 23763, 23768, 23770, 23775, 23777, 23782, 23784, 23789, 23861, 23913, 23936, 23958, 23981, 24003, 24026, 24048, 24071, 24093, 24167, 24170, 24173, 24176, 24179, 24270, 24274, 24276, 24283, 24290, 24297, 24306, 24323, 24324, 24325, 24326, 24327, 25414, 25415, 25416, 25527, 25530, 25568, 25570, 25614, 25642, 25653, 25687, 25786, 25829, 25880, 25887, 25908, 25920, 25947, 25975, 25995, 26002, 26003, 26004, 26020, 26023, 26029, 26042, 26081, 26084, 26086, 26108, 26110, 26112, 26117, 26119, 26182, 26190, 26191, 26192, 26193, 26194, 26197, 26202, 26205, 26214, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26264, 26269, 26274, 26275, 26323, 26328, 26332, 26357, 26361, 26366, 26367, 26871, 27118, 27134, 27135, 27234, 27303, 27404, 27474, 27509, 27511, 27513, 27518, 27537, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27563, 27577, 27590, 27615, 27751, 28351, 28365, 28402, 28403, 28408, 28413, 28415, 28428, 28431, 28435, 28437, 28440, 28442, 28445, 28447, 28450, 28456, 28471, 28474, 28475, 28477, 28478, 28483, 28491, 28494, 28496, 28514, 28515, 28516, 28517, 28545, 28584, 28611},
    SCH = {10298, 10329, 10372, 10640, 10769, 10771, 10835, 10838, 10839, 18470, 18471, 18472, 21341, 21359, 21362, 21363, 21366, 21380, 21386, 22252, 22262, 22263, 22268, 22271, 22279, 22299, 22300, 22302, 22311, 23060, 23127, 23194, 23261, 23328, 23439, 23506, 23529, 23573, 23640, 23707, 23713, 23717, 23718, 23721, 23722, 23725, 23726, 23729, 23759, 23761, 23766, 23768, 23773, 23775, 23780, 23782, 23787, 23789, 23861, 23915, 23937, 23960, 23982, 24005, 24027, 24050, 24072, 24095, 24117, 24152, 24155, 24158, 24161, 24164, 24270, 24275, 24276, 24283, 24290, 24297, 24304, 24307, 24343, 24344, 24345, 24346, 24347, 25414, 25415, 25533, 25571, 25602, 25616, 25618, 25689, 25691, 25728, 25794, 25799, 25827, 25832, 25853, 25883, 25900, 25950, 25967, 25997, 26002, 26003, 26004, 26012, 26013, 26017, 26023, 26030, 26042, 26081, 26082, 26085, 26086, 26088, 26094, 26095, 26096, 26098, 26115, 26117, 26119, 26160, 26182, 26184, 26188, 26192, 26193, 26194, 26195, 26197, 26199, 26202, 26208, 26213, 26214, 26215, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26245, 26265, 26269, 26274, 26275, 26323, 26326, 26329, 26351, 26354, 26365, 26366, 26367, 26536, 26736, 26869, 26894, 27048, 27120, 27122, 27142, 27235, 27307, 27321, 27405, 27463, 27476, 27478, 27509, 27511, 27518, 27521, 27524, 27526, 27535, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27559, 27563, 27583, 27587, 27590, 27610, 27620, 28080, 28135, 28274, 28300, 28351, 28365, 28402, 28408, 28409, 28424, 28430, 28435, 28440, 28442, 28450, 28452, 28460, 28474, 28476, 28478, 28494, 28506, 28516, 28545, 28584, 28596, 28598, 28611, 28639, 28640},
    GEO = {10298, 10329, 10372, 10518, 10542, 10581, 10769, 10771, 10835, 10839, 10911, 18470, 18471, 18472, 21341, 21344, 21359, 21361, 21362, 21363, 21366, 21380, 21386, 22252, 22262, 22263, 22271, 22279, 22299, 22300, 22302, 22311, 23061, 23128, 23195, 23262, 23329, 23440, 23507, 23574, 23641, 23664, 23708, 23713, 23714, 23717, 23721, 23722, 23725, 23726, 23729, 23759, 23761, 23766, 23768, 23773, 23775, 23780, 23782, 23787, 23789, 23861, 23916, 23938, 23961, 23983, 24006, 24028, 24051, 24073, 24096, 24152, 24155, 24158, 24161, 24164, 24270, 24275, 24276, 24283, 24290, 24297, 24304, 24307, 24343, 24344, 24345, 24346, 24347, 25414, 25415, 25539, 25542, 25571, 25578, 25593, 25602, 25616, 25689, 25728, 25787, 25794, 25799, 25832, 25853, 25883, 25950, 25955, 25997, 26000, 26002, 26003, 26004, 26012, 26013, 26014, 26017, 26018, 26023, 26030, 26042, 26078, 26081, 26082, 26085, 26086, 26088, 26094, 26095, 26096, 26098, 26105, 26106, 26115, 26117, 26119, 26160, 26182, 26188, 26192, 26193, 26194, 26195, 26196, 26197, 26199, 26201, 26202, 26208, 26213, 26214, 26215, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26245, 26266, 26269, 26274, 26275, 26320, 26323, 26326, 26329, 26351, 26354, 26365, 26366, 26367, 26530, 26665, 26736, 26790, 26796, 26797, 26869, 26894, 27048, 27104, 27120, 27235, 27324, 27405, 27463, 27476, 27493, 27509, 27511, 27513, 27524, 27526, 27535, 27537, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27559, 27563, 27583, 27584, 27587, 27589, 27590, 27595, 27605, 27610, 27620, 27775, 27992, 28059, 28080, 28200, 28274, 28351, 28359, 28365, 28379, 28402, 28408, 28409, 28415, 28424, 28430, 28435, 28440, 28442, 28450, 28451, 28452, 28460, 28472, 28474, 28476, 28478, 28496, 28506, 28514, 28516, 28527, 28545, 28584, 28596, 28598, 28611, 28637, 28639, 28640, 28643},
    RUN = {10317, 10435, 10767, 10769, 10771, 10798, 11054, 21359, 21362, 21371, 21379, 21380, 21385, 21431, 22252, 22255, 22263, 22268, 22271, 22279, 22280, 22281, 22286, 22296, 22298, 22299, 22302, 22311, 23062, 23129, 23196, 23263, 23330, 23397, 23419, 23441, 23486, 23508, 23575, 23620, 23642, 23709, 23713, 23717, 23721, 23725, 23729, 23759, 23761, 23766, 23768, 23773, 23775, 23780, 23782, 23787, 23789, 23861, 23917, 23939, 23962, 23984, 24007, 24029, 24052, 24074, 24097, 24119, 24137, 24140, 24143, 24146, 24149, 24270, 24275, 24283, 24290, 24297, 24306, 24323, 24324, 24325, 24326, 24327, 25415, 25543, 25544, 25545, 25548, 25568, 25572, 25614, 25653, 25687, 25786, 25795, 25824, 25829, 25833, 25880, 25884, 25908, 25947, 25995, 26002, 26003, 26012, 26020, 26023, 26029, 26037, 26039, 26042, 26081, 26084, 26086, 26095, 26096, 26098, 26108, 26115, 26117, 26119, 26182, 26184, 26185, 26188, 26190, 26191, 26193, 26194, 26195, 26197, 26202, 26205, 26209, 26214, 26221, 26225, 26226, 26227, 26228, 26229, 26230, 26231, 26232, 26234, 26236, 26244, 26245, 26267, 26269, 26274, 26275, 26323, 26328, 26329, 26332, 26334, 26355, 26357, 26364, 26366, 26367, 26544, 26679, 26721, 26735, 26782, 26855, 27047, 27100, 27118, 27134, 27207, 27234, 27280, 27303, 27383, 27404, 27509, 27511, 27521, 27535, 27537, 27538, 27539, 27540, 27541, 27543, 27544, 27545, 27547, 27549, 27554, 27559, 27563, 27583, 27590, 27615, 28067, 28173, 28351, 28359, 28365, 28402, 28408, 28413, 28415, 28428, 28430, 28431, 28434, 28435, 28440, 28442, 28450, 28456, 28474, 28475, 28476, 28478, 28483, 28496, 28506, 28515, 28516, 28524, 28527, 28545, 28584, 28611, 28639},
}}
