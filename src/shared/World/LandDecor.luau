--!strict
-- Decorations for the four lands around the hub: plants, rocks, the
-- oasis palms, and a landmark at each land's camp (where its boss will
-- wait later). Everything is placed with a fixed seed, so the lands look
-- the same every time, and only on walkable ground away from paths
-- (Highlands.sample says where that is).

local Highlands = require(script.Parent.Highlands)
local Lands = require(script.Parent.Lands)
local Props = require(script.Parent.Props)
local WorldTypes = require(script.Parent.WorldTypes)

type List = { WorldTypes.Decoration }
type Land = WorldTypes.Land

local M = Enum.Material

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- Adds one part whose CENTRE is at `center` (Y = height above the ground).
local function add(list: List, name: string, center: Vector3, size: Vector3, color: Color3, material: Enum.Material, extra: { [string]: any }?)
	local d: WorldTypes.Decoration = {
		Name = name,
		Position = center - Vector3.new(0, size.Y / 2, 0),
		Size = size,
		Color = color,
		Material = material,
	}
	if extra then
		for key, value in extra do
			(d :: any)[key] = value
		end
	end
	table.insert(list, d)
end

-- The angle (degrees, around Y) that points a part's X axis along (dx, dz).
local function yawAlong(dx: number, dz: number): number
	return math.deg(math.atan2(-dz, dx))
end

local function ground(x: number, z: number): Vector3
	return Vector3.new(x, 0, z) -- Y = 0: standing on the ground there
end

-- Plants and rocks -------------------------------------------------------------

local CACTUS = rgb(78, 138, 72)

local function cactus(list: List, at: Vector3, random: Random)
	local h = random:NextNumber(3, 5)
	add(list, "Cactus", at + Vector3.new(0, h / 2, 0), Vector3.new(1.2, h, 1.2), CACTUS, M.SmoothPlastic)
	local yaw = random:NextNumber(0, 180)
	local dir = Vector3.new(math.cos(math.rad(yaw)), 0, -math.sin(math.rad(yaw)))
	for _, side in { -1, 1 } do
		if random:NextNumber() < 0.7 then
			local y = random:NextNumber(h * 0.35, h * 0.6)
			local up = random:NextNumber(1, 2)
			add(list, "CactusArm", at + dir * side * 1.1 + Vector3.new(0, y, 0), Vector3.new(1.4, 0.8, 0.8), CACTUS, M.SmoothPlastic, { Rotation = Vector3.new(0, yaw, 0) })
			add(list, "CactusArm", at + dir * side * 1.6 + Vector3.new(0, y + up / 2 - 0.4, 0), Vector3.new(0.8, up, 0.8), CACTUS, M.SmoothPlastic)
		end
	end
end

local function palm(list: List, at: Vector3, random: Random)
	local h = random:NextNumber(6, 8)
	add(list, "PalmTrunk", at + Vector3.new(0, h / 2, 0), Vector3.new(0.9, h, 0.9), rgb(140, 105, 70), M.Wood)
	local top = at + Vector3.new(0, h, 0)
	for i = 1, 6 do
		local yaw = i * 60 + random:NextNumber(-10, 10)
		local dir = Vector3.new(math.cos(math.rad(yaw)), 0, -math.sin(math.rad(yaw)))
		add(list, "PalmLeaf", top + dir * 2.4 + Vector3.new(0, -0.5, 0), Vector3.new(5, 0.3, 1.4), rgb(70, 150, 60), M.Grass, {
			Rotation = Vector3.new(0, yaw, -20),
			CanCollide = false,
		})
	end
	add(list, "Coconut", top + Vector3.new(0.5, -0.6, 0), Vector3.one * 0.8, rgb(95, 65, 40), M.SmoothPlastic, { Shape = "Ball", CanCollide = false })
end

local JUNGLE_GREENS = { rgb(38, 105, 45), rgb(30, 90, 40), rgb(55, 125, 50) }

