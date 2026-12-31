-- Atlas #46 (amer6767, 7c17265d), combined with dedicated encounter tasks.
const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const State = require("@s/state")
const Items = require("@s/listeners/state").Items
const Field = require("@s/movement/field")
const Movement = require("@s/movement")
const Farm = require("@s/tasks").Farm
const Combat = require("@s/features/boss_core")
const Quests = require("@s/features/quests")
const Materials = require("@s/features/materials")
const Remotes = require("@s/remotes")
const readTimer = require("@s/features/timers").Read
const translate = require("@s/utils/zhCN").Option

const attempts: { [string]: number? } = {}
const RETRY_SECONDS = 60
const SPAWN_WAIT = 5
local waitingFor: string?
local waitUntil = 0
local nextCheck = 0

const function alive(model: Model?): boolean
	if not model or not model.Parent then
		return false
	end
	const finished = model:FindFirstChild("Finished")
	if finished and finished:IsA("BoolValue") and finished.Value then
		return false
	end
	const humanoid = model:FindFirstChild("Humanoid")
	return not (humanoid and humanoid:IsA("Humanoid") and humanoid.Health <= 0)
end

const function root(model: Model?): BasePart?
	if not model or not alive(model) then
		return nil
	end
	const part = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	return if part and part:IsA("BasePart") then part else nil
end

const function mob_name(model: Model): string
	const kind = model:FindFirstChild("MonsterType")
	return if kind and kind:IsA("StringValue") and kind.Value ~= "" then kind.Value else model.Name
end

const function move(target: Vector3, name: string, range: number): boolean
	const position = State.Root.Position
	if math.abs(position.Y - target.Y) > 15 then
		return Movement.Move(target, name)
	end
	const dx, dz = target.X - position.X, target.Z - position.Z
	if dx * dx + dz * dz <= range * range then
		return true
	end
	if dx * dx + dz * dz <= 50 * 50 then
		State.Humanoid:Move(Vector3.new(dx, 0, dz).Unit, false)
		return true
	end
	return Movement.Move(target, name)
end

const function fight(name: string, model: Model?, context: Types.Context, field: string?): boolean
	const part = root(model)
	if not part then
		return false
	end
	const console = State.Console
	if console then
		console.Status(true, "正在挑战", translate(name))
	end
	if not move(part.Position, name, 15) then
		return false
	end
	if context.Cancelled or not State.Active or not Config.State.autofarm or State.Humanoid.Health <= 0 or not alive(model) then
		return false
	end
	const stingers = if Config.State.stingers then Config.State.stingers_wl[name] else nil
	const saw = if Config.State.starsaw then Config.State.starsaw_wl[name] else nil
	const oil = name == "Coconut Crab" and Config.State.crab_oil
	if stingers or saw or oil then
		Materials.Run(context, { Skip = true, Stingers = stingers, StarSaw = saw, Oil = oil })
	end
	if field and Field.Find(State.Root.Position) == field then
		Field.Set(field, true)
		Farm({ SkipAvoidMobs = true, SkipConvert = true, Origin = part.Position, Range = 40, XFlame = true } :: Types.Context)
	end
	return true
end

const function selected(boss, quests)
	-- Dedicated routes and amulet handling are owned by #139 for explicitly enabled bosses.
	if (boss.Key == "KingBeetle" or boss.Key == "TunnelBear") and Config.State[boss.Config] then return false end
	if boss.Name == "Coconut Crab" and (State.Bees or 0) < 35 then return false end
	if boss.Field and not Field.FieldNames[boss.Field] then return false end
	return Config.Values[boss.Config] or Combat.QuestMob(boss.Name, quests)
end

