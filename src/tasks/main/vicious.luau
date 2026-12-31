const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const Settings = Config.State
const State = require("@s/state")
const Field = require("@s/movement/field")
const Items = require("@s/listeners/state").Items
const Movement = require("@s/movement")
const Daily = require("@s/features/vicious_daily")
const Listeners = require("@s/core/listeners")
const Events = require("@s/remotes").Events
const Types = require("@s/types")

type Target = { part: BasePart, field: string, dormant: boolean }
local last: Target?
local lootUntil = 0
local seeking: BasePart?
local started = 0
const retryAt = setmetatable({} :: { [BasePart]: number? }, { __mode = "k" })

local monsterEvent = Events:FindFirstChild("ServerMonsterEvent")
if monsterEvent then
Listeners.Add("viciousKills", monsterEvent.OnClientEvent:Connect(function(data: Types.MonsterEventData)
	if data.Action ~= "Kill" or type(data.MonsterType) ~= "string"
		or not string.find(data.MonsterType, "Vicious Bee", 1, true) then return end
	if last and State.Root and Field.Find(State.Root.Position) == last.field then
		lootUntil = os.clock() + 6
	end
	Daily.Record()
end))
end

const function target(part: Instance?, dormant: boolean): Target?
	if not part or not part.Parent or not part:IsA("BasePart") then return nil end
	if (retryAt[part] or 0) > os.clock() then return nil end
	const field = Field.Find(part.Position)
	if not field then return nil end
	return { part = part, field = field, dormant = dormant }
end

const function choose(quest_only: boolean): Target?
	const daily = not quest_only and Settings.vicious_daily and Daily.Claimed()
	const v = Items.Vicious
	if v then
		if not v.Instance.Parent then return nil end
		if quest_only then return target(v.Root, false) end
		if v.Lvl < Settings.vicious_min or v.Lvl > Settings.vicious_max
			or (Settings.vicious_gifted and not v.Gifted)
			or (daily and not (v.Gifted and Settings.vicious_ignore)) then return nil end
		return target(v.Root, false)
	end
	-- Thorns do not expose level or gifted status until activation.
	if daily and not Settings.vicious_ignore then return nil end
	const particles = workspace:FindFirstChild("Particles")
	const thorns = particles and particles:FindFirstChild("WTs")
	return target(thorns and thorns:FindFirstChild("WaitingThorn"), true)
end

const function requested(): boolean
	return require("@s/features/quests").Wants("Vicious Bee")
end

Manager.Add("vicious", function(context)
	const now = os.clock()
	const loot = last
	if loot and now < lootUntil and Field.Find(State.Root.Position) == loot.field then
		Field.Set(loot.field)
		context.LootOnly = true
		context.NoFarm = true
		context.SkipFlower = true
		context.SkipConvert = true
		context.SkipSprinklers = true
		context.SkipMats = true
		return "farm"
	end
	lootUntil = 0
	if not Settings.vicious and not requested() then return true end
	const bee = choose(not Settings.vicious)
	last = bee
	if not bee then
		seeking = nil
		return true
	end
	if bee.dormant or Field.Find(State.Root.Position) ~= bee.field then
		if seeking ~= bee.part then
			seeking, started = bee.part, now
		elseif now - started > 30 then
			retryAt[bee.part] = now + 45
			seeking, last = nil, nil
			return true
		end
	else
		seeking = nil
	end

	Field.Set(bee.field)
	const console = assert(State.Console)
	console.Status(true, if bee.dormant then "正在唤醒凶恶蜜蜂" else "正在挑战凶恶蜜蜂",
		require("@s/utils/zhCN").Option(bee.field))
	context.SkipConvert = true
	context.SkipSprinklers = true
	context.SkipMats = true
	context.SkipMask = true
	context.Origin = bee.part.Position
	context.Range = if bee.dormant then 10 else 30
	if bee.dormant and Field.Find(State.Root.Position) == bee.field then
		Movement.FarmParticle(bee.part.Position, 4)
		return false
	end
	return "farm"
end)

const function refresh()
	if not Settings.vicious then
		last, seeking, lootUntil = nil, nil, 0
	end
	Manager.Cancel("vicious", Settings.vicious or (Config.State.quest_enabled and Config.State.quest_mobs), State.Task1, "Cancelled", true)
end

Config.Subscribe("vicious", refresh)
refresh()
Config.Subscribe("quest_enabled", refresh)
Config.Subscribe("quest_mobs", refresh)
return nil
