--!strict
-- Remembers which placed things the player has dealt with this session:
-- beaten fixed enemies and opened chests.
--
-- Why not just change the thing itself (destroy the enemy, disable the
-- chest)? Workspace streaming: when you walk far away, that part of the
-- world is unloaded on your device, and when you come back it's loaded
-- again as a fresh copy from the server, enemy and all. So we remember the
-- thing's WorldKey attribute (set by the server, the same every time) and
-- apply it again whenever the thing streams back in.
--
-- Forgotten when you leave the game (saving comes in the Systems phase).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Modules.Config)

local WorldMemory = {}

local done: { [string]: boolean } = {}

local function keyOf(thing: Instance): string?
	local key = thing:GetAttribute(Config.WorldKeyAttribute)
	return if typeof(key) == "string" then key else nil
end

-- Marks `thing` (an enemy or chest model) as dealt with.
function WorldMemory.remember(thing: Instance)
	local key = keyOf(thing)
	if key then
		done[key] = true
	end
end

-- True if `thing` was already dealt with (beaten, opened).
function WorldMemory.isDone(thing: Instance): boolean
	local key = keyOf(thing)
	return key ~= nil and done[key] == true
end

return WorldMemory
