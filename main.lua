local MahjongEngine = require("./src/MahjongEngine")

local game = MahjongEngine.newGame()
local state = game.getState()

print(string.format(
	"Started Riichi Mahjong: %s has %d tiles; %d tiles remain in the live wall.",
	state.players[state.currentPlayer].seat,
	#state.players[state.currentPlayer].hand,
	state.liveWallCount
))

local eastHand = game.getPlayerHand(state.currentPlayer)
local discarded = game.discard(state.currentPlayer, eastHand[1].id)
assert(discarded ~= nil, "East's opening discard should succeed")

state = game.getState()
print(string.format("%s discarded; %s must draw next.", discarded.id, state.players[state.currentPlayer].seat))

