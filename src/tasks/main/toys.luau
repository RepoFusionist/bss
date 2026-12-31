const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const Config = require("@s/core/config")
const StateConfig = Config.State

const Movement = require("@s/movement")
const GetPath = require("@s/movement/pathfinding").GetPath
const Travel = require("@s/movement/pathfinding/travel")
const Shops = require("@s/movement/shops")

const Remotes = require("@s/remotes")
const Toys = require("@s/features/toys")
const Boosts = require("@s/features/boosts")
const Player = require("@s/services").LocalPlayer
const WindShrine = require("@s/features/wind_shrine")
const QuestToys = require("@s/features/quests").State.Toys

local next_wake, next_wealth_wake = 0, 0
local gummy_platform: BasePart?
local known_quest_toys: { [string]: boolean? } = {}

-- A toy that could not be reached or used waits longer after each failure, so it cannot keep
-- the account from farming.
const failures: { [string]: number } = {}
const retry_at: { [string]: number } = {}

const function toy_failed(name: string)
	const times = (failures[name] or 0) + 1
	failures[name] = times
	--a field boost is worth far more than the walk
	const longest = if name:find("Field Booster", 1, true) then 240 else 1800
	const wait = math.min(60 * 2 ^ (times - 1), longest)
	retry_at[name] = os.clock() + wait
	if State.Console then State.Console.Warn(`无法使用 {name}，{wait} 秒后重试`) end
end

--a boost is wasted while a full bag is converted, so press a booster right after converting
const booster_ready_at: { [string]: number? } = {}

const function booster_waits(name: string): boolean
	if not StateConfig.convert_after_boost or not StateConfig.convert_honey then
		return false
	end
	const since = booster_ready_at[name] or os.clock()
	booster_ready_at[name] = since
	const stats = Player.CoreStats
	return Boosts.WaitForConvert(stats.Pollen.Value, stats.Capacity.Value, os.clock() - since)
end

const function reset_failures()
	table.clear(failures)
	table.clear(retry_at)
end

type Route = {
	Name: string,
	Waypoints: Types.Path?,
}

const toy_configs: { [string]: string } = {
	["Wealth Clock"] = "wealth_clock",
	Honeystorm = "honeystorm",
	["Sprout Summoner"] = "sprout_summoner",
	["Mythic Meteor Shower"] = "meteor",

	["Beesmas Feast"] = "beesmas_feast",
	["Honeyday Candles"] = "candles",
	["Gingerbread House"] = "gingerbread_house",
	["Onett's Lid Art"] = "onett_lid_art",
	Samovar = "samovar",
	Stockings = "stockings",
	["Snow Machine"] = "snow_machine",

	["Blueberry Dispenser"] = "dispenser_blueberry",
	["Honey Dispenser"] = "dispenser_honey",
	["Strawberry Dispenser"] = "dispenser_strawberry",
	["Treat Dispenser"] = "dispenser_treat",
	["Coconut Dispenser"] = "dispenser_coconut",
	["Free Ant Pass Dispenser"] = "dispenser_antpass",
	["Free Robo Pass Dispenser"] = "dispenser_robopass",
	["Free Royal Jelly Dispenser"] = "dispenser_royaljelly",
	["Glue Dispenser"] = "dispenser_glue",

	["Memory Match"] = "memorymatch_basic",
	["Mega Memory Match"] = "memorymatch_mega",
	["Night Memory Match"] = "memorymatch_night",
	["Extreme Memory Match"] = "memorymatch_extreme",
	["Winter Memory Match"] = "memorymatch_winter",

	["Sticker Printer"] = "printer",
	["Wind Shrine"] = "windshrine",

	["Field Booster"] = "boosters_enabled",
	["Blue Field Booster"] = "boosters_enabled",
	["Red Field Booster"] = "boosters_enabled",

	--["Gummy Beacon"] = "gummy_beacon_activate",
	--["Sticker Stack"] = "stacker",
	--["Dapper Shop"] = "dapper",
}

for name in toy_configs do Toys.Routed[name] = true end

const wealth_config = {
	["Wealth Clock"] = toy_configs["Wealth Clock"],
}

const function use_quest_toys(): boolean
	return StateConfig.quest_enabled and StateConfig.quest_toys
end

const function has_new_quest_toy(): boolean
	const known = known_quest_toys
	known_quest_toys = table.clone(QuestToys)

	for name in QuestToys do
		if not known[name] then
			return true
		end
	end

	return false
end

const function get_ready(data: Types.ClientStatCache, wealth_only: boolean?): ({ [string]: Types.Toy }, number)
	const ready = {}
	local cooldown = 300
	const configs = if wealth_only then wealth_config else toy_configs

	for name, config_key in configs do
		const enabled = (wealth_only or StateConfig.toys_enabled) and (if name == "Wind Shrine" then WindShrine.IsEnabled() else Config.Values[config_key])
		const for_quest = not wealth_only and use_quest_toys() and QuestToys[name]

		if not enabled and not for_quest then
			continue
		elseif config_key == "boosters_enabled" and not StateConfig.boosters_allowed[name] then
			continue
		end

		const toy = if name == "Wind Shrine"
			then workspace.NPCs:FindFirstChild(name)
			else workspace.Toys:FindFirstChild(name)

		const p = if toy then toy:FindFirstChild("Platform") else nil
		const platform = if p and p:IsA("BasePart") then p else nil

		if toy and platform then
			const remaining = math.max(Toys.GetCooldown(name, toy, data), (retry_at[name] or 0) - os.clock())
			const booster = config_key == "boosters_enabled"
			if remaining > 0 then
				cooldown = math.min(cooldown, remaining)
				if booster then
					booster_ready_at[name] = nil
				end
			elseif booster and booster_waits(name) then
				cooldown = math.min(cooldown, 3)
			else
				ready[name] = {
					Instance = toy,
					Position = platform.Position,
				}
			end
		end
	end

	return ready, cooldown
