-- This belongs to one running instance. Never serialize pause as a setting or
-- toggle an option to make its worker stop.
const State = require("@s/state")
const Tasks = require("@s/core/tasks")
const Items = require("@s/listeners/state").Items
const Websocket = require("@s/integrations/websocket")
const Dashboard = require("@s/integrations/dashboard")
const Face = require("@s/movement/face")
const Quests = require("@s/features/quests")

local switching = false

const function safe(fn: () -> ())
	const ok, err = pcall(fn)
	if not ok then warn("暂停或恢复任务时发生错误", err) end
end

const function release()
	const humanoid = State.Humanoid
	const gyro = State.Gyro
	if gyro then
		State.Gyro = nil
		safe(function() gyro:Destroy() end)
		safe(function() humanoid.AutoRotate = true end)
	end
	safe(Face.Release)
	if humanoid and humanoid.Health > 0 then
		humanoid:Move(Vector3.zero, false)
	end
end

const function Set(paused: boolean): boolean
	if not State.Active or switching or paused == State.Paused then return State.Paused end
	switching = true
	State.Paused = paused
	if paused then
		State.PauseEpoch += 1
		State.Context.Cancelled = true
		State.Context.Cancelled2 = true
		Tasks.Suspend()
		State.Task1, State.Task2, State.Status, State.StopDig = nil, nil, nil, nil
		Items.PuffshroomLooting, Items.SproutLooting = nil, nil
		Items.PuffshroomCurrent, Items.SproutCurrent = nil, nil
		table.clear(Items.TaskPrioTokens)
		safe(release)
		safe(Websocket.Close)
		safe(Dashboard.Close)
	else
		-- The player may have moved, died or completed a quest by hand.
		table.clear(State.Context)
		safe(Quests.Reset)
		Tasks.Resume()
		if State.Active then
			safe(Websocket.Connect)
			safe(Dashboard.Connect)
		end
	end
	switching = false
	return State.Paused
end

return { Set = Set }
