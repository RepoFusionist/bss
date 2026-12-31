const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const RunService = Services.RunService
const Player = Services.LocalPlayer

const readTimer = require("@s/features/timers").Read
const Items = require("@s/listeners/state").Items
const Field = require("@s/movement/field")
const Farm = require("@s/tasks").Farm
const Loot = require("@s/features/loot")
const Core = require("@s/features/mobs_core")
const Quests = require("@s/features/quests")
const WantedMobs = Core.WantedMobs

const CHECK_SECONDS = 1
const FIGHT_MAX_SECONDS = 90
const NO_SHOW_SECONDS = 10
const RETRY_SECONDS = 180
const DIED_SECONDS = 900
const SPAWN_SECONDS = 5
--hits land at 10 to 14 studs
const DODGE_RADIUS = 18
const PASS_RANGE = 15
const MOB_RANGE = 90

const SETTINGS = { "ladybug", "beetle", "spider", "mantis", "scorpion", "werewolf" }

const settled = Core.Settled(SPAWN_SECONDS)
const blocked_until: { [string]: number? } = {}
local next_check = 0
local wanted = {}
local lastStatus
local function status(text)
	if text == lastStatus then return end
	local update = Config.GetUpdateEvent("mob_hunt_status")
	if update then update("出战：" .. text) lastStatus = text end
end

-- Readiness must advance while a long harvest action owns the task loop.
-- Interrupt only ordinary field work. Leave conversions, combat and menus alone.
require("@s/features/timers").WatchMobs(function(snapshot)
	if not StateConfig.autofarm then status("请开启自动采集") return end
	if not Manager.EnabledTasks.mobs then status("未选择普通怪") return end
	local main, sub = State.Task1, State.Task2
	if main and main.Name == "mobs" then return end
	local now = os.clock()
	local first, selected, unlocked, known, spawning, retry = nil, false, false, false, false, nil
	for id, info in Core.SPAWNERS do
		if not StateConfig[info.Setting] and not wanted[info.Setting] then continue end
		selected = true
		if not Field.FieldNames[info.Field] then continue end
		unlocked = true
		local ready = snapshot[id]
		if ready ~= nil then known = true end
		local due = settled(id, ready == true, now)
		if not ready then continue end
		local remaining = (blocked_until[id] or 0) - now
		if remaining > 0 then
			retry = math.min(retry or remaining, remaining)
		elseif due then
			first = first or info.Field
		else
			spawning = true
		end
	end
	if first then
		status("已就绪，等待调度")
		if main and (main.Name == "set_field" or main.Name == "quests" or main.Name == "follow")
			and sub and sub.Name ~= "convert" and not Context.LootOnly and not Context.Cancelled then
			next_check = 0
			Manager.CancelTask1("mobs")
		end
	elseif not selected then status("没有需击败的普通怪")
	elseif not unlocked then status("目标田地未解锁")
	elseif spawning then status("等待怪物出现")
	elseif retry then status("约 " .. math.ceil(retry) .. " 秒后重试")
	elseif not known then status("刷新时间未知")
	else status("等待刷新") end
end)

const function get_blocked(): { [string]: boolean? }
	const now = os.clock()
	const blocked = {}
	for spawner, stamp in blocked_until do
		blocked[spawner] = if stamp and stamp > now then true else nil
	end
	return blocked
end

--mobs near the player that are after them, with the distance a walk keeps from them
const function chasing(): { [BasePart]: number }?
	const pos = State.Root.Position
	local avoid
	for mob in Items.Mob do
		const target = mob:FindFirstChild("Target")
		const root = mob:FindFirstChild("HumanoidRootPart")
		const humanoid = mob:FindFirstChildOfClass("Humanoid")
		if
			target
			and target:IsA("ObjectValue")
			and root
			and root:IsA("BasePart")
			and target.Value
			and target.Value.Name == Player.Name
			--a dead mob stays for a moment
			and not (humanoid and humanoid.Health <= 0)
			and (root.Position - pos).Magnitude < MOB_RANGE
		then
			avoid = avoid or {}
			avoid[root] = PASS_RANGE
		end
	end
	return avoid
