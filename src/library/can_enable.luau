const Types = require("@s/types")
const State = require("@s/state")
const Cache = require("@s/remotes").Cache
const StateConfig = require("@s/core/config").State

const GROUP_ID = 3982592

--- Whether a switch can be turned on. If not, the player is told why.
return function(title: string, options: Types.SwitchOptions?): boolean
	if not options then
		return true
	end

	local message: string?

	if options.Cannon and not StateConfig.cannon and not (options.Glider and StateConfig.glider) then
		message = if options.Glider then "请开启红色大炮，或装备并开启滑翔翼" else "请开启红色大炮"
	elseif options.Bee then
		--todo hive features
		--[[ const bees = Config.State.hive_bee
		if type(bees) ~= "table" or not next(bees) then
			message = "尚未选择蜜蜂"
		end ]]
	elseif options.Group then
		local joined

		for _, group in Cache().Groups do
			if group == GROUP_ID then
				joined = true
				break
			end
		end

		if not joined then
			message = "请先加入蜂群模拟器的游戏群组"
		end
	end

	if message then
		const notify = assert(State.Notify)
		notify(title, message, { Type = "warning" })
		return false
	end

	return true
end
