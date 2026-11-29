--!strict
-- Builds the highlands north of the first world (src/shared/World/Lands.luau):
--   * the terrain, one 4x4-stud column at a time from Highlands.sample,
--     written in chunks with Terrain:WriteVoxels (much faster than one
--     FillBlock per column);
--   * a signpost at the start of each land, and an invisible marker at
--     each camp where the land's boss will stand later.
-- The hub town and the decorations are built by WorldBuilder like the
-- other villages.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ground = require(ReplicatedStorage.Modules.World.Ground)
local Highlands = require(ReplicatedStorage.Modules.World.Highlands)
local Lands = require(ReplicatedStorage.Modules.World.Lands)
local Props = require(ReplicatedStorage.Modules.World.Props)
local WorldTypes = require(ReplicatedStorage.Modules.World.WorldTypes)

local HighlandsBuilder = {}

local VOXEL = 4
local Y_MIN, Y_MAX = -12, 84 -- rows of voxels written (multiples of 4)
local CHUNK = 32 -- columns per chunk side

-- Writes the highlands' terrain. Yields now and then so the server keeps
-- running while it works.
function HighlandsBuilder.buildTerrain(highlands: WorldTypes.Highlands)
	local terrain = workspace.Terrain
	local bounds = highlands.Bounds
	local rows = (Y_MAX - Y_MIN) // VOXEL
	local started = os.clock()
	local lastYield = os.clock()

	for cx = bounds.MinX, bounds.MaxX - 1, CHUNK * VOXEL do
		for cz = bounds.MinZ, bounds.MaxZ - 1, CHUNK * VOXEL do
			local nx = math.min(CHUNK, (bounds.MaxX - cx) // VOXEL)
			local nz = math.min(CHUNK, (bounds.MaxZ - cz) // VOXEL)
			-- WriteVoxels wants [x][y][z] arrays of materials and how full
			-- each voxel is (0 = air, 1 = solid).
			local materials: { { { Enum.Material } } } = table.create(nx)
			local occupancy: { { { number } } } = table.create(nx)

			for i = 1, nx do
				local columnMaterials: { { Enum.Material } } = table.create(rows)
				local columnFill: { { number } } = table.create(rows)
				for j = 1, rows do
					columnMaterials[j] = table.create(nz, Enum.Material.Air)
					columnFill[j] = table.create(nz, 0)
				end
				materials[i], occupancy[i] = columnMaterials, columnFill

				local x = cx + (i - 0.5) * VOXEL
				for k = 1, nz do
					local s = Highlands.sample(x, cz + (k - 0.5) * VOXEL)
					local top = s.Height
					for j = 1, rows do
						local bottom = Y_MIN + (j - 1) * VOXEL
						if bottom + VOXEL <= top then
							columnMaterials[j][k], columnFill[j][k] = s.Material, 1
						elseif bottom < top then
							-- The top voxel is partly full, for a smooth surface.
							columnMaterials[j][k], columnFill[j][k] = s.Material, math.max((top - bottom) / VOXEL, 0.05)
						elseif s.Water and bottom < 0 then
							columnMaterials[j][k], columnFill[j][k] = Enum.Material.Water, 1
						else
							break
						end
					end
				end
			end

			local region = Region3.new(Vector3.new(cx, Y_MIN, cz), Vector3.new(cx + nx * VOXEL, Y_MAX, cz + nz * VOXEL))
			terrain:WriteVoxels(region, VOXEL, materials, occupancy)

			if os.clock() - lastYield > 0.1 then
				task.wait()
				lastYield = os.clock()
			end
		end
	end
	-- Fresh terrain can't be hit by rays straight away (see Ground.luau).
	-- The last chunk written is the north-east corner: once rays hit
	-- that, decorations can be stood on the real surface everywhere.
	Ground.waitUntilReady(bounds.MaxX - 2, bounds.MaxZ - 2, 10)
	print(`[HighlandsBuilder] terrain built in {string.format("%.1f", os.clock() - started)} s`)
end

local function makePart(name: string, size: Vector3, cframe: CFrame, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = Enum.Material.Wood
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- A wooden signpost with the land's name floating above it.
local function signpost(name: string, at: Vector3, parent: Instance)
	local floor = Ground.at(at)
	local post = makePart("Signpost", Vector3.new(0.4, 3, 0.4), CFrame.new(floor + Vector3.new(0, 1.5, 0)), Props.Colors.DarkWood, parent)
	makePart("SignBoard", Vector3.new(3, 1, 0.2), CFrame.new(floor + Vector3.new(0, 2.6, 0)), Props.Colors.Wood, parent)

	local gui = Instance.new("BillboardGui")
	gui.Name = "LandName"
	gui.Size = UDim2.fromOffset(200, 34)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
	gui.MaxDistance = 80
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	label.BackgroundTransparency = 0.2
	label.Font = Enum.Font.Arcade
	label.Text = name
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 215, 80)
	label.Parent = gui
	gui.Parent = post
end

-- Signposts and boss markers for every land with a name.
function HighlandsBuilder.buildLandmarks(highlands: WorldTypes.Highlands, parent: Instance)
	for _, land in highlands.Lands do
		local path = land.Path
		local name = land.Name
		if name and path and #path >= 2 then
			-- Beside the path, a little way in from the town gate.
			local dir = (path[2] - path[1]).Unit
			local side = Vector2.new(-dir.Y, dir.X)
			local spot = path[1] + dir * 18 + side * 6
			signpost(name, Vector3.new(spot.X, 0, spot.Y), parent)
		end

		local camp = Lands.camp(land)
		if camp and land.Boss then
			-- Where the boss will stand: nothing to see yet.
			local marker = makePart("BossSpot", Vector3.new(4, 1, 4), CFrame.new(Ground.at(Vector3.new(camp.X, 0, camp.Y))), Color3.new(), parent)
			marker.Transparency = 1
			marker.CanCollide = false
			marker.CanTouch = false
			marker.CanQuery = false
			marker:SetAttribute("Boss", land.Boss)
			marker:SetAttribute("Land", land.Key)
		end
	end
end

return HighlandsBuilder
