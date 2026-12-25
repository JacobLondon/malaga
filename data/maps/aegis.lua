local m = require('maps/mg')

m.header('Dark')

-- Wave 1: Shadow Scout (introduce horizontal X-tracking pursuers)
m.defencounter('shadow_scout')
	m.enemy{'tracker_scout', shoot='straight', move='downstoptrack', hp=10, speed=3, meta=0.75}
	m.enemy{'tracker_hunter', shoot='straight', move='downstoptrack', hp=12, speed=5, meta=0.6}
	m.enemy{'flank_grunt', shoot='straight', move='down', hp=4, speed=3}

	m.encounter('tracker_scout', 0.0, 50, 0)
	m.encounter('flank_grunt', 1.2, 20, 0)
	m.encounter('flank_grunt', 1.2, 80, 0)
	m.encounter('flank_grunt', 2.4, 35, 0)
	m.encounter('flank_grunt', 2.4, 65, 0)
	m.encounter('tracker_hunter', 3.5, 50, 0)
	m.encounter('flank_grunt', 4.5, 15, 0)
	m.encounter('flank_grunt', 4.5, 85, 0)
	m.encounter('flank_grunt', 5.5, 45, 0)
	m.encounter('flank_grunt', 5.5, 55, 0)

-- Wave 2: First Shield (tracking riot shield blocking flower batteries behind it)
m.defencounter('first_shield')
	m.enemy{'riot_shield', shoot='straight', move='downstoptrack', hp=28, speed=4, meta=0.8}
	m.enemy{'back_flower', shoot='flower', move='downstop', hp=16, speed=2, meta=0.7, level=2}
	m.enemy{'drop_courier_l', shoot='straight', move='horzleft', hp=4, speed=5}
	m.enemy{'drop_courier_r', shoot='straight', move='horzright', hp=4, speed=5}

	m.encounter('riot_shield', 0.0, 50, 0)
	m.encounter('back_flower', 0.2, 50, 0)
	m.encounter('drop_courier_r', 2.5, 0, 70)
	m.encounter('drop_courier_l', 4.0, 100, 85)
	m.encounter('riot_shield', 5.5, 50, 0)
	m.encounter('back_flower', 5.7, 28, 0)
	m.encounter('back_flower', 5.7, 72, 0)
	m.encounter('drop_courier_r', 7.5, 0, 75)
	m.encounter('drop_courier_l', 9.0, 100, 90)

-- Wave 3: Twin Interceptors (left/right X-tracking laser brackets + sweepers)
m.defencounter('twin_interceptors')
	m.enemy{'beam_wing_l', shoot='beam', move='downstoptrack_l', hp=16, speed=3, meta=0.8, level=1}
	m.enemy{'beam_wing_r', shoot='beam', move='downstoptrack_r', hp=16, speed=3, meta=0.8, level=1}
	m.enemy{'side_raider_l', shoot='straight', move='horzleft', hp=5, speed=5}
	m.enemy{'side_raider_r', shoot='straight', move='horzright', hp=5, speed=5}

	m.encounter('beam_wing_l', 0.0, 30, 0)
	m.encounter('beam_wing_r', 0.0, 70, 0)
for i = 1, 6 do
	m.encounter('side_raider_r', 1.2 + i * 1.1, 0, 45 + (i % 3) * 18)
	m.encounter('side_raider_l', 1.7 + i * 1.1, 100, 55 + (i % 3) * 18)
end

-- Wave 4: Phalanx Wall (3-unit interlocking tracking wall shielding heavy artillery)
m.defencounter('phalanx_wall')
	m.enemy{'shield_left', shoot='straight', move='downstoptrack_l', hp=24, speed=3, meta=1.15}
	m.enemy{'shield_mid', shoot='straight', move='downstoptrack', hp=28, speed=3, meta=1.15}
	m.enemy{'shield_right', shoot='straight', move='downstoptrack_r', hp=24, speed=3, meta=1.15}
	m.enemy{'artillery_big', shoot='big', move='downstop', hp=20, speed=2, meta=0.7, level=2}
	m.enemy{'flank_runner_r', shoot='straight', move='horzright', hp=4, speed=5}
	m.enemy{'flank_runner_l', shoot='straight', move='horzleft', hp=4, speed=5}

	m.encounter('shield_left', 0.0, 35, 0)
	m.encounter('shield_mid', 0.0, 50, 0)
	m.encounter('shield_right', 0.0, 65, 0)
	m.encounter('artillery_big', 0.4, 22, 0)
	m.encounter('artillery_big', 0.4, 50, 0)
	m.encounter('artillery_big', 0.4, 78, 0)
for i = 1, 3 do
	m.encounter('flank_runner_r', 2.0 + i * 2.5, 0, 75)
	m.encounter('flank_runner_l', 3.2 + i * 2.5, 100, 90)
end

-- Wave 5: Bait and Strike (fast mirror blockers guarding high-level spinners)
m.defencounter('bait_and_strike')
	m.enemy{'mirror_guard', shoot='straight', move='downstoptrack', hp=22, speed=6, meta=0.55}
	m.enemy{'core_spinner', shoot='spin', move='downstop', hp=24, speed=2, meta=0.75, level=3}
	m.enemy{'corsair_dr', shoot='straight', move='downright', hp=4, speed=5}
	m.enemy{'corsair_dl', shoot='straight', move='downleft', hp=4, speed=5}

	m.encounter('mirror_guard', 0.0, 50, 0)
	m.encounter('core_spinner', 0.3, 30, 0)
	m.encounter('core_spinner', 0.3, 70, 0)
	m.encounter('mirror_guard', 6.0, 50, 0)
