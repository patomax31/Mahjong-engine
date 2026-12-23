local MahjongEngine = require("./src/Engine")
local TileDefinitions = require("./src/TileDefinitions")

local game = MahjongEngine.newGame()

local function tileLabel(tile)
	local definition = TileDefinitions[tile.typeId]
	assert(definition ~= nil, "Unknown tile type: " .. tostring(tile.typeId))
	local symbol = definition.symbol
	if tile.dora then
		return "*" .. symbol .. "*"
	end
	return symbol
end

local function showHands()
	local state = game.getState()
	print(string.format(
		"\n%s | %s phase | %s to act | %d live-wall tiles remain",
		state.status,
		state.phase,
		state.players[state.currentPlayer].seat,
		state.liveWallCount
	))
	local indicator = state.doraIndicators[1]
	local indicatorDefinition = TileDefinitions[indicator.typeId]
	local doraDefinition = TileDefinitions[indicatorDefinition.doraTypeId]
	print(string.format(
		"Dora indicator: %s -> *%s*",
		indicatorDefinition.symbol,
		doraDefinition.symbol
	))
	for playerIndex, player in ipairs(state.players) do
		local hand = game.getPlayerHand(playerIndex)
		local labels = {}
		for tileIndex, tile in ipairs(hand) do
			labels[tileIndex] = string.format("[%02d] %s", tileIndex, tileLabel(tile))
		end
		print(string.format("%s: %s", player.seat, table.concat(labels, "  ")))
	end
end

local interface = {}

function interface.showHands()
	showHands()
end

function interface.getState()
	return game.getState()
end

function interface.draw()
	local state = game.getState()
	local player = state.players[state.currentPlayer]
	local tile, drawError = game.draw(state.currentPlayer)
	if tile == nil then
		print("Cannot draw: " .. drawError)
		return
	end

	print(string.format("%s drew %s.", player.seat, tileLabel(tile)))
	showHands()
end

function interface.discard(tileIndex)
	local state = game.getState()
	local playerIndex = state.currentPlayer
	local player = state.players[playerIndex]
	local hand = game.getPlayerHand(playerIndex)

	if type(tileIndex) ~= "number"
		or tileIndex % 1 ~= 0
		or tileIndex < 1
		or tileIndex > #hand
	then
		local message = string.format("Choose a whole number from 1 to %d.", #hand)
		print(message)
		return
	end

	local tile, discardError = game.discard(playerIndex, hand[tileIndex].id)
	if tile == nil then
		print("Cannot discard: " .. discardError)
		return
	end

	print(string.format("%s discarded %s.\n", player.seat, tileLabel(tile)))
	showHands()
end

print("Riichi Mahjong - all four hands are visible; you control each player.")
print("In the Luau REPL, call require(\"./main\").showHands(), .draw(), or .discard(n).")

return interface
