
const d = require("@s/core/config").Values

const e = require("@s/state")
const i = game:GetService"ReplicatedStorage"
const j = i.Gui.MemoryMatchGui.MemoryMatchGuiTile

const k = require("@s/remotes")
const l = require("@s/remotes/secure_call")

const m = {
	Basic = "记忆配对",
	BadgeGuild = "超级记忆配对",
	Night = "夜间记忆配对",
	["35Zone"] = "极限记忆配对",
	Winter = "冬季记忆配对",
}

local function selectCard(slot)
    const u = slot.Tile.Button
    if not u:IsA("GuiButton") then return false end
const z = getconnections(u.Activated)
	for A, B in z do
		const C = B.Function
		if C then
			l(C, j)
		end
	end

    return true
end
local step = require("@s/features/match_turns")
return function(session, now)
    const t = (debug.getupvalue(k.MemoryMatchManager, 2) )
    return step(session, t, now, selectCard, d, e.Console, m)
end
