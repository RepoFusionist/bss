const State = require("@s/state")
const Context = State.Context

const StateConfig = require("@s/core/config").State
const Listeners = require("@s/core/listeners")
const Heartbeat = require("@s/services").RunService.Heartbeat

const Manager = require("@s/core/manager")
const EnabledTasks = Manager.EnabledTasks

const Puffshrooms = require("@s/features/puffshrooms")
const Read = require("@s/features/puff_reader").Read

const Items = require("@s/listeners/state").Items
const Bucket = Items.Puffshroom
local folder: Instance?

const function added(instance: Instance)
	if not folder or instance.Parent ~= folder or not instance:IsA("Model") then return end
	const old = Bucket[instance]
	const data = Read(instance, old)
	if not data then
		Bucket[instance] = nil
		return
	end
	Bucket[instance] = data
	EnabledTasks.puffshrooms = true
	if old and old.Level == data.Level and old.Rarity == data.Rarity and old.Field == data.Field then
		return
	end

	const t1 = State.Task1
	if Items.PuffshroomLooting or not t1 then
		return
	end

	const current = Items.PuffshroomCurrent
	const current_data = if current then Bucket[current] else nil
	const prio = Manager.Priorities.puffshrooms

	if
		(
			t1.Name ~= "puffshrooms" and prio and prio < t1.Priority
			or t1.Name == "puffshrooms" and current_data and Puffshrooms.Prefer(data, current_data)
		) and Puffshrooms.IsAllowed(data)
	then
		Items.PuffshroomCurrent = nil
		Context.Cancelled = true
	end
end

const function removed(instance: Instance)
	Bucket[instance] = nil
end

const function bind(nextFolder: Instance?)
	if nextFolder == folder then return end
	Listeners.Disconnect("puffshrooms1")
	Listeners.Disconnect("puffshrooms2")
	table.clear(Bucket)
	folder = nextFolder
	if nextFolder then
		Listeners.Add("puffshrooms1", nextFolder.ChildAdded:Connect(added))
		Listeners.Add("puffshrooms2", nextFolder.ChildRemoved:Connect(removed))
	end
end

-- Replication may deliver the container, stem, metadata and labels in separate frames.
-- Refresh just this folder once a second, never the entire scene.
local next_scan = 0
const function scan()
	if os.clock() < next_scan then return end
	next_scan = os.clock() + 1
	const happenings = workspace:FindFirstChild("Happenings")
	const puffs = happenings and happenings:FindFirstChild("Puffshrooms")
	bind(puffs)
	if puffs then
		for _, instance in puffs:GetChildren() do
			added(instance)
		end
	end
end

return function()
	const enabled = StateConfig.puffs_enabled or StateConfig.quest_enabled and StateConfig.quest_puffs
	if enabled then
		if not Listeners.Get("puffshrooms_scan") then
			Listeners.Add("puffshrooms_scan", Heartbeat:Connect(scan))
		end
		next_scan = 0
		scan()
	else
		Listeners.Disconnect("puffshrooms_scan")
		bind(nil)
		table.clear(Bucket)
		table.clear(Items.PuffshroomSpore)
	end

	Items.PuffshroomCurrent = nil
	Items.PuffshroomLooting = nil
	Manager.Cancel("puffshrooms", enabled, State.Task1, "Cancelled", true)
end
