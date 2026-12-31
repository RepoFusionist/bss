const Types = require("@s/types")
const Config = require("@s/core/config")
const State = require("@s/state")
const Remotes = require("@s/remotes")
const Rules = require("@s/features/amulet_rules")

-- The reward event and the post-fight cache can describe the same offer.
-- Keep one decision per group so a different reward cannot rearm the fallback.
local offer_id = 0
const handled: { [string]: { Key: string, At: number } } = {}

const function respond(group, reward: Types.AmuletData, decision: boolean?)
	if State.Paused or State.Active == false then return end
	const epoch = State.PauseEpoch
	if decision == nil then
		offer_id += 1
		return
	end
	const description = Remotes.Amulets.ModsDescription(reward)
	const key = reward.Type .. ":" .. description
	const previous = handled[group.Key]
	const now = os.clock()
	-- A king beetle fight can be followed by 60 s of looting before the cache check.
	if previous and previous.Key == key and now - previous.At < (if group.Key == "kb" then 120 else 2) then
		return
	end
	handled[group.Key] = { Key = key, At = now }
	offer_id += 1
	const id = offer_id
	if decision then
		Remotes.Event.ClientAcceptAmulet(group.Group, reward.Type, description)
		if group.Key == "star" then
			Config.Set("star_amulet", false)
		end
	else
		Remotes.Event.ClientRejectAmulet(group.Group, reward.Type)
	end
	if group.Key == "star" then
		Config.RunAction("star_amulet_refresh")
	end
	task.delay(0.1, function()
		if id == offer_id and not State.Paused and State.Active ~= false and epoch == State.PauseEpoch then
			Remotes.RewardsPopUp.Close()
		end
	end)
end

const function Offer(rewards: { Types.AmuletData }, amulets: { [string]: Types.AmuletData? }?)
	if State.Paused or State.Active == false then return end
	const group, reward, decision = Rules.Offer(rewards, amulets or Remotes.Cache().Amulets)
	if not group or not reward then
		offer_id += 1
		return
	end
	if group.Key == "star" then
		Rules.ClearRoll()
	end
	respond(group, reward, decision)
end

const function CheckKingBeetle()
	const data = Remotes.Cache()
	for _, reward in data.IncomingAmulets or {} do
		if type(reward) ~= "table" or type(reward.Type) ~= "string" or type(reward.Mods) ~= "table" then
			continue
		end
		const group = Rules.Group(reward.Type)
		if group and group.Key == "kb" then
			const old = if data.Amulets then data.Amulets[group.Group] else nil
			respond(group, reward, Rules.Decision(reward, old))
			return
		end
	end
end

return { Offer = Offer, CheckKingBeetle = CheckKingBeetle }
