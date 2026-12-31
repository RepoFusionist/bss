const State = require("@s/state")
const list: { [string]: thread? } = {}
-- Restart long-lived workers at their entry point. Resuming a yielded action
-- would reuse obsolete targets, offers or pending input from before the pause.
type Worker = () -> ()
const restartable: { [string]: boolean } = {
	farm = true, autodig = true, face = true, stall = true, claim_hive = true,
	home = true, planter_timers = true, boss_timers = true, webhook = true,
}
const workers: { [string]: Worker? } = {}
local deferred: { [string]: Worker? } = {}

const function Cancel(name: string)
	deferred[name] = nil
	workers[name] = nil
	const t = list[name]
	if t then
		pcall(task.cancel, t)
		list[name] = nil
	end
end

const function Add<R...>(name: string, fn: () -> R...)
	Cancel(name)
	-- Keep passive expiry running so that old drops cannot be collected on resume.
	if State.Paused and name ~= "items" then
		if restartable[name] then deferred[name] = fn :: Worker end
		return
	end
	if restartable[name] then workers[name] = fn :: Worker end

	const t = coroutine.create(function()
		const identity = getthreadidentity()

		const ok, err = xpcall(function()
			fn()
			return nil
		end, function(message)
			return debug.traceback(tostring(message), 2)
		end)

		setthreadidentity(identity)

		if list[name] == coroutine.running() then
			list[name] = nil
			workers[name] = nil
		end

		if not ok then
			const notify = assert(State.Notify)
			notify("任务失败", `{name}: {err}`, { Type = "error", Persistent = true })
		end
	end)

	list[name] = t
	task.spawn(t)
end

const function Get(name: string): thread?
	return list[name]
end

const function CancelAll()
	table.clear(deferred)
	for name in list do
		Cancel(name)
	end
end

const function Suspend()
	for name in list do
		if name == "items" then continue end
		const worker = workers[name]
		Cancel(name)
		-- One-shot tests and old network connections must never be replayed.
		if worker then deferred[name] = worker end
	end
end

const function Resume()
	if not State.Active or State.Paused then return end
	const pending = deferred
	deferred = {}
	for name, worker in pending do
		if worker and not list[name] and State.Active then Add(name, worker) end
	end
end

return {
	Add = Add,
	Get = Get,
	Cancel = Cancel,
	CancelAll = CancelAll,
	Suspend = Suspend,
	Resume = Resume,
}
