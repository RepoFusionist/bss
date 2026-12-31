const OnChange = require("@s/core/config").OnChange
const BeequipsToggle = require("@s/listeners/hooks/beequips")
const WaxPredictorToggle = require("@s/listeners/hooks/wax_predictor")

OnChange("bq_real_pot", BeequipsToggle)
OnChange("bq_wax_predictor", WaxPredictorToggle)

const Config = require("@s/core/config")
const Remotes = require("@s/remotes")
const Amulets = require("@s/features/amulet_rules")
const Services = require("@s/services")

const function refresh_rolls()
	const data = Remotes.Cache()
	const honey = Amulets.Honey(data, Services.LocalPlayer)
	const gifted = Remotes.StatTools.GetDiscoveredGiftedTypesCount(data)
	const generators = Amulets.Generators(workspace.Toys)
	const double = Config.State.star_amulet_double
	const generator = Amulets.ChooseGenerator(generators, gifted, honey, double)
	const rolls = Amulets.Rolls(generator, honey, double)
	const update = Config.GetUpdateEvent("star_amulet_rolls")
	if update then
		update(`可用抽取次数：{rolls}`)
	end
end

Config.OnChange("star_amulet_refresh", refresh_rolls)
Config.Subscribe("star_amulet_double", function()
	refresh_rolls()
end)

return true
