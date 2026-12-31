const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const RunService = Services.RunService
const Player = Services.LocalPlayer

const Items = require("@s/listeners/state").Items
const Field = require("@s/movement/field")
const Farm = require("@s/tasks").Farm
const Loot = require("@s/features/loot")

const FIELD = "Mountain Top Field"
const DESPAWN_SECONDS = 15 * 60
const MIN_BEES = 25
const MAX_DEATHS = 3

local seen: Model?
local seen_at = 0
local deaths = 0

--Mondo leaves after 15 minutes; "mondo_time" is how many minutes are left when we go
const function due(mondo: Model): boolean
	if seen ~= mondo then
		seen = mondo
		seen_at = os.clock()
		deaths = 0
	end
	return DESPAWN_SECONDS - (os.clock() - seen_at) <= StateConfig.mondo_time * 60
end

const function requested(): boolean
	return require("@s/features/quests").Wants("Mondo Chick")
end

Manager.Add("mondo", function(context)
	if not StateConfig.mondo and not requested() then return true end
	const mondo = Items.Mondo
	if not mondo or not mondo.Parent or (State.Bees or 0) < MIN_BEES or (not due(mondo) and not requested()) or deaths >= MAX_DEATHS then
		return true
	end

	const console = assert(State.Console)
	console.Status(nil, "正在挑战 Mondo 小鸡")
	Field.Set(FIELD)

	while mondo.Parent and RunService.Heartbeat:Wait() do
		if State.Humanoid.Health == 0 then
			deaths += 1
			console.Warn(if deaths < MAX_DEATHS then "挑战 Mondo 小鸡时阵亡" else "阵亡 3 次，跳过本次 Mondo 小鸡")
			Player.CharacterAdded:Wait()
			task.wait(1)
			return false
		end

		if Context.Cancelled or not State.Active or not StateConfig.autofarm or (not StateConfig.mondo and not requested()) then return false end
		Farm({ SkipConvert = true })
		if Context.Cancelled then
			return false
		end
	end

	--it also disappears when nobody kills it in time
	const killed = os.clock() - seen_at < DESPAWN_SECONDS - 5
	if killed then
		console.Log("Mondo 小鸡战斗结束")
		if StateConfig.mondo_loot then
			Loot(FIELD, 40, 4)
		end
	end
	return false
end)

const function refresh()
	Manager.Cancel("mondo", StateConfig.mondo or (Config.State.quest_enabled and Config.State.quest_mobs), State.Task1, "Cancelled", true)
end

refresh()
Config.Subscribe("mondo", refresh)

Config.Subscribe("quest_enabled", refresh)
Config.Subscribe("quest_mobs", refresh)
return nil