for i = 1, 6 do
	m.encounter('corsair_dr', 1.2 + i * 1.2, 5, 0)
	m.encounter('corsair_dl', 1.8 + i * 1.2, 95, 0)
end

-- Wave 6: Double Barrier (two-tier moving shield wall in front of beam batteries)
m.defencounter('double_barrier')
	m.enemy{'vanguard_blocker', shoot='big', move='downstoptrack', hp=34, speed=3, meta=1.35, level=0}
	m.enemy{'mid_shield_l', shoot='straight', move='downstoptrack_l', hp=24, speed=4, meta=0.7}
	m.enemy{'mid_shield_r', shoot='straight', move='downstoptrack_r', hp=24, speed=4, meta=0.7}
	m.enemy{'laser_battery', shoot='beam', move='downstop', hp=18, speed=2, meta=0.7, level=2}

	m.encounter('vanguard_blocker', 0.0, 50, 0)
	m.encounter('mid_shield_l', 0.1, 35, 0)
	m.encounter('mid_shield_r', 0.1, 65, 0)
	m.encounter('laser_battery', 0.5, 20, 0)
	m.encounter('laser_battery', 0.5, 50, 0)
	m.encounter('laser_battery', 0.5, 80, 0)
for i = 1, 4 do
	m.encounter('drop_courier_r', 2.5 + i * 2.5, 0, 82)
	m.encounter('drop_courier_l', 3.7 + i * 2.5, 100, 96)
end

-- Wave 7: Crossfire Escort (fast flanking shields + upward sine sweepers below)
m.defencounter('crossfire_escort')
	m.enemy{'fast_shield_l', shoot='straight', move='downstoptrack_l', hp=22, speed=5, meta=0.65}
	m.enemy{'fast_shield_r', shoot='straight', move='downstoptrack_r', hp=22, speed=5, meta=0.65}
	m.enemy{'turret_flower', shoot='flower', move='downstop', hp=24, speed=2, meta=0.75, level=2}
	m.enemy{'under_sin_l', shoot='sin', move='horzleft', hp=3, speed=7, level=1}
	m.enemy{'under_sin_r', shoot='sin', move='horzright', hp=3, speed=7, level=1}

	m.encounter('fast_shield_l', 0.0, 35, 0)
	m.encounter('fast_shield_r', 0.0, 65, 0)
	m.encounter('turret_flower', 0.3, 32, 0)
	m.encounter('turret_flower', 0.3, 68, 0)
for i = 1, 7 do
	m.encounter('under_sin_l', 1.0 + i * 0.9, 100, 118)
	m.encounter('under_sin_r', 1.45 + i * 0.9, 0, 132)
end

-- Wave 8: Iron Curtain (reinforced phalanx shielding twin Warden-class heavy guns)
m.defencounter('iron_curtain')
	m.enemy{'heavy_shield_l', shoot='straight', move='downstoptrack_l', hp=32, speed=4, meta=0.88}
	m.enemy{'heavy_shield_m', shoot='straight', move='downstoptrack', hp=36, speed=4, meta=0.88}
	m.enemy{'heavy_shield_r', shoot='straight', move='downstoptrack_r', hp=32, speed=4, meta=0.88}
	m.enemy{'fortress_gun', shoot='flower', move='downstop', hp=55, speed=2, meta=0.7, level=997}

	m.encounter('heavy_shield_l', 0.0, 35, 0)
	m.encounter('heavy_shield_m', 0.0, 50, 0)
	m.encounter('heavy_shield_r', 0.0, 65, 0)
	m.encounter('fortress_gun', 0.4, 30, 0)
	m.encounter('fortress_gun', 0.4, 70, 0)
	m.encounter('mirror_guard', 9.0, 50, 0)
for i = 1, 5 do
	m.encounter('drop_courier_r', 2.0 + i * 2.4, 0, 80)
	m.encounter('drop_courier_l', 3.2 + i * 2.4, 100, 95)
end

-- Wave 9: Aegis Boss (custom flower level 996 guarded by waves of tracking shields)
m.defencounter('aegis_boss')
	m.enemy{'aegis_core', png='bossman.png', shoot='flower', move='downstop', hp=380, speed=1, meta=1.5, level=996}
	m.enemy{'aegis_shield_l', shoot='straight', move='downstoptrack_l', hp=26, speed=4, meta=1.15}
	m.enemy{'aegis_shield_m', shoot='straight', move='downstoptrack', hp=30, speed=4, meta=1.15}
	m.enemy{'aegis_shield_r', shoot='straight', move='downstoptrack_r', hp=26, speed=4, meta=1.15}

	m.encounter('aegis_shield_l', 1.5, 35, 0)
	m.encounter('aegis_shield_m', 1.5, 50, 0)
	m.encounter('aegis_shield_r', 1.5, 65, 0)
	m.encounter('aegis_core', 2.0, 50, 0)
for i = 1, 2 do
	m.encounter('aegis_shield_l', 2.0 + i * 11.0, 35, 0)
	m.encounter('aegis_shield_m', 2.0 + i * 11.0, 50, 0)
	m.encounter('aegis_shield_r', 2.0 + i * 11.0, 65, 0)
end
for i = 1, 4 do
	m.encounter('drop_courier_r', 4.0 + i * 5.5, 0, 90)
end

m.group('shadow_scout')
m.group('first_shield')
m.group('twin_interceptors')
m.group('phalanx_wall')
m.group('bait_and_strike')
m.group('double_barrier')
m.group('crossfire_escort')
m.group('iron_curtain')
m.group('aegis_boss')

m.generate()
