local m = require('maps/mg')

m.header('Ruins')

-- Wave 1: Outer Perimeter (V-formation scouts + angled drifters)
m.defencounter('outer_perimeter')
	m.enemy{'ruin_scout', shoot='straight', move='down', hp=2, speed=3}
	m.enemy{'ruin_drifter_l', shoot='straight', move='downleft', hp=3, speed=4}
	m.enemy{'ruin_drifter_r', shoot='straight', move='downright', hp=3, speed=4}

	m.encounter('ruin_scout', 0.0, 50, 0)
	m.encounter('ruin_scout', 0.6, 35, 0)
	m.encounter('ruin_scout', 0.6, 65, 0)
	m.encounter('ruin_scout', 1.2, 20, 0)
	m.encounter('ruin_scout', 1.2, 80, 0)
	m.encounter('ruin_drifter_r', 2.5, 0, 0)
	m.encounter('ruin_drifter_l', 2.5, 100, 0)
	m.encounter('ruin_drifter_r', 3.5, 10, 0)
	m.encounter('ruin_drifter_l', 3.5, 90, 0)
	m.encounter('ruin_scout', 4.5, 40, 0)
	m.encounter('ruin_scout', 4.5, 60, 0)

-- Wave 2: Derelict Crossfire (edge raiders + horizontal sweepers)
m.defencounter('derelict_crossfire')
	m.enemy{'edge_raider_l', shoot='right', move='down', hp=2, speed=7, level=1}
	m.enemy{'edge_raider_r', shoot='left', move='down', hp=2, speed=7, level=1}
	m.enemy{'wreck_sweeper_l', shoot='straight', move='horzleft', hp=3, speed=5}
	m.enemy{'wreck_sweeper_r', shoot='straight', move='horzright', hp=3, speed=5}

for i = 1, 6 do
	m.encounter('edge_raider_l', i * 0.55, 5, 0)
	m.encounter('edge_raider_r', i * 0.55 + 0.25, 95, 0)
end
for i = 1, 4 do
	m.encounter('wreck_sweeper_l', 1.0 + i * 1.1, 100, 15 + i * 12)
	m.encounter('wreck_sweeper_r', 1.5 + i * 1.1, 0, 20 + i * 12)
end

-- Wave 3: Sunken Pillars (stationary heavy turrets + weaving wisps)
m.defencounter('sunken_pillars')
	m.enemy{'pillar_turret', shoot='big', move='downstop', hp=11, speed=2, meta=1.2, level=1}
	m.enemy{'pillar_deep', shoot='big', move='downstop', hp=11, speed=2, meta=2.4, level=0}
	m.enemy{'ruin_wisp_sin', shoot='straight', move='downsin', hp=4, speed=3}
	m.enemy{'ruin_wisp_cos', shoot='straight', move='downcos', hp=4, speed=3}

	m.encounter('pillar_turret', 0.0, 22, 0)
	m.encounter('pillar_turret', 0.0, 78, 0)
	m.encounter('pillar_deep', 1.5, 38, 0)
	m.encounter('pillar_deep', 1.5, 62, 0)
for i = 1, 6 do
	m.encounter('ruin_wisp_sin', 2.0 + i * 1.1, 50, 0)
	m.encounter('ruin_wisp_cos', 2.5 + i * 1.1, 50, 0)
end

-- Wave 4: Crushing Walls (beam gatekeepers + diagonal spin flankers)
m.defencounter('crushing_walls')
	m.enemy{'gatekeeper_l', shoot='beam', move='horzrightstop', hp=10, speed=4, meta=0.65, level=1}
	m.enemy{'gatekeeper_r', shoot='beam', move='horzleftstop', hp=10, speed=4, meta=0.65, level=1}
	m.enemy{'stalker_r', shoot='spin', move='downright', hp=3, speed=5, level=1}
	m.enemy{'stalker_l', shoot='spin', move='downleft', hp=3, speed=5, level=1}

	m.encounter('gatekeeper_l', 0.0, 0, 20)
	m.encounter('gatekeeper_r', 0.0, 100, 20)
	m.encounter('gatekeeper_l', 2.0, 0, 48)
	m.encounter('gatekeeper_r', 2.0, 100, 48)
for i = 1, 6 do
	m.encounter('stalker_r', 1.0 + i * 1.0, 15, 0)
	m.encounter('stalker_l', 1.5 + i * 1.0, 85, 0)
end

