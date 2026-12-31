const Manager = require("@s/core/manager")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State

const Remotes = require("@s/remotes")
const InRound = require("@s/features/rbc").InRound
const Field = require("@s/movement/field")

Manager.Add("planter_field", function()
	if InRound(Remotes.Cache()) then
		return true
	end
	const any_planter = StateConfig.planters_method == "Nectar"
	const name = StateConfig.planters_manual_planter1_planter

	for _, planter in Remotes.GetPlanters() do
		const data = Remotes.PlanterTypes[planter.Type]

		if planter.GrowthPercent < 1 and data and (any_planter or data.DisplayName == name) then
			const field = Field.Find(planter.Pos)

			if field then
				if field ~= State.FieldName then
					Field.Set(field, true, true)
				end

				const console = assert(State.Console)
				console.Status(true, `正在采集 {field} ({data.DisplayName})`)
				return "farm"
			end
		end
	end

	return true
end)

return nil
