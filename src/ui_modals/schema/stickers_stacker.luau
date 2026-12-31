const UI = require("@s/ui_schema/builder")
const GetStickerNames = require("@s/utils/sticker_names")

return UI.Tab("堆叠用贴纸", "", {
	UI.Folder("堆叠用贴纸", {
		UI.Dropdown("堆叠器贴纸", "stacker_stickers", GetStickerNames(true), nil, { Multiple = true }),
	}),
}, "sticker_stacker_open")
