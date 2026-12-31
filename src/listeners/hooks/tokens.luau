const Types = require("@s/types")
const StateConfig = require("@s/core/config").State

const State = require("@s/state")
const Context = State.Context
const Manager = require("@s/core/manager")

const FindField = require("@s/movement/field").Find
const BearMorphIcons = require("@s/utils/constants/bear_morph")

const AbilityTokens = require("@s/utils/constants/priority/duped")
const PriorityTokens = require("@s/utils/constants/priority/tokens")
const CheckRange = require("@s/tasks/farm/utils/check_range")

const StateHooks = require("@s/listeners/state")
const Hooks = StateHooks.List
const Items = StateHooks.Items

const Fields = Items.Field
const Priority = require("@s/features/token_priority")
const TokensIdMap = Items.TokensIdMap
const TaskPrioTokens = Items.TaskPrioTokens

const token_names: { [string]: string? } = {}
for _, list in { AbilityTokens, PriorityTokens.Ability, PriorityTokens.Loot, PriorityTokens.Treats } do
	for _, token in list do
		token_names[`rbxassetid://{token.Icon}`] = token.Name
		token_names[`http://www.roblox.com/asset/?id={token.Icon}`] = token.Name
	end
end

const icon_to_morph: { [string]: boolean? } = {}
for _, icon in BearMorphIcons do
	icon_to_morph[icon] = true
end

const item_icons: { [string]: boolean? } = {}
for _, decal in require("@s/services").ReplicatedStorage.EggTypes:GetChildren() do
	if decal:IsA("Decal") then
		item_icons[decal.Texture] = true
	end
end

const buff_tokens: { read [string]: string? } = {
	["rbxassetid://1629649299"] = "Focus",
	["rbxassetid://1472256444"] = "Baby Love",
	["rbxassetid://4097473201"] = "Dark Heat",
	["http://www.roblox.com/asset/?id=253828517"] = "Melody",
	["http://www.roblox.com/asset/?id=4528208186"] = "Flame Fuel",
	["rbxassetid://8173559749"] = "Precision",
	["rbxassetid://1442859163"] = "Red Boost",
	["rbxassetid://1442863423"] = "Blue Boost",
}


const Events = require("@s/remotes").Events
const event = if Events and Events.CollectibleEvent then Events.CollectibleEvent.OnClientEvent else nil
local func: ((...any) -> ...any)?
local original: (...unknown) -> ...unknown = function() end
local installed = false

const ok, connections = pcall(function()
	return if type(getconnections) == "function" and event then getconnections(event) else nil
end)
if ok and type(connections) == "table" then
	for _, connection in connections do
		if type(connection) == "table" and type(connection.Function) == "function" then
			func = connection.Function
			break
		end
	end
end

const function on_event(name: string, t: unknown): ...unknown
	if name == "Spawn" then
		if type(t) ~= "table" then
			return original(name, t)
		end
		const data = t :: Types.TokenSpawnData
		const dur, pos, id, icon = data.Dur, data.Pos, data.ID, data.Icon
		const rainbow = data.Rainbow

		if
			type(id) ~= "number"
			or id ~= id
			or id == math.huge
			or typeof(pos) ~= "Vector3"
			or dur ~= nil and (type(dur) ~= "number" or dur <= 0 or dur ~= dur or dur == math.huge)
		then
			return original(name, data)
		end

		-- BSS omits Dur for permanent collectibles; keep a bounded fallback if no Destroy arrives.
		local remaining = if type(dur) == "number" then dur else 300
		if type(data.SpawnTime) == "number" and data.SpawnTime == data.SpawnTime and data.SpawnTime < math.huge then
			const server_now = workspace:GetServerTimeNow()
			remaining -= math.max(server_now - data.SpawnTime, 0)
		end
		if remaining <= 0 then
			Priority.Clear(TokensIdMap, id)
			return original(name, data)
		end
		Priority.Clear(TokensIdMap, id)

		const field = FindField(pos) or "None"
		const field_bucket = Fields[field]

		if field_bucket then
			local bucket1: { [number]: any } = field_bucket.Token
			local bucket2: { [number]: any }?
			local value: any = pos

			if Priority.Honey(icon) then
				bucket1 = field_bucket.TreatToken
			elseif Priority.Category(icon) == "Token Link" then
				bucket1 = field_bucket.TokenLink
			elseif rainbow then
				bucket1 = field_bucket.PriorityToken
				bucket2 = field_bucket.Sticker
			elseif icon_to_morph[icon] then
				bucket1 = field_bucket.PriorityToken
			else
				const buff_name = buff_tokens[icon] or Priority.Buff(icon)
				local token_name = token_names[icon]

				if token_name and (StateConfig.priority_tokens[token_name] or TaskPrioTokens[token_name]) then
					bucket1 = field_bucket.PriorityToken
				elseif buff_name then
					bucket1 = field_bucket.BuffToken
					value = { Pos = pos, Name = buff_name }
				end

				if item_icons[icon] then
					bucket2 = field_bucket.ItemToken
				end
			end

			bucket1[id] = value
			if bucket2 then
				bucket2[id] = pos
			end

			field_bucket.Categories[id] = pos
			TokensIdMap[id] = {
				Category = Priority.Category(icon, rainbow),
				Honey = Priority.Honey(icon),
				Bucket3 = field_bucket.Categories,
				End = os.clock() + remaining,
				Bucket1 = bucket1,
				Bucket2 = bucket2,
			}

			-- stop walking to a random flower when there is a token to collect
			const t2 = State.Task2
			if
				t2
				and t2.Name == "flower"
				and field == State.FieldName
				and (bucket1 ~= field_bucket.TreatToken or not StateConfig.ignore_honey_tokens and StateConfig.honey_tokens)
				and not StateConfig.balloons
				and not StateConfig.marks
				and CheckRange(pos, Context.Origin, Context.Range)
			then
				Manager.CancelTask2("token")
			end
		end

		if not StateConfig.hide_tokens or StateConfig.hide_honey_tokens and not Priority.Honey(icon) then
			return original(name, data)
		end
	elseif name == "Collect" or name == "Destroy" then
		local id: number?
		if type(t) == "number" then
			id = t
		elseif type(t) == "table" then
			id = (t :: Types.TokenCollectData).ID
		end
		Priority.Clear(TokensIdMap, id)
	end

	if name ~= "Spawn" then
		return original(name, t)
	end
end

if func and type(hookfunction) == "function" and type(newcclosure) == "function" then
	const hooked, previous = pcall(hookfunction, func, newcclosure(on_event))
	if hooked and type(previous) == "function" then
		original = previous
		Hooks[func] = true
		installed = true
	end
end
if not installed and event and type(event.Connect) == "function" then
	const connected, listener = pcall(event.Connect, event, function(name, data)
		on_event(name, data)
	end)
	if connected and listener then
		require("@s/core/listeners").Add("collectible_tokens", listener)
	end
end
return true
