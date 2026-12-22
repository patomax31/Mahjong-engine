local MahjongEngine = require("../src/MahjongEngine")

local function expect(condition, message)
	if not condition then
		error(message, 2)
	end
end

local function identityRandom(minimum)
	return minimum
end

local tiles = MahjongEngine.createTileSet()
expect(#tiles == 136, "tile set must contain 136 tiles")

local tileIds = {}
local counts = {}
for _, tile in ipairs(tiles) do
	expect(not tileIds[tile.id], "tile ids must be unique")
	tileIds[tile.id] = true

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

local game = MahjongEngine.newGame({ random = identityRandom })
local initial = game.getState()
expect(initial.status == "playing", "a new game must be playing")
expect(initial.phase == "discard", "East must start by discarding")
expect(initial.currentPlayer == 1, "East must take the first turn")
expect(initial.liveWallCount == 69, "the live wall must exclude the deal and dead wall")
expect(#initial.players[1].hand == 14, "East must start with 14 tiles")
expect(#initial.players[2].hand == 13, "other players must start with 13 tiles")
expect(#initial.doraIndicators == 1, "one initial dora indicator must be revealed")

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
expect(game.getState().players[2].hand[14].id == drawn.id, "drawn tile must enter the hand")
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
