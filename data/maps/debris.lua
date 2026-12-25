local m = require('maps/mg')

m.header('Asteroid')

-- Wave 1: Narrow Gate (introduces indestructible floating debris funnels + scouts shooting through rocks)
m.defencounter('narrow_gate')
	m.debris{'rock_large', move='down', speed=2, png='asteroid9.png', width=115, height=95}
	m.enemy{'belt_scout', shoot='straight', move='down', hp=4, speed=3}

	m.encounter('rock_large', 0.0, 12, 0)
	m.encounter('rock_large', 0.0, 88, 0)
	m.encounter('belt_scout', 0.6, 50, 0)
	m.encounter('belt_scout', 1.4, 35, 0)
	m.encounter('belt_scout', 1.4, 65, 0)
	m.encounter('rock_large', 2.8, 50, 0)
	m.encounter('belt_scout', 3.4, 22, 0)
	m.encounter('belt_scout', 3.4, 78, 0)
	m.encounter('rock_large', 5.2, 12, 0)
	m.encounter('rock_large', 5.2, 88, 0)
	m.encounter('belt_scout', 5.8, 40, 0)
	m.encounter('belt_scout', 5.8, 60, 0)

-- Wave 2: Slalom Chute (S-curve debris canyon forcing left/right/center routing)
m.defencounter('slalom_chute')
	m.debris{'chute_rock', move='down', speed=3, png='asteroid9.png', width=115, height=95}
	m.enemy{'chute_raider', shoot='straight', move='down', hp=5, speed=4}
	m.enemy{'chute_sweeper_l', shoot='straight', move='horzleft', hp=4, speed=5}
	m.enemy{'chute_sweeper_r', shoot='straight', move='horzright', hp=4, speed=5}

	-- Gate 1: blocks left+center -> funnel RIGHT
	m.encounter('chute_rock', 0.0, 12, 0)
	m.encounter('chute_rock', 0.0, 36, 0)
	m.encounter('chute_raider', 0.8, 75, 0)
	m.encounter('chute_sweeper_l', 1.5, 100, 70)
	-- Gate 2: blocks center+right -> funnel LEFT
	m.encounter('chute_rock', 2.6, 64, 0)
	m.encounter('chute_rock', 2.6, 88, 0)
	m.encounter('chute_raider', 3.4, 25, 0)
	m.encounter('chute_sweeper_r', 4.1, 0, 85)
	-- Gate 3: blocks sides -> funnel CENTER
	m.encounter('chute_rock', 5.2, 12, 0)
	m.encounter('chute_rock', 5.2, 88, 0)
	m.encounter('chute_raider', 5.8, 45, 0)
	m.encounter('chute_raider', 5.8, 55, 0)
	-- Gate 4: blocks left+center again -> funnel RIGHT
	m.encounter('chute_rock', 7.6, 12, 0)
	m.encounter('chute_rock', 7.6, 36, 0)
	m.encounter('chute_raider', 8.2, 72, 0)
	m.encounter('chute_raider', 8.8, 82, 0)

-- Wave 3: Bunker Snipers (stationary rock cover; enemies shoot right through it)
m.defencounter('bunker_snipers')
	m.debris{'bunker_rock', move='downstop', speed=3, meta=1.3, png='asteroid9.png', width=115, height=95}
	m.debris{'bunker_mid', move='downstop', speed=3, meta=2.0, png='asteroid9.png', width=115, height=95}
	m.enemy{'bunker_beam', shoot='beam', move='downstop', hp=14, speed=2, meta=0.75, level=1}
	m.enemy{'bunker_flower', shoot='flower', move='downstop', hp=18, speed=2, meta=0.75, level=2}
	m.enemy{'belt_runner_r', shoot='straight', move='horzright', hp=4, speed=5}
	m.enemy{'belt_runner_l', shoot='straight', move='horzleft', hp=4, speed=5}

	m.encounter('bunker_rock', 0.0, 16, 0)
	m.encounter('bunker_rock', 0.0, 84, 0)
	m.encounter('bunker_mid', 0.0, 50, 0)
	m.encounter('bunker_beam', 0.4, 24, 0)
	m.encounter('bunker_flower', 0.4, 50, 0)
	m.encounter('bunker_beam', 0.4, 76, 0)
for i = 1, 3 do
	m.encounter('belt_runner_r', 2.5 + i * 2.5, 0, 95)
	m.encounter('belt_runner_l', 3.7 + i * 2.5, 100, 110)
end

-- Wave 4: Cracked Barricade (destructible 75-HP damage-sponge rocks shielding heavy gunners)
m.defencounter('cracked_barricade')
	m.debris{'sponge_rock', move='downstop', hp=75, speed=3, meta=1.3, png='asteroid8.png', width=60, height=54}
	m.enemy{'barricade_gunner', shoot='big', move='downstop', hp=16, speed=2, meta=0.75, level=1}

	m.encounter('sponge_rock', 0.0, 20, 0)
	m.encounter('sponge_rock', 0.0, 35, 0)
	m.encounter('sponge_rock', 0.0, 50, 0)
	m.encounter('sponge_rock', 0.0, 65, 0)
	m.encounter('sponge_rock', 0.0, 80, 0)
	m.encounter('barricade_gunner', 0.4, 25, 0)
	m.encounter('barricade_gunner', 0.4, 50, 0)
	m.encounter('barricade_gunner', 0.4, 75, 0)
for i = 1, 3 do
	m.encounter('belt_runner_r', 2.0 + i * 2.8, 0, 80)
	m.encounter('belt_runner_l', 3.4 + i * 2.8, 100, 95)
end