local function jungleTree(list: List, at: Vector3, random: Random)
	local h = random:NextNumber(6, 9)
	add(list, "JungleTrunk", at + Vector3.new(0, h / 2, 0), Vector3.new(1.4, h, 1.4), rgb(90, 62, 40), M.Wood, { Shape = "Cylinder" })
	for i = 1, 3 do
		local size = random:NextNumber(6, 8)
		local offset = Vector3.new(random:NextNumber(-2.5, 2.5), random:NextNumber(-0.5, 1.5), random:NextNumber(-2.5, 2.5))
		add(list, "JungleLeaves", at + Vector3.new(0, h, 0) + offset, Vector3.one * size, JUNGLE_GREENS[i], M.Grass, { Shape = "Ball", CanCollide = false })
	end
	for _ = 1, random:NextInteger(1, 2) do
		local length = random:NextNumber(2.5, 4)
		local spot = at + Vector3.new(random:NextNumber(-2.5, 2.5), h - 2.5 - length / 2, random:NextNumber(-2.5, 2.5))
		add(list, "Vine", spot, Vector3.new(0.2, length, 0.2), rgb(60, 120, 45), M.Grass, { CanCollide = false })
	end
end

local function snowyPine(list: List, at: Vector3, random: Random)
	local size = random:NextNumber(5, 8)
	Props.pine(list, at, size)
	-- A snow cap on the top ball (Props.pine's top ball sits at 2 + 0.9 * size).
	add(list, "PineSnow", at + Vector3.new(0, 2 + 0.9 * size + size * 0.25, 0), Vector3.new(size * 0.45, size * 0.3, size * 0.45), rgb(245, 248, 252), M.Snow, {
		Shape = "Ball",
		CanCollide = false,
	})
end

local function snowman(list: List, at: Vector3, _random: Random)
	local white = rgb(245, 248, 252)
	add(list, "SnowmanBottom", at + Vector3.new(0, 1.1, 0), Vector3.one * 2.4, white, M.Snow, { Shape = "Ball" })
	add(list, "SnowmanMiddle", at + Vector3.new(0, 2.9, 0), Vector3.one * 1.8, white, M.Snow, { Shape = "Ball" })
	add(list, "SnowmanHead", at + Vector3.new(0, 4.2, 0), Vector3.one * 1.3, white, M.Snow, { Shape = "Ball" })
	add(list, "SnowmanNose", at + Vector3.new(0, 4.2, 0.8), Vector3.new(0.25, 0.25, 0.7), rgb(240, 130, 40), M.SmoothPlastic, { CanCollide = false })
	for _, side in { -1, 1 } do
		add(list, "SnowmanEye", at + Vector3.new(side * 0.28, 4.45, 0.58), Vector3.one * 0.2, rgb(20, 20, 24), M.SmoothPlastic, { Shape = "Ball", CanCollide = false })
	end
end

local function crystals(list: List, at: Vector3, random: Random)
	for _ = 1, random:NextInteger(2, 4) do
		local h = random:NextNumber(2.5, 5)
		local spot = at + Vector3.new(random:NextNumber(-1.2, 1.2), h * 0.4, random:NextNumber(-1.2, 1.2))
		add(list, "Crystal", spot, Vector3.new(0.8, h, 0.8), rgb(140, 215, 245), M.Glass, {
			Rotation = Vector3.new(random:NextNumber(-20, 20), random:NextNumber(0, 180), random:NextNumber(-20, 20)),
			Transparency = 0.25,
		})
	end
end

local function deadTree(list: List, at: Vector3, random: Random)
	local color = rgb(110, 98, 88)
	local h = random:NextNumber(4, 6)
	add(list, "DeadTrunk", at + Vector3.new(0, h / 2, 0), Vector3.new(0.8, h, 0.8), color, M.Wood)
	for i = 1, random:NextInteger(2, 3) do
		local length = random:NextNumber(1.8, 2.8)
		local tilt = random:NextNumber(35, 55)
		local yaw = random:NextNumber(0, 360)
		local t, y = math.rad(tilt), math.rad(yaw)
		-- The branch's own Y axis after the tilt and turn: it grows that way.
		local axis = Vector3.new(-math.sin(t) * math.cos(y), math.cos(t), math.sin(t) * math.sin(y))
		local start = at + Vector3.new(0, h * (0.5 + i * 0.13), 0)
		add(list, "Branch", start + axis * length / 2, Vector3.new(0.4, length, 0.4), color, M.Wood, {
			Rotation = Vector3.new(0, yaw, tilt),
			CanCollide = false,
		})
	end
end

local function shrub(list: List, at: Vector3, random: Random)
	local size = random:NextNumber(1.4, 2.2)
	add(list, "Shrub", at + Vector3.new(0, size * 0.35, 0), Vector3.one * size, rgb(120, 115, 70), M.Grass, { Shape = "Ball", CanCollide = false })
end

local function rockOf(color: Color3, material: Enum.Material)
	return function(list: List, at: Vector3, random: Random)
		local size = Vector3.new(random:NextNumber(2, 4), random:NextNumber(1.2, 2.4), random:NextNumber(2, 3.5))
		add(list, "Rock", at + Vector3.new(0, size.Y * 0.35, 0), size, color, material, {
			Rotation = Vector3.new(random:NextNumber(-12, 12), random:NextNumber(0, 180), random:NextNumber(-12, 12)),
		})
	end
end

-- Landmarks at each camp ------------------------------------------------------------

-- True if angle `a` (radians, around the camp) points where the path comes
-- in, so rings of pillars and stones leave a gap for it.
local function facesPath(a: number, incoming: number): boolean
	return math.abs((a - incoming + math.pi) % (2 * math.pi) - math.pi) < 0.55
end

-- Sandstone ruins: a ring of pillars, some broken, lintels across the tall ones.
local function desertRuins(list: List, camp: Vector2, incoming: number)
	local stone = rgb(214, 178, 120)
	local n, r = 10, 15
	local tall: { [number]: Vector3 } = {}
	for i = 1, n do
		local a = i / n * 2 * math.pi
		if not facesPath(a, incoming) then
			local spot = ground(camp.X + math.cos(a) * r, camp.Y + math.sin(a) * r)
			local h = if i % 4 == 0 then 3 else 8
			add(list, "RuinPillar", spot + Vector3.new(0, h / 2, 0), Vector3.new(2, h, 2), stone, M.Sandstone)
			if h == 8 then
				tall[i] = spot
			end
		end
	end
	for i = 1, n do
		local j = i % n + 1
		local p1, p2 = tall[i], tall[j]
		if p1 and p2 then
			local mid = (p1 + p2) / 2
			add(list, "RuinLintel", mid + Vector3.new(0, 8.5, 0), Vector3.new((p2 - p1).Magnitude + 2, 1, 2.2), stone, M.Sandstone, {
				Rotation = Vector3.new(0, yawAlong(p2.X - p1.X, p2.Z - p1.Z), 0),
			})
		end
	end
end

-- A stepped, mossy temple north of the camp.
local function jungleTemple(list: List, camp: Vector2, _incoming: number)
	local stone = { rgb(112, 122, 104), rgb(100, 112, 94), rgb(88, 102, 84) }
	local base = ground(camp.X, camp.Y - 16)
	for i, width in { 18, 13, 8 } do
		add(list, "TempleStep", base + Vector3.new(0, (i - 0.5) * 2.5, 0), Vector3.new(width, 2.5, width), stone[i], M.Slate)
	end
	for _, x in { -7, 7 } do
		local spot = ground(camp.X + x, camp.Y + 7)
		add(list, "TempleStatue", spot + Vector3.new(0, 2, 0), Vector3.new(1.8, 4, 1.8), stone[1], M.Slate)
		add(list, "TempleMoss", spot + Vector3.new(0, 4.3, 0), Vector3.one * 2, rgb(60, 120, 50), M.Grass, { Shape = "Ball" })
	end
end

-- A broken wizard's tower north of the camp, ice crystals around it.
local function wizardTower(list: List, camp: Vector2, incoming: number, random: Random)
	local stone = rgb(150, 160, 175)
	local base = ground(camp.X, camp.Y - 12)
	add(list, "TowerBase", base + Vector3.new(0, 4, 0), Vector3.new(10, 8, 10), stone, M.Slate, { Shape = "Cylinder" })
	add(list, "TowerUpper", base + Vector3.new(0, 10.5, 0), Vector3.new(7, 5, 7), stone, M.Slate, { Shape = "Cylinder" })
	add(list, "TowerRubble", base + Vector3.new(2, 13.5, 0), Vector3.new(3, 2.5, 2.5), stone, M.Slate, { Rotation = Vector3.new(0, 25, 18) })
	for i = 1, 6 do
		local a = i / 6 * 2 * math.pi
		if not facesPath(a, incoming) then
			crystals(list, ground(camp.X + math.cos(a) * 18, camp.Y + math.sin(a) * 18), random)
		end
	end
end

-- A ring of standing stones around a flat altar.
local function standingStones(list: List, camp: Vector2, incoming: number, random: Random)
	local stone = rgb(120, 122, 126)
	local n, r = 9, 14
	for i = 1, n do
		local a = i / n * 2 * math.pi
		if not facesPath(a, incoming) then
			local h = random:NextNumber(5, 7)
			local spot = ground(camp.X + math.cos(a) * r, camp.Y + math.sin(a) * r)
			add(list, "StandingStone", spot + Vector3.new(0, h / 2 - 0.5, 0), Vector3.new(1.4, h, 2.4), stone, M.Slate, {
				Rotation = Vector3.new(0, -math.deg(a), random:NextNumber(-4, 4)),
			})
		end
	end
	add(list, "Altar", ground(camp.X, camp.Y) + Vector3.new(0, 0.5, 0), Vector3.new(5, 1, 3), stone, M.Slate)
end

-- Placing ------------------------------------------------------------------------

type Maker = (list: List, at: Vector3, random: Random) -> ()

-- Puts up to `count` things made by `make` on walkable ground in the land's
-- main area (its last Area). `spread` lets them climb onto the foot of the
-- hills around it; `minPath` keeps them that far from the path.
local function scatter(list: List, land: Land, count: number, random: Random, make: Maker, minPath: number, spread: number?)
	local rect = land.Areas[#land.Areas]
	local grow = spread or 0
	local half = rect.Size / 2 + Vector2.one * grow
	local placed, tries = 0, 0
	while placed < count and tries < count * 30 do
		tries += 1
		local x = rect.Center.X + random:NextNumber(-half.X, half.X)
		local z = rect.Center.Y + random:NextNumber(-half.Y, half.Y)
		local s = Highlands.sample(x, z)
		local onGround = if grow > 0 then s.Hill < grow * 0.4 else s.Hill < -3
		if onGround and not s.InPond and not s.Water and s.PathDistance > minPath and s.CampDistance > 30 then
			make(list, ground(x, z), random)
			placed += 1
		end
	end
end

-- Things in a ring around each of the land's ponds.
local function aroundPonds(list: List, land: Land, count: number, random: Random, make: Maker)
	for _, pond in land.Ponds or ({} :: { WorldTypes.Pond }) do
		for i = 1, count do
			local a = i / count * 2 * math.pi + random:NextNumber(-0.2, 0.2)
			local r = pond.Radius + random:NextNumber(7, 11)
			make(list, ground(pond.Center.X + math.cos(a) * r, pond.Center.Y + math.sin(a) * r), random)
		end
	end
end

-- The angle (radians, around the camp) the land's path arrives from.
local function incoming(land: Land): number
	local path = land.Path :: { Vector2 }
	local last, before = path[#path], path[#path - 1]
	return math.atan2(before.Y - last.Y, before.X - last.X)
end

local decorations: List = {}
local random = Random.new(2027)

do
	local land = Lands.get("Pass")
	scatter(decorations, land, 24, random, function(list, at, r)
		Props.pine(list, at, r:NextNumber(5, 8))
	end, 10, 14)
end

do
	local land = Lands.get("Desert")
	scatter(decorations, land, 45, random, cactus, 8)
	scatter(decorations, land, 20, random, rockOf(rgb(205, 170, 115), M.Sandstone), 8)
	aroundPonds(decorations, land, 6, random, palm)
	desertRuins(decorations, Lands.camp(land) :: Vector2, incoming(land))
end

do
	local land = Lands.get("Jungle")
	scatter(decorations, land, 90, random, jungleTree, 9, 30)
	scatter(decorations, land, 60, random, function(list, at, _r)
		Props.bush(list, at)
	end, 6)
	scatter(decorations, land, 25, random, function(list, at, r)
		Props.flowerRow(list, at, r:NextInteger(3, 6), r:NextInteger(1, 5))
	end, 6)
	jungleTemple(decorations, Lands.camp(land) :: Vector2, incoming(land))
end

do
	local land = Lands.get("Snow")
	scatter(decorations, land, 80, random, snowyPine, 8, 30)
	scatter(decorations, land, 12, random, crystals, 8)
	scatter(decorations, land, 5, random, snowman, 8)
	scatter(decorations, land, 15, random, rockOf(rgb(130, 136, 145), M.Slate), 8)
	wizardTower(decorations, Lands.camp(land) :: Vector2, incoming(land), random)
end

do
	local land = Lands.get("Tundra")
	scatter(decorations, land, 35, random, deadTree, 8, 15)
	scatter(decorations, land, 40, random, rockOf(rgb(115, 118, 122), M.Slate), 8)
	scatter(decorations, land, 50, random, shrub, 6)
	standingStones(decorations, Lands.camp(land) :: Vector2, incoming(land), random)
end

return decorations
