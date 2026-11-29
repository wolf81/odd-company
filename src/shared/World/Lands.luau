--!strict
-- The highlands north of the first world: a pass through the north
-- cliffs, the hub town (Crossroads Town) and four lands around it. Bosses
-- come later; each land's path ends at an empty camp for one. See
-- design/story.md for who lives where.
--
--                 (castle, later)
--   FROSTFANG PEAKS      |      GREYWIND TUNDRA
--          \        Royal Gate        /
--           +-------- HUB ----------+
--   SUNBAKED DUNES -- (town) -- TANGLEWOOD
--                       |
--                     pass
--            ======= north cliffs =======
--                  first world (forest)
--
-- Every land is a list of Areas you can walk in. Between them the ground
-- rises into hills too steep to climb, so the only way from one land to
-- another is through the hub. Keep about 80 studs between different
-- lands' areas. North is -Z.

local WorldTypes = require(script.Parent.WorldTypes)

local V = Vector2.new

-- A Rect from its west/north/east/south edges, easier to read here.
local function box(x1: number, z1: number, x2: number, z2: number): WorldTypes.Rect
	return { Center = V((x1 + x2) / 2, (z1 + z2) / 2), Size = V(x2 - x1, z2 - z1) }
end

local function pond(x: number, z: number, radius: number, kind: WorldTypes.PondKind): WorldTypes.Pond
	return { Center = V(x, z), Radius = radius, Kind = kind }
end

local Lands = {}

-- The hub town: its middle and half its size (also used by Hub.luau).
Lands.HubCenter = Vector3.new(0, 0, -400)
Lands.HubHalf = Vector2.new(70, 55)

-- Where the road leaves the first world through the north cliffs.
Lands.PassX = 0

local hub = Lands.HubCenter
local half = Lands.HubHalf

local highlands: WorldTypes.Highlands = {
	Bounds = { MinX = -560, MinZ = -1000, MaxX = 560, MaxZ = -244 },
	PathWidth = 8,
	Lands = {
		-- The first world (built by WorldBuilder itself): only here so the
		-- highlands blend into its grass and leave it alone.
		{ Key = "Lowlands", Biome = "Grass", Areas = { box(-160, -200, 160, 200) }, StraightEdges = true },
		{
			Key = "Pass",
			Biome = "Grass",
			Areas = { box(-14, hub.Z + half.Y - 5, 14, -196) },
			Path = { V(Lands.PassX, -196), V(Lands.PassX, hub.Z + half.Y - 2) },
			Pool = {
				{ Enemies = { "Builderman" }, Weight = 1 },
				{ Enemies = { "BaconGirl" }, Weight = 1 },
			},
		},
		{
			Key = "Hub",
			Biome = "Grass",
			Areas = { box(hub.X - half.X, hub.Z - half.Y, hub.X + half.X, hub.Z + half.Y) },
			StraightEdges = true,
		},
		{
			Key = "Desert",
			Name = "SUNBAKED DUNES",
			Biome = "Desert",
			Boss = "Royal Chef",
			Areas = { box(-170, -405, -68, -365), box(-470, -540, -160, -290) },
			Path = { V(-72, -385), V(-170, -385), V(-250, -350), V(-340, -430), V(-420, -390) },
			Ponds = { pond(-300, -500, 18, "Water") }, -- the oasis
			Pool = {
				{ Enemies = { "BaconGirl" }, Weight = 3 },
				{ Enemies = { "Builderman" }, Weight = 1 },
				{ Enemies = { "BaconGirl", "BaconGirl" }, Weight = 1 },
			},
		},
		{
			Key = "Jungle",
			Name = "TANGLEWOOD",
			Biome = "Jungle",
			Boss = "Royal Jester",
			Areas = { box(68, -405, 170, -365), box(160, -540, 470, -290) },
			Path = { V(72, -385), V(170, -385), V(250, -420), V(340, -350), V(420, -390) },
			Ponds = { pond(300, -500, 15, "Water") },
			Pool = {
				{ Enemies = { "Builderman" }, Weight = 3 },
				{ Enemies = { "BaconGirl" }, Weight = 1 },
				{ Enemies = { "Builderman", "BaconGirl" }, Weight = 1 },
			},
		},
		{
			Key = "Snow",
			Name = "FROSTFANG PEAKS",
			Biome = "Snow",
			Boss = "Royal Wizard",
			Areas = { box(-50, -639, -20, -453), box(-420, -920, -45, -630) },
			Path = { V(-35, -457), V(-35, -640), V(-140, -720), V(-260, -790), V(-350, -860) },
			Ponds = { pond(-300, -690, 28, "Glacier") }, -- frozen lake
			Pool = {
				{ Enemies = { "Builderman", "BaconGirl" }, Weight = 2 },
				{ Enemies = { "BaconGirl", "BaconGirl" }, Weight = 1 },
				{ Enemies = { "Builderman" }, Weight = 1 },
			},
		},
		{
			Key = "Tundra",
			Name = "GREYWIND TUNDRA",
			Biome = "Tundra",
			Boss = "Royal Knight",
			Areas = { box(20, -639, 50, -453), box(45, -920, 420, -630) },
			Path = { V(35, -457), V(35, -640), V(140, -720), V(260, -790), V(350, -860) },
			Ponds = { pond(300, -690, 22, "Ice") },
			Pool = {
				{ Enemies = { "Builderman", "Builderman" }, Weight = 2 },
				{ Enemies = { "Builderman", "BaconGirl" }, Weight = 1 },
				{ Enemies = { "Builderman" }, Weight = 1 },
			},
		},
	},
}

Lands.Highlands = highlands

-- The land with this Key.
function Lands.get(key: string): WorldTypes.Land
	for _, land in highlands.Lands do
		if land.Key == key then
			return land
		end
	end
	error(`[Lands] no land "{key}"`)
end

-- Where a land's boss will wait: the last point of its path.
function Lands.camp(land: WorldTypes.Land): Vector2?
	local path = land.Path
	return if land.Boss and path then path[#path] else nil
end

return Lands