-- Wave 5: Cross Current (vertical side boulders + horizontal drifting chunks + weaving spinners)
m.defencounter('cross_current')
	m.debris{'drift_chunk_r', move='horzright', speed=3, png='asteroid7.png', width=53, height=34}
	m.debris{'drift_chunk_l', move='horzleft', speed=3, png='asteroid7.png', width=53, height=34}
	m.enemy{'belt_spin_sin', shoot='spin', move='downsin', hp=9, speed=3, level=1}
	m.enemy{'belt_spin_cos', shoot='spin', move='downcos', hp=9, speed=3, level=1}

for i = 1, 3 do
	m.encounter('rock_large', (i - 1) * 3.5, 14, 0)
	m.encounter('rock_large', (i - 1) * 3.5, 86, 0)
	m.encounter('drift_chunk_r', 1.0 + (i - 1) * 3.2, 0, 55 + i * 15)
	m.encounter('drift_chunk_l', 2.6 + (i - 1) * 3.2, 100, 65 + i * 15)
end
for i = 1, 4 do
	m.encounter('belt_spin_sin', 0.8 + i * 1.9, 40, 0)
	m.encounter('belt_spin_cos', 1.6 + i * 1.9, 60, 0)
end

-- Wave 6: Pinball Canyon (fast medium boulders + edge raiders firing crosswise through the rocks)
m.defencounter('pinball_canyon')
	m.debris{'rock_med', move='down', speed=4, png='asteroid8.png', width=60, height=54}
	m.enemy{'ambush_l', shoot='right', move='down', hp=4, speed=6, level=1}
	m.enemy{'ambush_r', shoot='left', move='down', hp=4, speed=6, level=1}

for i = 1, 5 do
	m.encounter('rock_med', i * 1.4, 22 + ((i * 19) % 56), 0)
	m.encounter('rock_med', i * 1.4 + 0.7, 78 - ((i * 17) % 56), 0)
	m.encounter('ambush_l', i * 1.5, 5, 0)
	m.encounter('ambush_r', i * 1.5 + 0.75, 95, 0)
end

-- Wave 7: Revolving Fort (stationary rock cover on flanks + Warden guns behind + center X-tracker)
m.defencounter('revolving_fort')
	m.debris{'fort_pillar', move='downstop', speed=3, meta=1.4, png='asteroid9.png', width=115, height=95}
	m.enemy{'fort_warden', shoot='flower', move='downstop', hp=50, speed=2, meta=0.75, level=997}
	m.enemy{'lane_tracker', shoot='straight', move='downstoptrack', hp=22, speed=4, meta=0.85}

	m.encounter('fort_pillar', 0.0, 24, 0)
	m.encounter('fort_pillar', 0.0, 76, 0)
	m.encounter('lane_tracker', 0.2, 50, 0)
	m.encounter('fort_warden', 0.4, 24, 0)
	m.encounter('fort_warden', 0.4, 76, 0)
for i = 1, 4 do
	m.encounter('belt_runner_r', 2.5 + i * 2.6, 0, 88)
	m.encounter('belt_runner_l', 3.8 + i * 2.6, 100, 104)
end

-- Wave 8: Avalanche (diagonal rockslide + heavy gunners and lancers shooting through it)
m.defencounter('avalanche')
	m.debris{'slide_rock_r', move='downright', speed=3, png='asteroid8.png', width=60, height=54}
	m.debris{'slide_rock_l', move='downleft', speed=3, png='asteroid8.png', width=60, height=54}
	m.enemy{'avalanche_big', shoot='big', move='down', hp=14, speed=2, level=2}
	m.enemy{'avalanche_beam', shoot='beam', move='down', hp=8, speed=4, level=1}

for i = 1, 4 do
	m.encounter('slide_rock_r', i * 1.7, 5, 0)
	m.encounter('slide_rock_l', i * 1.7 + 0.85, 95, 0)
end
for i = 1, 4 do
	m.encounter('avalanche_big', 0.8 + i * 1.8, 20 + (i - 1) * 20, 0)
	m.encounter('avalanche_beam', 1.6 + i * 1.8, 80 - (i - 1) * 18, 0)
end

-- Wave 9: Crag Overlord Boss (flank rock pillars + center falling boulders + Relic boss pattern 998)
m.defencounter('belt_boss')
	m.debris{'boss_pillar', move='downstop', speed=3, meta=1.55, png='asteroid9.png', width=115, height=95}
	m.debris{'boss_boulder', move='down', speed=2, png='asteroid8.png', width=60, height=54}
	m.enemy{'crag_overlord', png='bossman.png', shoot='flower', move='downstop', hp=400, speed=1, meta=1.6, level=998}
	m.enemy{'boss_escort_l', shoot='spin', move='horzrightstop', hp=12, speed=4, meta=0.55, level=1}
	m.enemy{'boss_escort_r', shoot='spin', move='horzleftstop', hp=12, speed=4, meta=0.55, level=1}

	m.encounter('boss_pillar', 0.5, 18, 0)
	m.encounter('boss_pillar', 0.5, 82, 0)
	m.encounter('crag_overlord', 1.5, 50, 0)
for i = 1, 5 do
	m.encounter('boss_boulder', 3.0 + i * 4.5, 50, 0)
end
for i = 1, 2 do
	m.encounter('boss_escort_l', 8.0 + i * 10.0, 0, 26 + i * 12)
	m.encounter('boss_escort_r', 8.0 + i * 10.0, 100, 26 + i * 12)
end
for i = 1, 4 do
	m.encounter('belt_runner_r', 4.5 + i * 5.5, 0, 95)
end

m.group('narrow_gate')
m.group('slalom_chute')
m.group('bunker_snipers')
m.group('cracked_barricade')
m.group('cross_current')
m.group('pinball_canyon')
m.group('revolving_fort')
m.group('avalanche')
m.group('belt_boss')

m.generate()
