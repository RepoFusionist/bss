const Types = require("@s/types")
const StateConfig = require("@s/core/config").State
const FieldNames = require("@s/movement/field").FieldNames
const Items = require("@s/listeners/state").Items
const ParseBears = require("@s/utils/bear_priorities").Parse

const SecureCall = require("@s/remotes/secure_call")
const ReplicatedStorage = require("@s/services").ReplicatedStorage

const Remotes = require("@s/remotes")
const Cache = Remotes.Cache

export type QuestData = {
	Title: string,
	Description: string,
	Theme: string?,

	Type: string,
	Progress: { number }?,
	Amount: number?,
	NPC: string?,
	Field: string?,
	Color: string?,
	Type2: string?,
	Tool: string?,
	MonsterType: string?,
	Toy: string?,
	Planter: string?,
	Item: string?,
	NectarType: string?,
	Level: number?,
	BeeType: string?,
	Rarity: string?,
}

export type StateQuests = {
	List: { QuestData },
	Toys: { [string]: boolean? },
	Priority: { QuestData },
	Planters: { QuestData },
	Puffshrooms: { QuestData },
	Items: { [string]: boolean? },

	Current: QuestData?,
	Tasks: {
		DupedTokens: boolean?,
		Petals: boolean?,
		Blooms: boolean?,
	},
}

const REFRESH_INTERVAL = 0.25
local last_refresh = -math.huge
local bear_order: { string } = {}

const StateQuests: StateQuests = {
	List = {},
	Toys = {},
	Priority = {},
	Planters = {},
	Puffshrooms = {},
	Items = {},
	Tasks = {},
}

const TREATS =
	{ "Treat", "SunflowerSeed", "Blueberry", "Strawberry", "Pineapple", "Bitterberry", "MoonCharm", "GingerbreadBear" }
const RECIPES = { "Gumdrops", "MoonCharm", "Oil", "Enzymes", "RedExtract", "BlueExtract", "Glue" }
const RJ_BEES = { "Basic", "Bomber", "Brave", "Bumble", "Cool", "Hasty", "Looker", "Rad", "Rascal", "Stubborn" }

const function remaining(quest: QuestData): number
	const progress = quest.Progress
	if progress and type(progress[2]) == "number" and type(progress[3]) == "number" then
		return math.max(0, math.ceil(progress[3] - progress[2]))
	end
	return if type(quest.Amount) == "number" then math.max(0, math.ceil(quest.Amount)) else 1
end

const function treat(item: string?): boolean
	if not item then
		return false
	end
	for _, name in TREATS do
		if name == item then
			return true
		end
	end
	return item == "StarTreat" or item == "AtomicTreat" or item == "Neonberry" or item == "AgedGingerbreadBear"
end

const function feed_item(item: string?, inventory: { [string]: number? }): string?
	if item then
		return if (inventory[item] or 0) > 0 then item else nil
	end
	for _, name in TREATS do
		if (inventory[name] or 0) > 0 then
			return name
		end
	end
	return nil
end

const function bee_target(
	honeycomb: { [string]: { [string]: Types.BeeFile? }? }?,
	level: number?,
	kind: string?,
	blacklist: { [string]: boolean? }?,
	rj: boolean?
): (number?, number?)
	if not honeycomb then
		return nil, nil
	end
	local best_x: number?
	local best_y: number?
	local best_level = math.huge
	for x = 1, 5 do
		const column = honeycomb["x" .. x]
		if not column then
			continue
		end
		for y = 1, 10 do
			const bee = column["y" .. y]
			if not bee or type(bee.Type) ~= "string" or (kind and bee.Type ~= kind) then
				continue
			end
			const current = if type(bee.Lvl) == "number" then bee.Lvl else 1
			if level and current >= level then
				continue
			end
			if rj then
				if bee.Gifted or (bee.Traits and table.find(bee.Traits, "Gifted")) then
					continue
				end
				if
					not table.find(RJ_BEES, bee.Type)
					or (blacklist and (blacklist[bee.Type .. "Bee"] or blacklist[bee.Type]))
				then
					continue
				end
			end
			if current < best_level then
				best_x, best_y, best_level = x, y, current
			end
		end
	end
	return best_x, best_y
end

const function treat_cost(purchases: number, amount: number): number
	local cost = 0
	for index = 1, amount do
		cost += math.min(10000, 100 * (purchases + index))
	end
	return cost
end