-- Wave 5: Ember Risers (lower-screen sine sweepers + overhead spinners)
m.defencounter('ember_risers')
	m.enemy{'ember_sweeper_l', shoot='sin', move='horzleft', hp=2, speed=7, level=1}
	m.enemy{'ember_sweeper_r', shoot='sin', move='horzright', hp=2, speed=7, level=1}
	m.enemy{'ruin_spinner', shoot='spin', move='downstop', hp=13, speed=2, meta=1.4, level=2}

	m.encounter('ruin_spinner', 0.0, 30, 0)
	m.encounter('ruin_spinner', 0.0, 70, 0)
for i = 1, 7 do
	m.encounter('ember_sweeper_l', 0.8 + i * 0.7, 100, 115)
	m.encounter('ember_sweeper_r', 1.15 + i * 0.7, 0, 130)
end

-- Wave 6: Twin Wardens (Mid-Boss guardians using custom flower level 997)
m.defencounter('twin_wardens')
	m.enemy{'ruin_warden', shoot='flower', move='downstop', hp=60, speed=1, meta=2.2, level=997}
	m.enemy{'acolyte_l', shoot='straight', move='horzleft', hp=3, speed=5}
	m.enemy{'acolyte_r', shoot='straight', move='horzright', hp=3, speed=5}

	m.encounter('ruin_warden', 0.5, 28, 0)
	m.encounter('ruin_warden', 0.5, 72, 0)
for i = 1, 5 do
	m.encounter('acolyte_r', 3.0 + i * 3.0, 0, 65)
	m.encounter('acolyte_l', 4.5 + i * 3.0, 100, 85)
end

-- Wave 7: Labyrinth Spiral (flower anchor triangle + weaving wraiths + lancers)
m.defencounter('labyrinth_spiral')
	m.enemy{'spiral_anchor', shoot='flower', move='downstop', hp=18, speed=1, meta=3.0, level=2}
	m.enemy{'wraith_sin', shoot='spin', move='downsin', hp=6, speed=3, level=1}
	m.enemy{'wraith_cos', shoot='spin', move='downcos', hp=6, speed=3, level=1}
	m.enemy{'ruin_lancer', shoot='beam', move='down', hp=4, speed=5, level=1}

	m.encounter('spiral_anchor', 0.0, 50, 0)
	m.encounter('spiral_anchor', 1.0, 20, 0)
	m.encounter('spiral_anchor', 1.0, 80, 0)
for i = 1, 6 do
	m.encounter('wraith_sin', 2.5 + i * 1.4, 25, 0)
	m.encounter('wraith_cos', 3.2 + i * 1.4, 75, 0)
end
for i = 1, 5 do
	m.encounter('ruin_lancer', 4.0 + i * 1.8, 15 + i * 14, 0)
end

-- Wave 8: Shattered Fleet (crossing corsair blitz + dread gunners)
m.defencounter('shattered_fleet')
	m.enemy{'corsair_r', shoot='spin', move='downright', hp=3, speed=6, level=1}
	m.enemy{'corsair_l', shoot='spin', move='downleft', hp=3, speed=6, level=1}
	m.enemy{'dread_gunner', shoot='big', move='down', hp=13, speed=2, level=2}

for i = 1, 4 do
	m.encounter('corsair_r', i * 0.9, 0, 0)
	m.encounter('corsair_r', i * 0.9, 25, 0)
	m.encounter('corsair_l', i * 0.9 + 0.45, 100, 0)
	m.encounter('corsair_l', i * 0.9 + 0.45, 75, 0)
end
for i = 1, 5 do
	m.encounter('dread_gunner', 4.5 + i * 1.1, 15 + (i - 1) * 17, 0)
end

-- Wave 9: Relic Overlord Boss (custom 3-phase flower level 998 + escorts)
m.defencounter('relic_boss')
	m.enemy{'relic_overlord', png='bossman.png', shoot='flower', move='downstop', hp=420, speed=1, meta=2.2, level=998}
	m.enemy{'boss_wing_l', shoot='spin', move='horzrightstop', hp=10, speed=4, meta=0.55, level=2}
	m.enemy{'boss_wing_r', shoot='spin', move='horzleftstop', hp=10, speed=4, meta=0.55, level=2}
	m.enemy{'supply_runner', shoot='straight', move='horzright', hp=3, speed=4}

	m.encounter('relic_overlord', 2.0, 50, 0)
for i = 1, 3 do
	m.encounter('boss_wing_l', i * 9.0, 0, 28 + i * 14)
	m.encounter('boss_wing_r', i * 9.0, 100, 28 + i * 14)
	m.encounter('supply_runner', i * 9.0 + 4.5, 0, 75)
end

m.group('outer_perimeter')
m.group('derelict_crossfire')
m.group('sunken_pillars')
m.group('crushing_walls')
m.group('ember_risers')
m.group('twin_wardens')
m.group('labyrinth_spiral')
m.group('shattered_fleet')
m.group('relic_boss')

m.generate()