end

const function get_target(name: string, toy: Types.Toy): Vector3?
	if name ~= "Glue Dispenser" or (State.Root.Position - toy.Position).Magnitude <= 500 then
		return toy.Position
	end

	--the way to it starts with the gummy bee
	if not gummy_platform then
		const claimer = workspace.Toys:FindFirstChild("Gummy Bee Claimer")
		const platform = if claimer then claimer:FindFirstChild("Platform") else nil
		gummy_platform = if platform and platform:IsA("BasePart") then platform else nil
	end

	return if gummy_platform then gummy_platform.Position else nil
end

type Stop = { Name: string, Target: Vector3 }

const function plan_trip(ready: { [string]: Types.Toy }): { Stop }
	const stops: { Stop } = {}
	for name, toy in ready do
		const target = get_target(name, toy)
		if target then
			table.insert(stops, { Name = name, Target = target })
		end
	end

	const sorted = Travel.Sort(stops, function(stop: Stop): Vector3
		return stop.Target
	end)

	--the night is short
	for i, stop in sorted do
		if stop.Name == "Night Memory Match" then
			table.remove(sorted, i)
			table.insert(sorted, 1, stop)
			break
		end
	end

	return sorted
end

const function get_next(ready: { [string]: Types.Toy }, plan: { Stop }): Route?
	while #plan > 0 do
		const stop = assert(table.remove(plan, 1))
		const name, target = stop.Name, stop.Target

		if not ready[name] then
			continue
		end

		const start_pos = State.Root.Position
		if name == "Glue Dispenser" or (start_pos - target).Magnitude <= 9 then
			return { Name = name }
		end

		const glider = StateConfig.glider and (name == "Mythic Meteor Shower" or name == "Free Royal Jelly Dispenser")
		const path = GetPath(start_pos, target, StateConfig.cannon, StateConfig.jump_shortcuts, nil, nil, glider)
		if path then
			return { Name = name, Waypoints = path }
		end

		toy_failed(name)
		ready[name] = nil
	end

	return nil
end

Manager.Add("toys", function(context, rbc)
	const wealth_only = rbc == true
	if not wealth_only and StateConfig.rbc_enabled and require("@s/features/rbc").InRound(Remotes.Cache()) then
		return true
	end

	if not wealth_only and use_quest_toys() and has_new_quest_toy() then
		next_wake = 0
	end

	const wake = if wealth_only then next_wealth_wake else next_wake

	if os.clock() < wake then
		return true
	end

	local ready, cooldown = get_ready(Remotes.Cache(), wealth_only)
	local plan: { Stop }?
	const visited: { [string]: boolean? } = {}

	while next(ready) and not context.Cancelled do
		const in_cave = (State.Root.Position - Shops.GummyBearShop).Magnitude < 500
		if in_cave and not ready["Glue Dispenser"] and not Movement.GummyLeave() then
			return false
		end

		local route: Route?
		if in_cave and ready["Glue Dispenser"] then
			route = { Name = "Glue Dispenser" }
		else
			const stops = plan or plan_trip(ready)
			plan = stops
			route = get_next(ready, stops)
		end

		if not route then
			break
		end

		const toy = ready[route.Name]
		const name = route.Name
		ready[name] = nil

		if not Toys.DoToy(name, toy, route.Waypoints) then
			if not context.Cancelled then
				toy_failed(name)
			end
			return false
		end
		failures[name] = nil
		visited[name] = true

		--more can be ready since the trip started
		if not next(ready) then
			ready, cooldown = get_ready(Remotes.Cache(), wealth_only)
			plan = nil

			for done in visited do
				if ready[done] then
					ready[done] = nil
					cooldown = math.min(cooldown, 30)
				end
			end
		end
	end

	if context.Cancelled then
		return false
	end

	if wealth_only then
		next_wealth_wake = os.clock() + cooldown
	else
		next_wake = os.clock() + cooldown
	end

	return true
end, { "Passive" })

const function refresh(value: Types.ConfigValue?, _old: Types.ConfigValue?, loaded: boolean?)
	if value == true and not loaded then
		Config.Set("toys_enabled", true, true)
	end

	reset_failures()
	next_wake, next_wealth_wake = 0, 0
	Manager.Cancel("toys", StateConfig.toys_enabled or use_quest_toys(), State.Task1, "Cancelled", true)
end

refresh()
Config.OnChange("toys_enabled", refresh)

for _, key in toy_configs do
	Config.OnChange(key, refresh)
end

for _, key in { "quest_enabled", "quest_toys", "cannon", "glider" } do
	Config.Subscribe(key, function()
		refresh()
	end)
end

Config.OnChange("vials_donate", refresh)
const function recheck() refresh() end
Config.OnChange("printer_eggs", recheck)
Config.OnChange("boosters_allowed", recheck)
Config.OnChange("windshrine_amount", recheck)
Config.OnChange("vials_min", recheck)

Config.OnChange("windshrine_item", function(value, _, loaded)
	if not loaded and not WindShrine.FindItem() then
		const notify = assert(State.Notify)
		notify("风之神殿", `无法捐赠“{value}”`, { Type = "error" })
	end

	refresh()
end)

Config.OnChange("windshrine_check_favour", WindShrine.CheckFavour)
Config.OnChange("check_gingerbread_house", require("@s/features/gingerbread_house"))

return nil
