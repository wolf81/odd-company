--!strict
-- What the highlands' ground is like at any spot (x, z): its height and
-- material, whether it's water, a path or a hill. The server turns this
-- into Terrain (src/server/HighlandsBuilder.luau); the world layout uses
-- it to put trees on the ground and keep them off paths; Areas uses it to
-- keep paths safe from random fights. Same answers on server and client.
--
-- How it works, per spot:
--   * How far is it from the nearest walkable area (Lands.luau)? Inside:
--     gentle ground. Outside: a hill that gets higher and steeper the
--     further out you go. Hills are steeper than characters can climb
--     (Main.server sets MaxSlopeAngle), so they work as walls.
--   * Which land's look? The nearest land, but with some noise added per
--     land, so where two lands meet the ground turns into a ragged mix of
--     both (grass breaking up into sand, snow, jungle...) instead of a
--     straight line.
--   * Paths, ponds and the camps at the end of each path are flattened.

local Lands = require(script.Parent.Lands)
local WorldTypes = require(script.Parent.WorldTypes)

local M = Enum.Material

local Highlands = {}

local SEED = 4.2
local EDGE_WOBBLE = 8 -- studs the edge of a walkable area wanders in and out
local BLEND = 30 -- roughly how wide the mixed band between two lands is
local HILL_SLOPE = 1.2 -- studs up per stud out (about 50 degrees)
local HILL_MAX = 70
local CAMP_RADIUS = 22
local FLAT_NEAR_TOWN = 20 -- studs around straight-edged places kept flat

type BiomeLook = {
	Bumps: number, -- how high the gentle bumps on walkable ground go (studs)
	Path: Enum.Material,
	-- Pick a material from a patch noise value n in [-1, 1].
	Ground: (n: number) -> Enum.Material,
	Hill: (height: number, n: number) -> Enum.Material,
}

-- How each kind of land looks. Change materials or bumpiness here.
local LOOKS: { [string]: BiomeLook } = {
	Grass = {
		Bumps = 0,
		Path = M.Ground,
		Ground = function(_n: number): Enum.Material
			return M.Grass
		end,
		Hill = function(height: number, n: number): Enum.Material
			return if height + n * 8 > 12 then M.Rock else M.Grass
		end,
	},
	Desert = {
		Bumps = 4,
		Path = M.Sandstone,
		Ground = function(n: number): Enum.Material
			return if n > 0.55 then M.Sandstone else M.Sand
		end,
		Hill = function(height: number, n: number): Enum.Material
			return if height + n * 8 > 8 then M.Sandstone else M.Sand
		end,
	},
	Jungle = {
		Bumps = 2,
		Path = M.Mud,
		Ground = function(n: number): Enum.Material
			return if n > 0.5 then M.Mud elseif n < -0.45 then M.Grass else M.LeafyGrass
		end,
		Hill = function(height: number, n: number): Enum.Material
			return if height + n * 10 > 22 then M.Rock else M.LeafyGrass
		end,
	},
	Snow = {
		Bumps = 3,
		Path = M.Ground,
		Ground = function(n: number): Enum.Material
			return if n > 0.6 then M.Glacier else M.Snow
		end,
		Hill = function(height: number, n: number): Enum.Material
			return if n > 0.2 and height < 45 then M.Rock else M.Snow
		end,
	},
	Tundra = {
		Bumps = 2,
		Path = M.Slate,
		Ground = function(n: number): Enum.Material
			return if n > 0.35 then M.Snow elseif n < -0.45 then M.LeafyGrass else M.Ground
		end,
		Hill = function(height: number, n: number): Enum.Material
			return if height + n * 10 > 40 then M.Snow elseif height + n * 6 > 10 then M.Slate else M.Ground
		end,
	},
}

local BIOMES: { WorldTypes.Biome } = { "Grass", "Desert", "Jungle", "Snow", "Tundra" }

-- Precomputed from Lands.luau ------------------------------------------------

type Box = { minX: number, minZ: number, maxX: number, maxZ: number }
type PreparedLand = { boxes: { Box }, biome: WorldTypes.Biome, straight: boolean }
type PreparedPath = { points: { number }, minX: number, minZ: number, maxX: number, maxZ: number }
type PreparedPond = { x: number, z: number, radius: number, kind: WorldTypes.PondKind }