end

Manager.Add("mobs", function(context)
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS

	wanted = {}
	if StateConfig.quest_enabled and StateConfig.quest_mobs then
		Quests.Refresh()
		wanted = WantedMobs(Quests.State.Priority :: any)
	end

	const target = Core.Next(
		StateConfig :: any,
		wanted,
		function(spawner: string)
			return settled(spawner, readTimer(spawner) == true, os.clock())
		end,
		get_blocked(),
		State.Root.Position,
		function(field: string)
			const zone = if Field.FieldNames[field] then workspace.FlowerZones:FindFirstChild(field) else nil
			return if zone and zone:IsA("BasePart") then zone.Position else nil
		end
	)
	if not target then
		return true
	end

	const console = assert(State.Console)
	const field = target.Field
	status("正在前往" .. require("@s/utils/zhCN").Option(field))
	console.Status(nil, "正在清理怪物", require("@s/utils/zhCN").Option(field))
	Field.Set(field)

	const start = os.clock()
	local last_active = start
	local killed = 0
	const left = table.clone(target.Spawners)

	const function died(): boolean
		if State.Humanoid.Health > 0 then
			return false
		end
		--too strong for now, so farm for a while instead of walking straight back
		console.Warn("战斗中阵亡，暂停前往该田地", require("@s/utils/zhCN").Option(field))
		for _, spawner in left do
			blocked_until[spawner] = os.clock() + DIED_SECONDS
		end
		Player.CharacterAdded:Wait()
		task.wait(1)
		return true
	end

	while #left > 0 and os.clock() - start < FIGHT_MAX_SECONDS and RunService.Heartbeat:Wait() do
		--Farm clears the context, so a cancel that came during the wait has to be seen first
		if died() or Context.Cancelled or not State.Active or not StateConfig.autofarm then
			return false
		end

		const avoid = chasing()
		if avoid or Field.Find(State.Root.Position) ~= field then
			last_active = os.clock()
		elseif os.clock() - last_active > NO_SHOW_SECONDS then
			break
		end
		if avoid then status("正在清理" .. require("@s/utils/zhCN").Option(field)) end

		local circles
		if avoid then
			circles = {}
			for root in avoid do
				circles[root] = DODGE_RADIUS
			end
		end
		--no backing off: the bees kill a mob faster when we stay around
		Farm({ SkipConvert = true, SkipSprinklers = true, SkipMats = true, Avoid = circles, AvoidMobs = avoid })
		--dying cancels too, so look at that first
		if died() or Context.Cancelled then
			return false
		end

		for i = #left, 1, -1 do
			if readTimer(left[i]) == false then
				table.remove(left, i)
				killed += 1
			end
		end
	end

	for _, spawner in left do
		blocked_until[spawner] = os.clock() + RETRY_SECONDS
	end

	if killed > 0 then
		status("收集掉落")
		console.Log(require("@s/utils/zhCN").Option(field), "击败怪物数量", killed)
		Loot(field, 12, 2)
	end
	-- A failed spawn only blocks that spawner. Other fields remain eligible.
	next_check = 0

	return false
end)

const function refresh()
	next_check = 0
	wanted = {}

	local enabled = StateConfig.quest_enabled and StateConfig.quest_mobs
	for _, id in SETTINGS do
		enabled = enabled or (StateConfig :: any)[id] == true
	end
	Manager.Cancel("mobs", enabled, State.Task1, "Cancelled", true)
end

refresh()
for _, id in SETTINGS do
	Config.Subscribe(id, refresh)
end
--a setting has one OnChange callback, and other quest tasks need this one too
Config.Subscribe("quest_enabled", refresh)
Config.Subscribe("quest_mobs", refresh)

return nil