Manager.Add("combat", function(context)
	const data = if Config.State.rbc_enabled then Remotes.Cache() else nil
	const rbc = if data and data.RoboChallenges then data.RoboChallenges.ActiveChallenge else nil
	if
		Config.State.rbc_enabled
		and rbc
		and rbc.RoundState
		and rbc.RoundState ~= "Complete"
		and rbc.RoundState ~= "Lost"
	then
		return true
	end
	local quests
	if Config.State.quest_enabled and Config.State.quest_mobs then
		Quests.Refresh()
		quests = Quests.State.Priority
	end
	-- Finish a fight already targeting this player before walking to another spawn.
	for _, boss in Combat.Bosses do
		const model = (Items :: any)[boss.Key] :: Model?
		if alive(model) and selected(boss, quests) then
			waitingFor = nil
			attempts[boss.Spawner] = os.clock()
			if fight(boss.Name, model, context, boss.Field) then
				return false
			end
			if context.Cancelled or State.Humanoid.Health <= 0 then return false end
		end
	end
	const position = State.Root.Position
	for model in Items.Mob or {} do
		if not model:IsA("Model") or not alive(model) then
			continue
		end
		const target = model:FindFirstChild("Target")
		if not target or not target:IsA("ObjectValue") or not target.Value then continue end
		if target.Value ~= State.Character and target.Value ~= require("@s/services").LocalPlayer then continue end
		const name = mob_name(model)
		const key = Combat.MobConfig(name)
		if not key or not (Config.Values[key] or Combat.QuestMob(name, quests)) then
			continue
		end
		const part = root(model)
		if not part then
			continue
		end
		const field = Field.Find(part.Position)
		if field ~= State.FieldName and (position - part.Position).Magnitude > 100 then
			continue
		end
		if fight(name, model, context, field) then
			return false
		end
	end
	if Config.State.aphid or (Config.State.quest_mobs and Combat.QuestMob("Aphid", quests)) then
		for model, aphid in Items.Aphid or {} do
			if
				model:IsA("Model")
				and alive(model)
				and (aphid.Field == State.FieldName or (position - aphid.Root.Position).Magnitude < 100)
			then
				if fight("Aphid", model, context, aphid.Field) then
					return false
				end
			end
		end
	end
	if context.Cancelled then return false end
	const now = os.clock()
	if waitingFor then
		for _, boss in Combat.Bosses do
			if boss.Spawner == waitingFor and now < waitUntil and selected(boss, quests) and readTimer(waitingFor) ~= false then
				return false
			end
		end
		waitingFor = nil
	end
	if now < nextCheck then return true end
	nextCheck = now + 1
	const spawners = workspace:FindFirstChild("MonsterSpawners")
	if not spawners then return true end
	for _, boss in Combat.Bosses do
		if not selected(boss, quests) then continue end
		const last = attempts[boss.Spawner]
		if last and now - last < RETRY_SECONDS then continue end
		const spawner = spawners:FindFirstChild(boss.Spawner)
		if not spawner or not spawner:IsA("BasePart") or readTimer(boss.Spawner) ~= true then continue end
		attempts[boss.Spawner] = now
		if State.Console then State.Console.Status(true, "正在前往", translate(boss.Name)) end
		const arrived = Movement.Move(spawner.Position, boss.Name)
		if context.Cancelled or not Config.State.autofarm or State.Humanoid.Health <= 0 then return false end
		attempts[boss.Spawner] = os.clock()
		if arrived then
			-- Give the game's monster and Target instances time to appear.
			waitingFor = boss.Spawner
			waitUntil = os.clock() + SPAWN_WAIT
			return false
		end
	end
	return true
end, { "Passive" })

const extra = { "aphid", "ladybug", "beetle", "mantis", "spider", "scorpion", "werewolf" }
const function refresh()
	table.clear(attempts)
	waitingFor = nil
	nextCheck = 0
	local enabled = Config.State.king_beetle
		or Config.State.tunnel_bear
		or Config.State.crab
		or Config.State.snail
		or (Config.State.quest_enabled and Config.State.quest_mobs)
	for _, key in extra do enabled = enabled or Config.Values[key] end
	Manager.Cancel("combat", enabled, State.Task1, "Cancelled", true)
end

refresh()
for _, boss in Combat.Bosses do
	Config.Subscribe(boss.Config, refresh)
end
for _, key in extra do Config.Subscribe(key, refresh) end
Config.Subscribe("quest_enabled", refresh)
Config.Subscribe("quest_mobs", refresh)
return nil
