local Definitions = {}

local SUITS = { "man", "pin", "sou" }
local SUIT_CODEPOINTS = {
	man = 0x1F007,
	pin = 0x1F019,
	sou = 0x1F010,
}
local HONORS = {
	{ name = "east", kind = "wind", displayName = "EAST" },
	{ name = "south", kind = "wind", displayName = "SOUTH" },
	{ name = "west", kind = "wind", displayName = "WEST" },
	{ name = "north", kind = "wind", displayName = "NORTH" },
	{ name = "white", kind = "dragon", displayName = "WHITE DRAGON" },
	{ name = "green", kind = "dragon", displayName = "GREEN DRAGON" },
	{ name = "red", kind = "dragon", displayName = "RED DRAGON" },
}

local typeId = 0

for _, suit in ipairs(SUITS) do
	for rank = 1, 9 do
		typeId += 1
		Definitions[typeId] = table.freeze({
			id = typeId,
			name = string.upper(suit) .. tostring(rank),
			symbol = utf8.char(SUIT_CODEPOINTS[suit] + rank - 1),
			kind = "suited",
			suit = suit,
			rank = rank,
			doraTypeId = rank == 9 and typeId - 8 or typeId + 1,
			category = "Suited",
			isHonor = false,
			isTerminal = rank == 1 or rank == 9,
			isSimple = rank >= 2 and rank <= 8,
		})
	end
end

for honorIndex, honor in ipairs(HONORS) do
	typeId += 1
	local doraStart = honor.kind == "wind" and 28 or 32
	local doraEnd = honor.kind == "wind" and 31 or 34
	Definitions[typeId] = table.freeze({
		id = typeId,
		name = honor.displayName,
		symbol = utf8.char(0x1F000 + honorIndex - 1),
		kind = honor.kind,
		value = honor.name,
		doraTypeId = typeId == doraEnd and doraStart or typeId + 1,
		category = "Honor",
		isHonor = true,
		isTerminal = false,
		isSimple = false,
	})
end

return table.freeze(Definitions)
