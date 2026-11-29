--!strict
-- Crossroads Town: the hub in the middle of the highlands, much bigger
-- than the start village, with stone walls. A gate on each side leads to
-- one land (see Lands.luau); the Royal Gate north (to the castle, later)
-- stays closed. Safe like every village: no random fights, and you
-- restart here after losing once you've visited it.
--
-- Shops, an inn and a quest board are here for later; only the market
-- stall works so far.

local Lands = require(script.Parent.Lands)
local Props = require(script.Parent.Props)
local WorldTypes = require(script.Parent.WorldTypes)

local CENTER = Lands.HubCenter
local HALF = Lands.HubHalf -- 140 x 110 studs inside the walls

-- Offset from the town centre, so the layout is easy to move.
local function at(x: number, z: number): Vector3
	return CENTER + Vector3.new(x, 0, z)
end

local decorations: { WorldTypes.Decoration } = {}

-- Streets: the main street north-south, the cross street between the west
-- and east gates, the round plaza, and two streets to the north gates.
Props.paving(decorations, "MainStreet", at(0, 0), Vector2.new(8, HALF.Y * 2), false)
Props.paving(decorations, "CrossStreet", at(0, 15), Vector2.new(HALF.X * 2, 8), false)
Props.paving(decorations, "NorthWestStreet", at(-35, -20), Vector2.new(6, 70), false)
Props.paving(decorations, "NorthEastStreet", at(35, -20), Vector2.new(6, 70), false)
Props.paving(decorations, "Plaza", at(0, 5), Vector2.new(26, 26), true)
Props.fountain(decorations, at(0, 3))

-- South-west: two cottages.
Props.house(decorations, "TownHouse1", at(-50, 36), 12, 9, Color3.fromRGB(215, 195, 160), Color3.fromRGB(150, 60, 45), true)
Props.house(decorations, "TownHouse2", at(-26, 36), 12, 9, Color3.fromRGB(200, 205, 215), Color3.fromRGB(60, 90, 140), false)

-- South-east: the market stall and the inn.
Props.stall(decorations, at(24, 32))
Props.house(decorations, "Inn", at(50, 36), 18, 11, Color3.fromRGB(225, 185, 150), Color3.fromRGB(110, 70, 50), true)

-- North-west and north-east blocks: cottages either side of the north streets.
Props.house(decorations, "TownHouse3", at(-56, -32), 12, 9, Color3.fromRGB(230, 215, 190), Color3.fromRGB(95, 120, 70), true)
Props.house(decorations, "TownHouse4", at(-18, -32), 12, 9, Color3.fromRGB(205, 175, 150), Color3.fromRGB(140, 60, 50), false)
Props.house(decorations, "TownHouse5", at(-56, -6), 12, 9, Color3.fromRGB(200, 205, 215), Color3.fromRGB(110, 70, 50), false)
Props.house(decorations, "TownHouse6", at(18, -32), 12, 9, Color3.fromRGB(215, 195, 160), Color3.fromRGB(60, 90, 140), true)
Props.house(decorations, "TownHouse7", at(56, -32), 12, 9, Color3.fromRGB(225, 185, 150), Color3.fromRGB(150, 60, 45), false)
Props.house(decorations, "TownHouse8", at(56, -6), 12, 9, Color3.fromRGB(230, 215, 190), Color3.fromRGB(95, 120, 70), true)

-- The quest board on the plaza (quests come later).
Props.noticeBoard(decorations, at(-9, -10))

-- Lamps along the streets, trees and flowers in the corners.
for _, z in { -40, -14, 28, 46 } do
	Props.lamp(decorations, at(-5, z))
	Props.lamp(decorations, at(5, z))
end
Props.lamp(decorations, at(-30, 19.5))
Props.lamp(decorations, at(30, 19.5))
Props.tree(decorations, at(-63, 48), 5, 1)
Props.tree(decorations, at(63, 48), 5.5, 2)
Props.tree(decorations, at(-63, 25), 4.5, 3)
Props.tree(decorations, at(-12, 48), 4.5, 2)
Props.tree(decorations, at(-63, -48), 5, 2)
Props.tree(decorations, at(63, -48), 5, 3)
Props.bush(decorations, at(-40, 48))
Props.bush(decorations, at(12, 48))
Props.flowerRow(decorations, at(-56, 41.5), 9, 1)
Props.flowerRow(decorations, at(-31, 41.5), 9, 3)
Props.flowerRow(decorations, at(-61, -26.5), 9, 2)
Props.flowerRow(decorations, at(51, -26.5), 9, 4)

local village: WorldTypes.Village = {
	Name = "CrossroadsTown",
	Area = { Center = Vector2.new(CENTER.X, CENTER.Z), Size = HALF * 2 },
	Spawn = at(0, 30), -- on the main street, south of the plaza
	Decorations = decorations,
	Allies = {},
	Chests = {},
	Shops = {
		{ Position = at(24, 32), Items = { "IronSword", "Bandage" } },
	},
	Walls = {
		Height = 7,
		Gates = {
			{ Side = "South", Offset = 0, Width = 12, Label = "CROSSROADS TOWN" },
			{ Side = "West", Offset = 15, Width = 10, Label = "SUNBAKED DUNES" },
			{ Side = "East", Offset = 15, Width = 10, Label = "TANGLEWOOD" },
			{ Side = "North", Offset = -35, Width = 8, Label = "FROSTFANG PEAKS" },
			{ Side = "North", Offset = 0, Width = 10, Label = "ROYAL GATE", Closed = true },
			{ Side = "North", Offset = 35, Width = 8, Label = "GREYWIND TUNDRA" },
		},
	},
	Signs = {
		-- Above the inn's door, and on the quest board's face.
		{ Text = "INN", Position = at(50, 41.75) + Vector3.new(0, 3.5, 0), Width = 4 },
		{ Text = "QUESTS", Position = at(-9, -9.8) + Vector3.new(0, 2.2, 0), Width = 3.4 },
	},
}

return village
