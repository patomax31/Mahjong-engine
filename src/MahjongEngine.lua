local MahjongEngine = {}

local PLAYER_COUNT = 4
local DEAD_WALL_SIZE = 14
local SEATS = { "East", "South", "West", "North" }
local SUITS = { "man", "pin", "sou" }
local WINDS = { "east", "south", "west", "north" }
local DRAGONS = { "white", "green", "red" }

local function copyTile(tile)
	local result = {}

	for key, value in pairs(tile) do
		result[key] = value
	end

	return result
end

local function copyTiles(tiles)
	local result = {}

	for index, tile in ipairs(tiles) do
		result[index] = copyTile(tile)
	end

	return result
end

local function createTileSet()
	local tiles = {}

	local function addTile(kind, value, copy)
		if kind == "suited" then
			table.insert(tiles, {
				id = string.format("%s-%s-%d-%d", kind, value.suit, value.rank, copy),
				kind = kind,
				suit = value.suit,
				rank = value.rank,
				copy = copy,
			})
			return
		end

		table.insert(tiles, {
			id = string.format("%s-%s-%d", kind, value, copy),
			kind = kind,
			value = value,
			copy = copy,
		})
	end

	for _, suit in ipairs(SUITS) do
		for rank = 1, 9 do
			for copy = 1, 4 do
				addTile("suited", { suit = suit, rank = rank }, copy)
			end
		end
	end

	for _, wind in ipairs(WINDS) do
		for copy = 1, 4 do
			addTile("wind", wind, copy)
		end
	end

	for _, dragon in ipairs(DRAGONS) do
		for copy = 1, 4 do
			addTile("dragon", dragon, copy)
		end
	end

	return tiles
end

local function shuffle(tiles, random)
	for index = #tiles, 2, -1 do
		local swapIndex = random(1, index)
		assert(
			type(swapIndex) == "number"
				and swapIndex % 1 == 0
				and swapIndex >= 1
				and swapIndex <= index,
			"random must return an integer within the requested range"
		)
		tiles[index], tiles[swapIndex] = tiles[swapIndex], tiles[index]
	end
end

local function makeError(message)
	return nil, message
end

function MahjongEngine.createTileSet()
	return copyTiles(createTileSet())
end

function MahjongEngine.newGame(options)
	options = options or {}
	assert(type(options) == "table", "options must be a table")

	local random = options.random or math.random
	assert(type(random) == "function", "options.random must be a function")

	local tiles = createTileSet()
	shuffle(tiles, random)

	local deadWall = {}
	for _ = 1, DEAD_WALL_SIZE do
		table.insert(deadWall, table.remove(tiles))
	end

	local players = {}
	for playerIndex, seat in ipairs(SEATS) do
		players[playerIndex] = {
			seat = seat,
			hand = {},
			discards = {},
		}
	end

	for _ = 1, 13 do
		for playerIndex = 1, PLAYER_COUNT do
			table.insert(players[playerIndex].hand, table.remove(tiles))
		end
	end
	table.insert(players[1].hand, table.remove(tiles))

	local state = {
		status = "playing",
		phase = "discard",
		currentPlayer = 1,
		players = players,
		liveWallCount = #tiles,
		discardCount = 0,
		doraIndicators = { copyTile(deadWall[3]) },
	}

	local function getState()
		local snapshot = {
			status = state.status,
			phase = state.phase,
			currentPlayer = state.currentPlayer,
			liveWallCount = state.liveWallCount,
			discardCount = state.discardCount,
			doraIndicators = copyTiles(state.doraIndicators),
			players = {},
		}

		for playerIndex, player in ipairs(state.players) do
			snapshot.players[playerIndex] = {
				seat = player.seat,
				hand = copyTiles(player.hand),
				discards = copyTiles(player.discards),
			}
		end

		return snapshot
	end

	local game = {}

	function game.getState()
		return getState()
	end

	function game.getPlayerHand(playerIndex)
		if type(playerIndex) ~= "number"
			or playerIndex % 1 ~= 0
			or playerIndex < 1
			or playerIndex > PLAYER_COUNT
		then
			return makeError("playerIndex must be an integer from 1 to 4")
		end

		return copyTiles(state.players[playerIndex].hand)
	end

	function game.draw(playerIndex)
		if state.status ~= "playing" then
			return makeError("the round has already ended")
		end
		if state.phase ~= "draw" then
			return makeError("the current turn must discard before drawing")
		end
		if playerIndex ~= state.currentPlayer then
			return makeError("it is not this player's turn")
		end
		if state.liveWallCount == 0 then
			state.status = "exhausted"
			state.phase = "ended"
			return makeError("the live wall is empty")
		end

		local tile = table.remove(tiles)
		table.insert(state.players[playerIndex].hand, tile)
		state.liveWallCount = #tiles
		state.phase = "discard"

		return copyTile(tile)
	end

	function game.discard(playerIndex, tileId)
		if state.status ~= "playing" then
			return makeError("the round has already ended")
		end
		if state.phase ~= "discard" then
			return makeError("the current player must draw before discarding")
		end
		if playerIndex ~= state.currentPlayer then
			return makeError("it is not this player's turn")
		end
		if type(tileId) ~= "string" then
			return makeError("tileId must be a string")
		end

		local hand = state.players[playerIndex].hand
		local tileIndex = nil
		for index, tile in ipairs(hand) do
			if tile.id == tileId then
				tileIndex = index
				break
			end
		end
		if tileIndex == nil then
			return makeError("the tile is not in this player's hand")
		end

		local tile = table.remove(hand, tileIndex)
		table.insert(state.players[playerIndex].discards, tile)
		state.discardCount += 1
		state.currentPlayer = (playerIndex % PLAYER_COUNT) + 1
		state.phase = "draw"

		return copyTile(tile)
	end

	return game
end

return MahjongEngine