const function recipe(
	get: (string) -> { Ingredients: { { Category: string, Type: string, Amount: number } } }?,
	inventory: { [string]: number? },
	wanted: number,
	eligible: (string) -> boolean
): (string?, number)
	for _, name in RECIPES do
		const data = get(name)
		if not data or not eligible(name) then
			continue
		end
		local amount = wanted
		for _, item in data.Ingredients do
			if item.Category ~= "Eggs" or type(item.Amount) ~= "number" or item.Amount <= 0 then
				amount = 0
				break
			end
			amount = math.min(amount, math.floor((inventory[item.Type] or 0) / item.Amount))
		end
		if amount > 0 then
			return name, amount
		end
	end
	return nil, 0
end

const function npc_enabled(npc: string, repeatable: boolean)
	return npc == "Black Bear" and not repeatable and StateConfig.quest_blackbear
		or npc == "Mother Bear" and StateConfig.quest_motherbear
		or npc == "Panda Bear" and StateConfig.quest_pandabear
		or npc == "Science Bear" and StateConfig.quest_sciencebear
		or npc == "Dapper Bear" and StateConfig.quest_dapperbear
		or npc == "Onett" and StateConfig.quest_onett
		or npc == "Spirit Bear" and StateConfig.quest_spiritbear
		or npc == "Black Bear" and repeatable and StateConfig.quest_blackbear2
		or npc == "Brown Bear" and StateConfig.quest_brownbear
		or npc == "Bucko Bee" and StateConfig.quest_buckobee
		or npc == "Riley Bee" and StateConfig.quest_rileybee
		or npc == "Honey Bee" and StateConfig.quest_honeybee
		or npc == "Polar Bear" and StateConfig.quest_polarbear
		--or npc == "Stick Bug" and StateConfig.quest_stickbug
		or string.find(npc, "Gummy Bear", 1, true) and StateConfig.quest_gummybear
		or string.find(npc, "Bee Bear", 1, true) and StateConfig.quest_beebear
end

const function get_quest_type(task_info: Types.QuestTask): string?
	if task_info.Type == "Collect Pollen" then
		if task_info.Zone == "Ant Field" then
			return StateConfig.quest_ants and "Ant" or nil
		else
			return if StateConfig.quest_pollen then "Farm" else nil
		end
	elseif task_info.Type == "Collect Goo" then
		if task_info.Zone == "Ant Field" then
			return StateConfig.quest_ants and "Ant" or nil
		else
			return if StateConfig.quest_goo then "Goo" else nil
		end
	elseif task_info.Type == "Defeat Monsters" then
		if string.find(task_info.MonsterType or "", "Ant", 1, true) then
			return StateConfig.quest_ants and "Ant" or nil
		else
			return if StateConfig.quest_mobs then "Mob" else nil
		end
	elseif task_info.Type == "Collect Tokens" then
		if StateConfig.quest_duped_tokens and task_info.Tag == "Duped Ability" then
			return "Duped"
		elseif StateConfig.quest_rage_tokens and task_info.Tag == "Rage" then
			return "Rage"
		elseif StateConfig.quest_planters and type(task_info.Tag) == "string" and string.find(task_info.Tag, "Planter", 1, true) then
			return "Planter Tokens"
		end
	elseif task_info.Type == "Use Toy" then
		return if StateConfig.quest_toys then "Toy" else nil
	elseif task_info.Type == "Match Pairs" then
		return if StateConfig.quest_memory_match then "Match" else nil
	elseif task_info.Type == "Donate To Wind Shrine" then
		return if StateConfig.quest_windshrine then "Donate" else nil
	elseif task_info.Type == "Craft Ingredients" then
		return if StateConfig.quest_craft then "Craft" else nil
	elseif task_info.Type == "Share Jelly Beans" then
		return if StateConfig.quest_share_beans then "Share" else nil
	elseif task_info.Type == "Defeat Puffshrooms" then
		return if StateConfig.quest_puffs then "Puffshrooms" else nil
	elseif task_info.Type == "Have Total" then
		const tag = task_info.Tag
		if StateConfig.quest_petals and type(tag) == "table" and tag[1] == "Petals" then
			return "Petals"
		end
	elseif task_info.Type == "Use Items" then
		if task_info.Item == "RoyalJelly" then
			return if StateConfig.quest_rj then "RJ" else nil
		elseif treat(task_info.Item) then
			return if StateConfig.quest_feed_bees then "Feed" else nil
		else
			return if StateConfig.quest_items then "Items" else nil
		end
	elseif task_info.Type == "Feed Treats" then
		return if StateConfig.quest_feed_bees then "Feed" else nil
	elseif task_info.Type == "Have Bees" then
		return if StateConfig.quest_level_bees and type(task_info.Level) == "number" then "Level" else nil
	elseif task_info.Type == "Collect Items" then
		const source = task_info.Source
		const planter = source == "Planter" or (type(source) == "table" and table.find(source, "Planter") ~= nil)
		return if StateConfig.quest_planters and planter then "Planter Items" else nil
	elseif task_info.Type == "Collect Nectar" then
		return if StateConfig.quest_planters and task_info.NectarType then "Planter Nectar" else nil
	end

	return nil
