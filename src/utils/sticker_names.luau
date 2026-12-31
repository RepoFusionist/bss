const Types = require("@s/types")
const StickerTypes = require("@s/remotes").StickerTypes

--- The stickers that can be picked, in the order of the sticker index.
return function(stacker: boolean?): { Types.StickerName }
	const names: { Types.StickerName } = {}

	for name, def in StickerTypes do
		if
			(def.CosmeticType == "Sticker" or (stacker and def.CosmeticType == "Cub Skin"))
			and not (def.Test or def.System or def.HiddenFromIndex)
			and (stacker or not string.find(name, "Star Sign", 1, true))
		then
			table.insert(names, name)
		end
	end

	table.sort(names, function(a: Types.StickerName, b: Types.StickerName)
		const first = StickerTypes[a].SortID or math.huge
		const second = StickerTypes[b].SortID or math.huge
		return if first == second then a < b else first < second
	end)

	return names
end
