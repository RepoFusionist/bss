const Types = require("@s/types")
const Modals = require("@s/ui_modals")

const Config = require("@s/core/config")
const StateConfig = Config.State
const OnChange = Config.OnChange

return function(library: Types.UI)
	const function update_title(value: Config.ConfigValue?)
		library.SetTitle(if type(value) == "string" then value else nil)
	end

	OnChange("window_title", update_title)
	update_title(StateConfig.window_title)

	const function update_scale(value: Config.ConfigValue?)
		if type(value) == "number" then
			library.SetScale(value)
		end
	end

	OnChange("window_scale", update_scale)
	if StateConfig.window_scale ~= 1 then
		update_scale(StateConfig.window_scale)
	end

	const function update_background(value: Config.ConfigValue?)
		library.SetBackground(if type(value) == "string" then value else "")
	end

	OnChange("window_background", update_background)
	update_background(StateConfig.window_background)

	const function update_mobile_toggle(value: Config.ConfigValue?)
		library.SetMobileToggle(value == true)
	end

	OnChange("mobile_toggle", update_mobile_toggle)
	update_mobile_toggle(StateConfig.mobile_toggle)

	if StateConfig.mobile_toggle and StateConfig.start_minimized then
		library.Main.Visible = false
	end

	OnChange("duped_tokens_open", function()
		Modals.DupedTokens(library)
	end)

	OnChange("smiley_open", function()
		Modals.Smiley(library)
	end)

	OnChange("priority_tokens_open", function()
		Modals.PriorityTokens(library)
	end)

	OnChange("farm_priorities_open", function()
		Modals.FarmPriorities(library)
	end)

	OnChange("quest_bear_priority_open", function()
		Modals.BearPriorities(library)
	end)

	OnChange("blooms_open", function()
		Modals.Blooms(library)
	end)

	OnChange("petals_open", function()
		Modals.Petals(library)
	end)

	OnChange("lobs_open", function()
		Modals.Lobs(library)
	end)

	OnChange("memorymatch_bl_open", function()
		Modals.MemoryMatch(library, "blacklist")
	end)

	OnChange("memorymatch_rare_open", function()
		Modals.MemoryMatch(library, "rare")
	end)

	OnChange("hive_rj_slots_open", function()
		Modals.Hive(library, "jelly")
	end)

	OnChange("hive_mutations_slots_open", function()
		Modals.Hive(library, "mutations")
	end)

	OnChange("rbc_beepriority_open", function()
		Modals.RBC(library, "bees")
	end)
	OnChange("rbc_upgrades_open", function()
		Modals.RBC(library, "upgrades")
	end)
	OnChange("bqs_buy_open", function()
		Modals.Shop(library)
	end)
	OnChange("rbc_materials_open", function()
		Modals.Materials(library, true)
	end)
	OnChange("item_intervals_open", function()
		Modals.Materials(library)
	end)
	OnChange("materials_open", function()
		Modals.Materials(library)
	end)

	OnChange("planters_rewards_open", function()
		Modals.PlanterRewards(library)
	end)
	for _, group in require("@s/utils/constants/amulets").Groups do
		local id = if group.Key == "star" then "star_amulet_open" else "amulet_" .. group.Key .. "_open"
		OnChange(id, function()
			Modals.Amulets(library, group.Key)
			if group.Key == "star" then Config.RunAction("star_amulet_refresh") end
		end)
	end
	OnChange("sticker_stacker_open", function()
		Modals.Stickers(library, "stacker")
	end)

	OnChange("sticker_discard_open", function()
		Modals.Stickers(library, "discard")
	end)

	OnChange("bqs_del_open", function()
		Modals.Beequips(library)
	end)

	OnChange("changelogs_open", function()
		Modals.Changelogs(library)
	end)
end
