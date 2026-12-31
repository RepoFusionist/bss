const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")

const GetField = require("@s/listeners/get_item_field")
const Items = require("@s/listeners/state").Items
const Bucket = Items.DupedSmiley

const Smiley = require("@s/utils/constants/smiley")
const BearMorphIcons = require("@s/utils/constants/bear_morph")

const GetBuffInfo = require("@s/remotes").GetBuffInfo

const FarmDuped = require("@s/tasks/farm/duped/farm")

const BUFF_MAP: { read [string]: string? } = {
	scorching = "Scorching Star Aura",
	inspire = "Inspire",
	focus = "Focus",
	haste = "Haste",
	red = "Red Boost",
	blue = "Blue Boost",
	white = "White Boost",
}

const ACTIVE_BUFF: { read [string]: string? } = {
	love = "Baby Love",
	melody = "Melody",
}

const MARK_TYPE: { read [string]: Types.MarkType? } = {
	honey_marks = "Honey",
	pollen_marks = "Pollen",
	precise_marks = "Precise",
	festive_mark = "Festive",
}

Manager.Add("duped_smiley", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.duped_smiley = nil
		return false
	end

	local all_conditions_met = true
	if Config.State.smiley then
		for _, condition in Smiley do
			const value = condition.value
			if not Config.Values[`smiley_{value}`] then
				continue
			end

			const active_buff = ACTIVE_BUFF[value]
			const stack_buff = BUFF_MAP[value]
			const mark_type = MARK_TYPE[value]

			if value == "morph" then
				for morph in BearMorphIcons do
					if GetBuffInfo(morph) then
						all_conditions_met = false
						break
					end
				end

				if not all_conditions_met then
					break
				end
			elseif active_buff then
				if not GetBuffInfo(active_buff) then
					all_conditions_met = false
					break
				end
			elseif stack_buff then
				const min = Config.Values[`smiley_{value}_min`]
				if type(min) ~= "number" then
					continue
				end

				local _, combo = GetBuffInfo(stack_buff)
				if not combo or combo < min then
					all_conditions_met = false
					break
				end
			elseif value == "marks" or mark_type then
				const min = if value == "festive_mark" then 1 else Config.Values[`smiley_{value}_min`]
				if type(min) ~= "number" then
					continue
				end

				local count = 0
				const field = require("@s/state").FieldName
				for i, data in Items.Mark do
					if field and (not mark_type or data.Type == mark_type) and GetField(data.Position, data, Items.Mark, i) == field then
						count += 1
						if count >= min then
							break
						end
					end
				end

				if count < min then
					all_conditions_met = false
					break
				end
			elseif value == "duped" then
				local count = 0

				for _ in Items.DupedIdMap do
					count += 1
				end

				if count < Config.State.smiley_duped_min then
					all_conditions_met = false
					break
				end
			end
		end
	end

	const farmed = FarmDuped(context, Bucket, function(_, data)
		return not all_conditions_met and data.End - os.clock() > 6
	end)

	return farmed and not context.Cancelled and not context.Cancelled2
end, { "NoFarm" })
return nil