end

const function is_current(quest: QuestData): boolean
	const current = StateQuests.Current
	return current ~= nil and quest.Title == current.Title and quest.Description == current.Description
end

const function get_score(quest: QuestData): number
	local score = 0

	if quest.Type == "Duped" then
		score += 20
	elseif quest.Type2 == "Field" then
		score += 2
	elseif quest.Type2 == "Color" then
		score += 1
	end

	if quest.Type == "Goo" then
		score += 5
	end

	if quest.Tool then
		score += 3
	end

	return score
end

const function get_bear_rank(quest: QuestData): number
	const npc = quest.NPC
	if npc then
		for i, name in bear_order do
			if string.find(npc, name, 1, true) then
				return i
			end
		end
	end

	return #bear_order + 1
end

const function priority_before(a: QuestData, b: QuestData): boolean?
	const xmas_a, xmas_b = a.Theme == "Xmas", b.Theme == "Xmas"
	if StateConfig.quest_xmas_prio and xmas_a ~= xmas_b then
		return xmas_a
	end

	if StateConfig.quest_bear_priority then
		const rank_a, rank_b = get_bear_rank(a), get_bear_rank(b)
		if rank_a ~= rank_b then
			return rank_a < rank_b
		end
	end
	return nil
end

const function compare(a: QuestData, b: QuestData): boolean
	const before = priority_before(a, b)
	if before ~= nil then return before end
	-- Finish the current objective within the selected priority.
	const current_a, current_b = is_current(a), is_current(b)
	if current_a ~= current_b then return current_a end
	const score_a, score_b = get_score(a), get_score(b)
	if score_a ~= score_b then
		return score_a > score_b
	end

	return (a.Amount or math.huge) < (b.Amount or math.huge)
end