local highlands = Lands.Highlands
local lands: { PreparedLand } = {}
local paths: { PreparedPath } = {}
local camps: { Vector2 } = {}
local ponds: { PreparedPond } = {}

for _, land in highlands.Lands do
	local boxes: { Box } = {}
	for _, rect in land.Areas do
		local h = rect.Size / 2
		table.insert(boxes, { minX = rect.Center.X - h.X, minZ = rect.Center.Y - h.Y, maxX = rect.Center.X + h.X, maxZ = rect.Center.Y + h.Y })
	end
	table.insert(lands, { boxes = boxes, biome = land.Biome, straight = land.StraightEdges == true })

	local path = land.Path
	if path then
		local points: { number } = {}
		local minX, minZ, maxX, maxZ = math.huge, math.huge, -math.huge, -math.huge
		for _, p in path do
			table.insert(points, p.X)
			table.insert(points, p.Y)
			minX, maxX = math.min(minX, p.X), math.max(maxX, p.X)
			minZ, maxZ = math.min(minZ, p.Y), math.max(maxZ, p.Y)
		end
		local margin = 50 -- paths don't affect anything further away than this
		table.insert(paths, { points = points, minX = minX - margin, minZ = minZ - margin, maxX = maxX + margin, maxZ = maxZ + margin })
	end

	local camp = Lands.camp(land)
	if camp then
		table.insert(camps, camp)
	end
	local landPonds = land.Ponds
	if landPonds then
		for _, pond in landPonds do
			table.insert(ponds, { x = pond.Center.X, z = pond.Center.Y, radius = pond.Radius, kind = pond.Kind })
		end
	end
end

local biomeSalt: { [string]: number } = {}
for i, name in BIOMES do
	biomeSalt[name] = i * 1.37 + 0.11
end

-- Helpers ------------------------------------------------------------------------

-- Smooth noise, roughly between -1 and 1. Same everywhere for the same input.
local function noise(x: number, z: number, scale: number, salt: number): number
	return math.clamp(math.noise(x / scale + salt, z / scale - salt * 1.7, SEED) * 1.8, -1, 1)
end

-- Distance to a box: negative inside, positive outside.
local function boxDistance(b: Box, x: number, z: number): number
	local dx = math.max(b.minX - x, x - b.maxX)
	local dz = math.max(b.minZ - z, z - b.maxZ)
	local ox, oz = math.max(dx, 0), math.max(dz, 0)
	return math.sqrt(ox * ox + oz * oz) + math.min(math.max(dx, dz), 0)
end

local function segmentDistance(px: number, pz: number, ax: number, az: number, bx: number, bz: number): number
	local abx, abz = bx - ax, bz - az
	local t = math.clamp(((px - ax) * abx + (pz - az) * abz) / (abx * abx + abz * abz), 0, 1)
	local dx, dz = px - (ax + abx * t), pz - (az + abz * t)
	return math.sqrt(dx * dx + dz * dz)
end

-- Distance from (x, z) to the middle of the nearest highland path.
function Highlands.pathDistance(x: number, z: number): number
	local best = math.huge
	for _, path in paths do
		if x >= path.minX and x <= path.maxX and z >= path.minZ and z <= path.maxZ then
			local p = path.points
			for i = 1, #p - 3, 2 do
				best = math.min(best, segmentDistance(x, z, p[i], p[i + 1], p[i + 2], p[i + 3]))
			end
		end
	end
	return best
end

