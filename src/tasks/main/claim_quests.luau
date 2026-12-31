const Types = require("@s/types")
const Manager = require("@s/core/manager")

const State = require("@s/state")
const Context = State.Context

const Config = require("@s/core/config")
const StateConfig = Config.State

const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const Remotes = require("@s/remotes")
const Move = require("@s/movement").Move
const Travel = require("@s/movement/pathfinding/travel")
const Dialog = require("@s/features/dialog").Gui

const CHECK_INTERVAL = 1
const RETRY_COOLDOWN = 60

local next_check = 0
const retry_at: { [string]: number? } = {}

const npc_reqs: { [string]: { Bees: number?, Gate: string? }? } = {
	["Panda Bear"] = { Bees = 5 },
	["Science Bear"] = { Bees = 10 },
	["Dapper Bear"] = { Bees = 10, Gate = "Dapper Shop" },
	["Polar Bear"] = { Bees = 15 },
	["Honey Bee"] = { Bees = 15 },
	["Riley Bee"] = { Bees = 15, Gate = "Red HQ" },
	["Bucko Bee"] = { Gate = "Blue HQ" },
	Onett = { Bees = 30 },
	["Spirit Bear"] = { Bees = 35 },
}

const function is_unlocked(name: string, data: Types.ClientStatCache): boolean
	const reqs = npc_reqs[name]
	if not reqs then
		return true
	end

	if reqs.Bees and State.Bees < reqs.Bees then
		return false
	end

	return not reqs.Gate or Remotes.IsGateOpen(reqs.Gate, data)
end

type Ready = {
	Name: string,
	Npc: Types.Npc,
	Phase: string,
	Title: string?,
}

const function find_npc(name: string): Types.Npc?
	if name ~= "Bee Bear" then
		return Remotes.NPCData[name :: Types.NpcName]
	end

	for _, npc in Remotes.NPCData do
		if npc.DisplayName == "Bee Bear" and npc.Model then
			return npc
		end
	end

	return nil
end

const function get_quest_title(name: string): string
	const quest = Remotes.QuestData[name]
	const display_name = if quest then quest.DisplayName else nil
	return if type(display_name) == "string" then display_name else name
end

const Quests = require("@s/features/quests")

-- Explicit quest_claim selections work independently. An enabled quest giver
-- also allows starting their eligible quests, but never auto-claims rewards.
const function can_start(event, name, explicit)
	if explicit then return true end
	if event.Type == "Repeat Quest" then return Quests.NpcEnabled(name, true) end
	const quest = Remotes.QuestData[event.Quest]
	return quest and not quest.Hidden and (quest.Theme ~= "Xmas" or StateConfig.quest_xmas)
		and Quests.NpcEnabled(name, quest.Repeatable == true)
end

const function get_ready_quest(npc: Types.Npc, data: Types.ClientStatCache, name: string, explicit: boolean?): (string?, string?)
	const index, phase = Remotes.GetNextEventPhase(npc.Name, data)
	const event = if index then npc.Events[index] else nil

	if event and ((phase == "Start" and can_start(event, name, explicit)) or (phase == "Finish" and explicit)) then
		if event.Type == "Single Quest" then
			return phase, get_quest_title(event.Quest)
		elseif event.Type == "Repeat Quest" then
			return phase, nil
		end
	end

	const override, override_phase = Remotes.ResolveOverrideEvent(npc.Name)
	if override and override.Type == "Single Quest" and ((override_phase == "Start" and can_start(override, name, explicit)) or (override_phase == "Finish" and explicit)) then
		return override_phase, get_quest_title(override.Quest)
	end

	return nil, nil
end

const function claim(name: string, npc: Types.Npc, phase: string, title: string?): boolean
	const model = npc.Model
	const platform = if model then model:FindFirstChild("Platform") else nil

	if not model or not platform or not platform:IsA("BasePart") then
		return false
	end

	const console = assert(State.Console)
	console.Status(nil, require("@s/utils/zhCN").Option(name), if phase == "Start" then "接取任务" else "领取奖励", title or "")

	if not Move(platform.Position, name) then
		return false
	end

	Remotes.Button("NPCs", nil, Player, model)
	WaitWhile(function()
		return not Context.Cancelled and not Dialog.Visible
	end, 4)

	if Context.Cancelled then
		return false
	end

	if not Dialog.Visible then
		console.Error("无法打开对话", require("@s/utils/zhCN").Option(name))
		return false
	end

	task.wait(0.2)
	return true
end

Manager.Add("claim_quests", function(context)
	if os.clock() < next_check then
		return true
	end

	const data = Remotes.Cache()
	const ready: { Ready } = {}

	const names = table.clone(StateConfig.quest_claim)
	if StateConfig.quest_enabled then
		for name, npc in Remotes.NPCData do
			if type(name) == "string" and type(npc) == "table" and type(npc.Events) == "table"
				and (Quests.NpcEnabled(name, false) or Quests.NpcEnabled(name, true)) then
				names[name] = true
			end
		end
	end
	for name, selected in names do
		if not selected then continue end
		if os.clock() < (retry_at[name] or 0) or not is_unlocked(name, data) then
			continue
		end

		const npc = find_npc(name)
		if not npc then
			continue
		end

		const phase, title = get_ready_quest(npc, data, name, StateConfig.quest_claim[name])
		if phase then
			table.insert(ready, { Name = name, Npc = npc, Phase = phase, Title = title })
		end
	end

	-- the first stop of the shortest trip around every ready bear
	const best = Travel.Sort(ready, function(quest: Ready): Vector3
		const model = quest.Npc.Model
		const platform = if model then model:FindFirstChild("Platform") else nil
		return if platform and platform:IsA("BasePart") then platform.Position else State.Root.Position
	end)[1]

	if best then
		if not claim(best.Name, best.Npc, best.Phase, best.Title) and not Context.Cancelled then
			retry_at[best.Name] = os.clock() + RETRY_COOLDOWN
		end

		-- menus task will handle it
		return false
	end

	next_check = os.clock() + CHECK_INTERVAL
	return true
end, { "Passive" })

const function refresh()
	table.clear(retry_at)
	next_check = 0
	Manager.Cancel("claim_quests", StateConfig.quest_enabled or next(StateConfig.quest_claim) ~= nil, State.Task1, "Cancelled", true)
end

refresh()
Config.OnChange("quest_claim", refresh)
Config.Subscribe("quest_enabled", refresh)

return nil