const function Refresh()
	if os.clock() - last_refresh < REFRESH_INTERVAL then
		return
	end

	const data = Cache()
	const list, priority = StateQuests.List, StateQuests.Priority
	const planters, puffshrooms = StateQuests.Planters, StateQuests.Puffshrooms

	table.clear(list)
	table.clear(StateQuests.Toys)
	table.clear(priority)
	table.clear(planters)
	table.clear(puffshrooms)
	table.clear(StateQuests.Items)

	for _, v in data.Quests.Active do
		const quest_data = Remotes.QuestData[v.Name]

		if
			quest_data
			and quest_data.NPC
			and not quest_data.Hidden
			and (StateConfig.quest_xmas and quest_data.Theme == "Xmas" or quest_data.Theme ~= "Xmas")
			and npc_enabled(quest_data.NPC, quest_data.Repeatable)
		then
			const ok, tasks, progress = pcall(function()
				local resolved = quest_data.Tasks
				if type(resolved) == "function" then
					resolved = SecureCall(resolved, ReplicatedStorage.Quests, data)
				end
				if type(resolved) ~= "table" then
					return nil, nil
				end
				local starts = if v.StartValues then table.clone(v.StartValues) else nil
				return resolved, Remotes.QuestProgress(resolved, data, starts, nil)
			end)

			if ok and type(tasks) == "table" and type(progress) == "table" then
				for i, task_prog in progress do
					const task_info = tasks[i]
					if not task_info or type(task_prog) ~= "table" or type(task_prog[1]) ~= "number" or task_prog[1] >= 1 then
						continue
					end

					const quest_type = get_quest_type(task_info)

					if not quest_type then
						continue
					end

					local description = task_info.Description
					if type(description) == "function" then
						local success, text = pcall(SecureCall, description, ReplicatedStorage.Gui.QuestMenu.QuestMenuData, data)
						description = if success then text else nil
					end
					if type(description) ~= "string" then
						description = task_info.Type
					end

					local display_name = quest_data.DisplayName
					if type(display_name) == "function" then
						local success, text = pcall(SecureCall, display_name, ReplicatedStorage.Gui.QuestMenu.QuestMenuData, data)
						display_name = if success then text else nil
					end
					if type(display_name) ~= "string" then
						display_name = quest_data.Name
					end

					const quest: QuestData = {
						Type = quest_type,
						Title = display_name or quest_data.Name,
						Description = description,
						Theme = quest_data.Theme,
						NPC = quest_data.NPC,
						Item = task_info.Item,
						Progress = task_prog,
						Amount = task_prog[3] or (if type(task_info.Amount) == "number" then task_info.Amount else nil),
						BeeType = task_info.BeeType,
						Level = if type(task_info.Level) == "number" then task_info.Level else nil,
						Rarity = task_info.Rarity,
					}

					if quest_type == "Farm" or quest_type == "Goo" then
						if task_info.Tag and Remotes.Collectors[task_info.Tag] and not StateConfig.quest_tools then
							continue
						end
						if StateConfig.quest_tools and task_info.Tag then
							const collector = Remotes.Collectors[task_info.Tag]
							if not collector or collector.Restricted then
								continue
							end

							quest.Tool = task_info.Tag
						end

						const is_zone = task_info.Zone and FieldNames[task_info.Zone] ~= nil
						const color = task_info.Color

						if not is_zone and not color and not quest.Tool then
							continue
						end


						if is_zone then
							quest.Type2 = "Field"
							quest.Field = task_info.Zone
						elseif color then
							quest.Type2 = "Color"
							quest.Color = color
						end

						table.insert(list, quest)
					elseif quest_type == "Duped" then
						const field = Items.CorruptedField
						if not field then
							continue
						end

						quest.Field = field
						table.insert(list, quest)
					elseif quest_type == "Petals" then
						const field = if (task_info.Tag[3] == "InByColor" or task_info.Tag[3] == "In")
							then task_info.Tag[4]
							else nil

						const color = if field then task_info.Tag[5] else task_info.Tag[3]

						if field and FieldNames[field] then
							quest.Field = field

							table.insert(list, quest)
						elseif not field and color then
							quest.Color = color

							table.insert(list, quest)
						end
					elseif quest_type == "Items" then
						if string.find(quest.Description, "Feed", 1, true) then
							if not StateConfig.quest_feed_bees then continue end
							quest.Type = "Feed"
						elseif task_info.Item then
							StateQuests.Items[task_info.Item] = true
						end
						table.insert(priority, quest)
					elseif quest_type == "Feed" or quest_type == "Level" or quest_type == "RJ"
						or quest_type == "Donate" or quest_type == "Craft" or quest_type == "Share" then
						table.insert(priority, quest)
					elseif quest_type == "Puffshrooms" then
						quest.Field = task_info.Zone
						table.insert(puffshrooms, quest)
					elseif quest_type == "Ant" or quest_type == "Rage" or quest_type == "Match" then
						table.insert(priority, quest)
					elseif quest_type == "Mob" then
						quest.MonsterType = task_info.MonsterType
						table.insert(priority, quest)
					elseif quest_type == "Toy" and task_info.Toy then
						quest.Toy = task_info.Toy
						StateQuests.Toys[task_info.Toy] = true
						table.insert(priority, quest)
					elseif quest_type == "Planter Tokens" then
						const field, count = string.gsub(task_info.Tag, "Planter In ", "")
						if FieldNames[field] then
							quest.Field = field
						elseif count == 0 then
							quest.Planter = task_info.Tag
						end

						if quest.Field or quest.Planter then
							table.insert(planters, quest)
						end
					elseif quest_type == "Planter Items" then
						table.insert(planters, quest)
					elseif quest_type == "Planter Nectar" then
						quest.NectarType = task_info.NectarType
						table.insert(planters, quest)
					end
				end
			end
		end
	end

	last_refresh = os.clock()
	bear_order = ParseBears(StateConfig.quest_bear_order)
	table.sort(list, compare)
	if StateConfig.quest_bear_priority or StateConfig.quest_xmas_prio then
		table.sort(priority, compare)
		table.sort(puffshrooms, compare)
	end

	-- Nectar last within each priority.
	table.sort(planters, function(a, b)
		const before = priority_before(a, b)
		if before ~= nil then return before end
		return a.Type ~= "Planter Nectar" and b.Type == "Planter Nectar"
	end)
end

const function Wants(name: string): boolean
	if not StateConfig.quest_enabled then return false end
	const ant = name == "Ant"
	if not (if ant then StateConfig.quest_ants else StateConfig.quest_mobs) then return false end
	Refresh()
	const combat = require("@s/features/boss_core")
	return if ant then combat.QuestAnt(StateQuests.Priority) else combat.QuestMob(name, StateQuests.Priority)
end

const function Reset()
	last_refresh = -math.huge
	StateQuests.Current = nil
	table.clear(StateQuests.Tasks)
end

return {
	State = StateQuests,
	Refresh = Refresh,
	Reset = Reset,
	NpcEnabled = npc_enabled,
	Wants = Wants,
	Remaining = remaining,
	FeedItem = feed_item,
	BeeTarget = bee_target,
	Recipe = recipe,
	TreatCost = treat_cost,
}
