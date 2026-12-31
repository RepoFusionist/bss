const Manager = require("@s/core/manager")
const Quests = require("@s/features/quests")
const StateRBC = require("@s/features/rbc").State

const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const Player = Services.LocalPlayer

const MemoryMatch = require("@s/features/memory_match")


const Dialog = Player.PlayerGui.ScreenGui.NPC
const DoDialog = require("@s/features/dialog").Run

const STALL_COOLDOWN = 15
local next_dialog = 0

Manager.Add("menus", function(context)
	--[[ const pos = State.Root.Position
	if
		min
		and max
		and pos.X >= min.X
		and pos.X <= max.X
		and pos.Y >= min.Y
		and pos.Y <= max.Y
		and pos.Z >= min.Z
		and pos.Z <= max.Z
		and antchallenge(context, min, max)
	then
		return true
	end ]]

	if Dialog.Visible then
		if os.clock() >= next_dialog then
			Quests.Reset()
			const ok = DoDialog()

			if Context.Cancelled then
				return false
			end

			task.wait(0.25)
			if not ok then
				next_dialog = os.clock() + STALL_COOLDOWN
			end
		end
	else
		next_dialog = 0
	end

	return require("@s/features/match_board").Handle(MemoryMatch, context)
end)

Manager.EnabledTasks.menus = true
return nil
