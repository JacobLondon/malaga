--[[
How to:
1. DefineEncounter, then define Enemy's and define Encounter's
2. Define Group's where each group name is a DefineEncounter name

Note:
An DefineEncounter can have at most 32 Encounters. Subject to change.

Atmospheres (header):
- Default
- Asteroid
- Dark
- Sunspot
- Flyby
- PlanetField
- Ruins

Enemy Moves:
- down
- downleft
- downright
- downsin
- downcos
- downstop,
- horzright
- horzleft
- horzrightstop
- horzleftstop
- track
- downstoptrack
- downstoptrack_l
- downstoptrack_r

Bullet Types:
- none (used by floating debris)
- straight
- left
- right
- spin
- flower
- sin
- sin_wide
- big
- beam
--]]

local M = {}

local header = {}
local enemies = {}
local encounters = {}
local groups = {}

function reset()
	header = {}
	enemies = {'$enemies'}
	encounters = {'$encounters'}
	groups = {'$sets'}
end

-- only once at top per file, so reset is ok
function M.header(atmosphere)
	reset()
	table.insert(header,'**')
	table.insert(header, string.format("%s %s", "atmosphere", atmosphere))
	table.insert(header, '**')
end

local enemy_default_args = {
	name=nil,
	shoot='straight',
	move='down',
	hp=5,
	speed=1,
	meta=0,
	level=0,
	png=nil,
	debris=false,
	width=nil,
	height=nil,
}
function M.enemy(t)
	setmetatable(t, {__index=enemy_default_args})
	local name = t[1]
	local shoot = 'bullet_enemy_' .. (t[2] or t.shoot)
	local move = t[3] or t.move
	local hp = t[4] or t.hp
	local speed = t[5] or t.speed
	local meta = t[6] or t.meta
	local level = t[7] or t.level
	local png = t[8] or t.png
	local extras = ""
	if png then
		extras = extras .. string.format("\npng %s", png)
	end
	if t.debris then
		extras = extras .. "\ndebris 1"
	end
	if t.width then
		extras = extras .. string.format("\nwidth %d", t.width)
	end
	if t.height then
		extras = extras .. string.format("\nheight %d", t.height)
	end
	local s = string.format([[
(
name %s
shoot %s
move %s
hp %d
speed %d
meta %f
level %d%s
)]], name, shoot, move, hp, speed, meta, level, extras)
	table.insert(enemies, s)
end

local debris_default_args = {
	name=nil,
	shoot='none',
	move='down',
	hp=0, -- 0 = indestructible (infinite HP); >0 = heavy damage sponge
	speed=2,
	meta=0,
	level=0,
	png='asteroid9.png',
	debris=true,
	width=115,
	height=95,
}
function M.debris(t)
	for k, v in pairs(debris_default_args) do
		if t[k] == nil then
			t[k] = v
		end
	end
	t.debris = true
	M.enemy(t)
end

function M.defencounter(name)
	table.insert(encounters, string.format('[%s]', name))
end

function M.encounter(name, time, x, y)
	local s = string.format([[
(
name %s
time %f
x %d
y %d
)]], name, time, x, y)
	table.insert(encounters, s)
end

function M.group(name)
	table.insert(groups, name)
end

function M.generate()
	local all = {header, enemies, encounters, groups}
	for i, t in ipairs(all) do
		for j, v in ipairs(t) do
			print(v)
		end
	end
end

return M
