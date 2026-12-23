local MahjongEngine = require("../src/Engine")
local TileDefinitions = require("../src/TileDefinitions")
local TileBack = require("../src/TileBack")
local TileUtils = require("../src/TileUtils")

local function expect(condition, message)
	if not condition then
		error(message, 2)
	end
end

local function identityRandom(minimum)
	return minimum
end

local function expectSortedByType(hand, message)
	for index = 2, #hand do
		local previous = hand[index - 1]
		local current = hand[index]
		expect(
			previous.typeId < current.typeId
				or (previous.typeId == current.typeId and previous.uid < current.uid),
			message
		)
	end
end

local tiles = MahjongEngine.createTileSet()
expect(#tiles == 136, "tile set must contain 136 tiles")
expect(#TileDefinitions == 34, "tile catalog must contain 34 types")
expect(TileDefinitions[1].symbol == utf8.char(0x1F007), "MAN1 must use the Unicode character-tile symbol")
expect(TileDefinitions[10].symbol == utf8.char(0x1F019), "PIN1 must use the Unicode circle-tile symbol")
expect(TileDefinitions[19].symbol == utf8.char(0x1F010), "SOU1 must use the Unicode bamboo-tile symbol")
expect(TileDefinitions[28].symbol == utf8.char(0x1F000), "East must use the Unicode wind-tile symbol")
expect(TileDefinitions[34].symbol == utf8.char(0x1F006), "white dragon must use the Unicode dragon-tile symbol")
expect(TileBack == utf8.char(0x1F02B), "tile-back symbol must exist without adding a playable type")

local tileIds = {}
local tileUids = {}
local counts = {}
for _, tile in ipairs(tiles) do
	expect(not tileIds[tile.id], "tile ids must be unique")
	tileIds[tile.id] = true
	expect(not tileUids[tile.uid], "physical tile uids must be unique")
	tileUids[tile.uid] = true
	expect(TileDefinitions[tile.typeId] ~= nil, "every tile must reference a catalog definition")

	local key
	if tile.kind == "suited" then
		key = tile.suit .. "-" .. tile.rank
	else
		key = tile.kind .. "-" .. tile.value
	end
	counts[key] = (counts[key] or 0) + 1
end
for _, count in pairs(counts) do
	expect(count == 4, "every tile type must have four copies")
end
for typeId, definition in ipairs(TileDefinitions) do
	expect(definition.id == typeId, "catalog ids must match their array positions")
	expect(definition.isHonor == (definition.category == "Honor"), "honor category must match its flag")
	if definition.kind == "suited" then
		expect(definition.isTerminal == (definition.rank == 1 or definition.rank == 9), "terminal flag must match suited rank")
		expect(definition.isSimple == (definition.rank >= 2 and definition.rank <= 8), "simple flag must match suited rank")
	else
		expect(definition.isHonor and not definition.isTerminal and not definition.isSimple, "honors cannot be terminals or simples")
	end
end
expect(TileDefinitions[1].doraTypeId == 2, "MAN1 indicator must point to MAN2")
expect(TileDefinitions[9].doraTypeId == 1, "MAN9 indicator must wrap to MAN1")
expect(TileDefinitions[31].doraTypeId == 28, "North indicator must wrap to East")
expect(TileDefinitions[34].doraTypeId == 32, "Red dragon indicator must wrap to white dragon")

expect(TileUtils.isSameSort(tiles[1], tiles[9]), "tiles in one suit must share a sort")
expect(TileUtils.isNeighbour(tiles[1], tiles[5]), "adjacent suited tiles must be neighbours")
expect(TileUtils.isSecondNeighbour(tiles[1], tiles[9]), "suited tiles two ranks apart must be second neighbours")
expect(TileUtils.isTerminalTile(tiles[1]), "MAN1 must be terminal")
expect(TileUtils.isWind(tiles[109], "East"), "East tile must match the East wind")
expect(TileUtils.isDragonTile(tiles[125]), "white dragon must be recognized as a dragon")
expect(TileUtils.getNumberIndex(tiles[1]) == 0, "number index must be zero-based")

local game = MahjongEngine.newGame({ random = identityRandom })
local initial = game.getState()
expect(initial.status == "playing", "a new game must be playing")
expect(initial.phase == "discard", "East must start by discarding")
expect(initial.currentPlayer == 1, "East must take the first turn")
expect(initial.liveWallCount == 69, "the live wall must exclude the deal and dead wall")
expect(#initial.players[1].hand == 14, "East must start with 14 tiles")
expect(#initial.players[2].hand == 13, "other players must start with 13 tiles")
expect(#initial.doraIndicators == 1, "one initial dora indicator must be revealed")
local doraTypeId = TileUtils.getDoraTypeId(initial.doraIndicators[1])
for _, player in ipairs(initial.players) do
	expectSortedByType(player.hand, "dealt hands must be sorted by tile type")
	for _, tile in ipairs(player.hand) do
		expect(tile.dora == (tile.typeId == doraTypeId), "hand tile dora flag must match the indicator")
	end
end

local firstTile = initial.players[1].hand[1]
local invalidDraw, drawError = game.draw(1)
expect(invalidDraw == nil and drawError ~= nil, "drawing before discarding must fail")
expect(game.getState().liveWallCount == 69, "an invalid action must not mutate the wall")

local discarded = game.discard(1, firstTile.id)
expect(discarded ~= nil and discarded.id == firstTile.id, "East must discard a tile in hand")
expect(game.getState().phase == "draw", "discard must pass control to the next draw")

local invalidDiscard, discardError = game.discard(2, "not-in-hand")
expect(invalidDiscard == nil and discardError ~= nil, "discarding outside the turn must fail")
expect(game.getState().currentPlayer == 2, "an invalid action must not advance the turn")

local drawn = game.draw(2)
expect(drawn ~= nil, "the next player must draw")
local afterDraw = game.getState()
local foundDrawnTile = false
for _, tile in ipairs(afterDraw.players[2].hand) do
	if tile.id == drawn.id then
		foundDrawnTile = true
	end
end
expect(foundDrawnTile, "drawn tile must enter the hand")
expectSortedByType(afterDraw.players[2].hand, "hand must remain sorted after a draw")
expect(game.getState().liveWallCount == 68, "a draw must reduce the live wall by one")

local snapshot = game.getState()
snapshot.players[2].hand[1].id = "mutated"
expect(game.getState().players[2].hand[1].id ~= "mutated", "state snapshots must not mutate the game")

local nextDiscard = game.discard(2, drawn.id)
expect(nextDiscard ~= nil, "a player must be able to discard their drawn tile")
expect(game.getState().currentPlayer == 3, "turn order must proceed East, South, West, North")

local wallGame = MahjongEngine.newGame({ random = identityRandom })
local wallState = wallGame.getState()
wallGame.discard(1, wallState.players[1].hand[1].id)
for _ = 1, 69 do
	local turn = wallGame.getState()
	local playerIndex = turn.currentPlayer
	local tile = wallGame.draw(playerIndex)
	expect(tile ~= nil, "all 69 live wall tiles must be drawable")
	expect(wallGame.discard(playerIndex, tile.id) ~= nil, "each draw must be discardable")
end

local exhausted, exhaustedError = wallGame.draw(wallGame.getState().currentPlayer)
expect(exhausted == nil and exhaustedError ~= nil, "drawing from an empty wall must fail")
expect(wallGame.getState().status == "exhausted", "an empty live wall must end the round")
expect(wallGame.getState().phase == "ended", "an exhausted round must not accept further turns")

print("MahjongEngine tests passed")
