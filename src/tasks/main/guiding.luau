const Config = require("@s/core/config")
const StateConfig = Config.State
const Manager = require("@s/core/manager")

const State = require("@s/state")
const Stars = require("@s/listeners/state").Items.Guiding

const Field = require("@s/movement/field")
const FieldAvailable = require("@s/features/field_available")

const function get_field(): string?
	const pos = State.Root.Position
	local best: string?
	local best_distance = math.huge

	for star, info in Stars do
		if type(star) ~= "string" then
			if not star.Parent then
				Stars[star] = nil
				continue
			end
			info.Position = star.Position
			info.Field = Field.Find(star.Position)
		end

		const field = info.Field
		if not field or StateConfig.guidingfieldsbl[field] or not FieldAvailable(field) then
			continue
		end

		if field == State.FieldName then
			return field
		end

		const distance = if info.Position then (info.Position - pos).Magnitude else math.huge
		if not best or distance < best_distance then
			best, best_distance = field, distance
		end
	end

	return best
end

Manager.Add("guiding", function()
	if not StateConfig.guiding then return true end
	const field = get_field()
	if not field then
		return true
	end

	if field ~= State.FieldName then
		Field.Set(field, true, true)
	end

	const console = assert(State.Console)
	console.Status(true, `正在跟随指引之星采集 {require("@s/utils/zhCN").Option(field)}`)
	return "farm"
end)

const function refresh()
	Manager.Cancel("guiding", StateConfig.guiding, State.Task1, "Cancelled", true)
end

refresh()
Config.OnChange("guiding", refresh)
Config.Subscribe("guidingfieldsbl", refresh)
return nil