-- True on a highland path (they're safe from random fights, like roads).
function Highlands.onPath(position: Vector3): boolean
	return Highlands.pathDistance(position.X, position.Z) <= highlands.PathWidth / 2 + 1
end

-- The sample ---------------------------------------------------------------------

export type Sample = {
	Height: number, -- ground surface (Y)
	Material: Enum.Material,
	Water: boolean, -- water on top of the ground, up to Y = 0
	Hill: number, -- <= 0: walkable ground; > 0: this far into a hill
	PathDistance: number,
	CampDistance: number,
	InPond: boolean,
}

local distanceToBiome: { [string]: number } = {}

function Highlands.sample(x: number, z: number): Sample
	for _, name in BIOMES do
		distanceToBiome[name] = math.huge
	end

	-- How far from walkable ground, and from each kind of land.
	local wobble = noise(x, z, 80, 0.31) * EDGE_WOBBLE
	local hill = math.huge
	local inStraight = false
	local toStraight = math.huge
	for _, land in lands do
		local d = math.huge
		for _, b in land.boxes do
			d = math.min(d, boxDistance(b, x, z))
		end
		hill = math.min(hill, d + (if land.straight then 0 else wobble))
		if land.straight then
			toStraight = math.min(toStraight, d)
			if d <= 0 then
				inStraight = true
			end
		end
		local outside = math.max(d, 0)
		if outside < distanceToBiome[land.biome] then
			distanceToBiome[land.biome] = outside
		end
	end

	local toPath = Highlands.pathDistance(x, z)
	hill = math.min(hill, toPath - (highlands.PathWidth / 2 + 8)) -- paths are always open

	local toCamp = math.huge
	for _, camp in camps do
		local dx, dz = x - camp.X, z - camp.Y
		toCamp = math.min(toCamp, math.sqrt(dx * dx + dz * dz))
	end
	hill = math.min(hill, toCamp - CAMP_RADIUS - 6)

	-- Which land's look: nearest, with per-land noise for ragged borders.
	-- Inside the hub and the first world it's always grass.
	local biome: string = "Grass"
	if not inStraight then
		local nearest = math.huge
		for _, name in BIOMES do
			nearest = math.min(nearest, distanceToBiome[name])
		end
		local best = math.huge
		for _, name in BIOMES do
			local d = distanceToBiome[name]
			if d <= nearest + BLEND * 2 then
				local salt = biomeSalt[name]
				local score = d + (noise(x, z, 14, salt) * 0.6 + noise(x, z, 50, salt + 0.5) * 0.4) * BLEND
				if score < best then
					best, biome = score, name
				end
			end
		end
	end

	-- Bumps: a mix of nearby lands' bumpiness, flattened near paths, camps
	-- and the hub / first world.
	local bumps, weights = 0, 0
	for _, name in BIOMES do
		local w = math.clamp(1 - distanceToBiome[name] / 50, 0, 1)
		bumps += w * LOOKS[name].Bumps
		weights += w
	end
	if weights > 0 then
		bumps /= weights
	end
	local flat = math.clamp((toPath - 6) / 20, 0, 1)
		* math.clamp((toCamp - CAMP_RADIUS) / 16, 0, 1)
		* math.clamp((toStraight - 4) / FLAT_NEAR_TOWN, 0, 1)
	local height = bumps * flat * noise(x, z, 60, 0.91)
	if hill > 0 then
		height += math.min(hill * HILL_SLOPE, HILL_MAX) + noise(x, z, 40, 0.47) * 6 * math.clamp(hill / 12, 0, 1)
	end

	-- Material.
	local look = LOOKS[biome]
	local patch = noise(x, z, 24, 0.59)
	local material: Enum.Material
	if hill > 2 + patch * 2 then
		material = look.Hill(height, patch)
	elseif toPath < highlands.PathWidth / 2 + patch * 1.2 then
		material = look.Path
	else
		material = look.Ground(patch)
	end

	-- Ponds: water sits in a dip with a sandy edge; ice is a flat patch.
	local water, inPond = false, false
	for _, pond in ponds do
		local dx, dz = x - pond.x, z - pond.z
		local d = math.sqrt(dx * dx + dz * dz)
		if d < pond.radius + 10 then
			if pond.kind == "Water" then
				if d < pond.radius then
					height = -5 - 3 * (1 - d / pond.radius)
					water, inPond = true, true
					material = M.Sand
				elseif d < pond.radius + 6 then
					height = math.min(height, -4 * (1 - (d - pond.radius) / 6))
					material = M.Sand
				end
			else
				height *= math.clamp((d - pond.radius) / 10, 0, 1)
				if d < pond.radius + noise(x, z, 8, 0.21) * 2 then
					material = if pond.kind == "Glacier" then M.Glacier else M.Ice
					inPond = true
				end
			end
		end
	end

	return {
		Height = height,
		Material = material,
		Water = water,
		Hill = hill,
		PathDistance = toPath,
		CampDistance = toCamp,
		InPond = inPond,
	}
end

return Highlands
