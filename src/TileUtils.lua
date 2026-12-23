local TileDefinitions = require("./TileDefinitions")

local TileUtils = {}

local function getDefinition(tile)
	assert(type(tile) == "table", "tile must be a table")
	local definition = TileDefinitions[tile.typeId]
	assert(definition ~= nil, "tile.typeId must reference a defined tile type")
	return definition
end

local function copyTiles(tiles)
	local result = {}
	for index, tile in ipairs(tiles) do
		result[index] = tile
	end
	return result
end

local function compareById(first, second)
	return first.uid < second.uid
end

local function compareByType(first, second)
	if first.typeId == second.typeId then
		return first.uid < second.uid
	end
	return first.typeId < second.typeId
end

function TileUtils.isSameSort(first, second)
	local firstDefinition = getDefinition(first)
	local secondDefinition = getDefinition(second)
	if firstDefinition.kind == "suited" or secondDefinition.kind == "suited" then
		return firstDefinition.kind == "suited"
			and secondDefinition.kind == "suited"
			and firstDefinition.suit == secondDefinition.suit
	end
	return first.typeId == second.typeId
end

function TileUtils.isSuitTile(tile)
	return getDefinition(tile).kind == "suited"
end

function TileUtils.isHonorTile(tile)
	return getDefinition(tile).isHonor
end

function TileUtils.isDragonTile(tile)
	return getDefinition(tile).kind == "dragon"
end

function TileUtils.isWindTile(tile)
	return getDefinition(tile).kind == "wind"
end

function TileUtils.isTerminalTile(tile)
	return getDefinition(tile).isTerminal
end

function TileUtils.isWind(tile, wind)
	local definition = getDefinition(tile)
	return definition.kind == "wind"
		and type(wind) == "string"
		and definition.value == string.lower(wind)
end

function TileUtils.getNumberIndex(tile)
	local definition = getDefinition(tile)
	if definition.kind ~= "suited" then
		return 0
	end
	return definition.rank - 1
end

function TileUtils.isNeighbour(first, second)
	local firstDefinition = getDefinition(first)
	local secondDefinition = getDefinition(second)
	return firstDefinition.kind == "suited"
		and secondDefinition.kind == "suited"
		and firstDefinition.suit == secondDefinition.suit
		and math.abs(firstDefinition.rank - secondDefinition.rank) == 1
end

function TileUtils.isSecondNeighbour(first, second)
	local firstDefinition = getDefinition(first)
	local secondDefinition = getDefinition(second)
	return firstDefinition.kind == "suited"
		and secondDefinition.kind == "suited"
		and firstDefinition.suit == secondDefinition.suit
		and math.abs(firstDefinition.rank - secondDefinition.rank) == 2
end

function TileUtils.getDoraTypeId(indicator)
	return getDefinition(indicator).doraTypeId
end

function TileUtils.toString(tile)
	local definition = getDefinition(tile)
	local doraText = tile.dora and "dora" or "not dora"
	local symbol = tile.dora and "*" .. definition.symbol .. "*" or definition.symbol
	return string.format("(%s) %s %s", tostring(tile.uid), symbol, doraText)
end

function TileUtils.equals(first, second)
	return type(first) == "table"
		and type(second) == "table"
		and first.uid == second.uid
		and first.typeId == second.typeId
		and first.dora == second.dora
end

function TileUtils.sortTilesById(tiles)
	local result = copyTiles(tiles)
	table.sort(result, compareById)
	return result
end

function TileUtils.sortTilesByType(tiles)
	local result = copyTiles(tiles)
	table.sort(result, compareByType)
	return result
end

function TileUtils.sortTilesByTypeInPlace(tiles)
	table.sort(tiles, compareByType)
end

function TileUtils.tilesEqualOrdered(first, second)
	if #first ~= #second then
		return false
	end
	for index, tile in ipairs(first) do
		if not TileUtils.equals(tile, second[index]) then
			return false
		end
	end
	return true
end

function TileUtils.tilesEqualUnordered(first, second)
	return TileUtils.tilesEqualOrdered(
		TileUtils.sortTilesById(first),
		TileUtils.sortTilesById(second)
	)
end

return table.freeze(TileUtils)
