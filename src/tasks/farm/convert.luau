const Types = require("@s/types")
const Manager = require("@s/core/manager")
const StateConfig = require("@s/core/config").State

const Remotes = require("@s/remotes")
const Cache = Remotes.Cache

const Shops = require("@s/movement/shops")
const FindField = require("@s/movement/field").Find
const Boosts = require("@s/features/boosts")
const Move = require("@s/movement").Move

const InstantConvert = require("@s/features/instant_convert")
const Materials = require("@s/features/materials").Run
const Equip = require("@s/features/equipment").Equip

const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const WaitWhile = Services.WaitWhile
const RunService = Services.RunService
const Player = Services.LocalPlayer
const Items = require("@s/listeners/state").Items

const bag_blocked = Boosts.BagWatch()
local lastfull: number?
local gather_start: number?
const function get_bag_percentage(): number
	const percentage = InstantConvert.GetBagPercentage()

	if StateConfig.convert_wait then
		const full_at = math.min(StateConfig.convert_honey_at, 95)

		if not lastfull and percentage >= full_at then
			lastfull = os.clock()
		elseif percentage < full_at then
			lastfull = nil
		end
	end

	return percentage
end

const function reset()
	State.Humanoid.Health = 0
	Player.CharacterAdded:Wait()
	Context.Cancelled = nil
	task.wait(1)
end

const function whirligig(times: Types.CacheNumberMap): boolean
	const spawn_pos = Player.SpawnPos.Value.Position
	const root = State.Root

	const now = workspace:GetServerTimeNow()
	const last = times["Whirligig"]

	if (not last or now - last > 180) and (spawn_pos - root.Position).Magnitude > 9 then
		Remotes.Event.PlayerActivesCommand({
			Name = "Whirligig",
		})

		const function fn()
			if Context.Cancelled or Context.Cancelled2 then
				return false
			end

			const dx = spawn_pos.X - root.Position.X
			const dz = spawn_pos.Z - root.Position.Z
			const distance = dx * dx + dz * dz
			return distance >= 81
		end

		if not WaitWhile(fn, 4) or Context.Cancelled or Context.Cancelled2 then
			return false
		end
	end

	return true
end

const function should_convert_balloon_with_bag(): boolean
	if not StateConfig.convert_balloon_bag then
		return false
	elseif not StateConfig.convert_balloon_bloat then
		return true
	end

	const tile = Remotes.GetBuffTile("Bubble Bloat")
	const bg = if tile then tile.Obj:FindFirstChild("BG") else nil
	const bar = if bg then bg:FindFirstChild("Bar") else nil
	return bar ~= nil and bar:IsA("Frame") and bar.Size.Y.Scale > 0.8
end

const function try_field_converter(
	cache: Types.ClientStatCache,
	times: Types.CacheNumberMap,
	bag_percentage: number,
	now: number,
	root: BasePart
): boolean
	const field = State.FieldName
	if not field or Remotes.GetBuffInfo("Festive Blessing") then
		return false
	end

	const eggs = cache.Eggs

	const snowflake = StateConfig.convert_snowflake
		and bag_percentage >= StateConfig.convert_snowflake_at
		and (eggs.Snowflake or 0) > 0
		and (not times["Snowflake"] or now - times["Snowflake"] > 3)
		and not Remotes.GetBuffInfo("Cool Breeze")

	const coconut = StateConfig.convert_coconut_stand
		and StateConfig.convert_coconut_use
		and bag_percentage >= StateConfig.convert_coconut_use_at
		and (eggs.Coconut or 0) > 0
		and (not times["Coconut"] or now - times["Coconut"] > 10)

	if not (snowflake or coconut) or FindField(root.Position) ~= field then
		return false
	end

	if snowflake then
		Remotes.Event.PlayerActivesCommand({ Name = "Snowflake" })
		times["Snowflake"] = now
		return true
	end

	if coconut then
		Remotes.Event.PlayerActivesCommand({ Name = "Coconut" })
		times["Coconut"] = now
		return true
	end

	return false
end

const function prepare_balloon(instant: boolean?, character: Model, times: Types.CacheNumberMap?): "balloon" | "restart"
	if
		instant
		and StateConfig.convert_honey_mask
		and not character:FindFirstChild("Honey Mask")
		and not Equip("Honey Mask")
	then
		return "restart"
	end

	if instant and StateConfig.convert_reset then
		reset()
	elseif instant and StateConfig.convert_instant and StateConfig.convert_allowed_instants.Whirligig then
		whirligig(times or Cache().PlayerActiveTimes)
	end

	return "balloon"
end

const function should_convert(
	instant: boolean?,
	converting: boolean?,
	rbc: boolean?
): ("honey" | "balloon" | "restart")?
	if Context.Cancelled or Context.Cancelled2 then
		return nil
	end

	-- gather timer: starts when we enter the farming field, resets when we leave it
	const in_field = State.FieldName ~= nil and FindField(State.Root.Position) == State.FieldName
	if in_field then
		if not gather_start then
			gather_start = os.clock()
		end
	elseif gather_start then
		gather_start = nil
	end

	const bag_percentage = get_bag_percentage()
	const cache = if instant then Cache() else nil
	const times = if cache then cache.PlayerActiveTimes else nil
	const now = workspace:GetServerTimeNow()

	if times then
		const micro = times["Micro-Converter"]
		const coconut = times["Coconut"]

		if micro and now - micro < 5 or coconut and now - coconut < 10 then
			return nil
		end
	end

	const character = State.Character
	const root = State.Root

	if cache and times and try_field_converter(cache, times, bag_percentage, now, root) then
		return nil
	end

	const stats = Player.CoreStats
	--a bag that takes no more pollen: neither a star nor a field boost earns anything now
	--only in a field, because the capacity shown elsewhere is many times smaller
	const blocked = StateConfig.convert_after_boost
		and FindField(root.Position) ~= nil
		and bag_blocked(stats.Pollen.Value, stats.Capacity.Value, os.clock())

	if
		instant
		and (
			Remotes.GetBuffInfo("Festive Blessing")
			or not blocked
				and (
					StateConfig.pop_star
						and (Remotes.GetBuffInfo("Pop Star Aura") or Remotes.GetBuffInfo("Tidal Surge"))
					or StateConfig.scorching and Remotes.GetBuffInfo("Scorching Star Aura")
					or StateConfig.gummy_star and Remotes.GetBuffInfo("Gummy Star Aura")
				)
		)
	then
		return nil
	end

	if
		cache
		and not rbc
		and not converting
		and StateConfig.convert_honey
		and StateConfig.convert_instant
		and bag_percentage >= StateConfig.convert_honey_at
	then
		const result = InstantConvert.Run(cache, now)
		if result then
			return if result == "restart" then "restart" else nil
		end
	end

	if instant and not converting and not blocked and Boosts.DelayConvert() then
		return nil
	end

	if converting and bag_percentage > 0 then
		return "honey"
	end

	--the bag is empty and the field is still boosted: the balloon can wait
	if converting and Boosts.DelayConvert() then
		return nil
	end

	const balloon = if StateConfig.convert_balloon then Cache().HiveBalloon else nil

	if converting and balloon and should_convert_balloon_with_bag() then
		return "balloon"
	end

	if balloon then
		const start = Remotes.GetBuffInfo("Balloon Blessing")
		if not start or 3600 - (now - start) <= StateConfig.convert_balloon_at * 60 then
			return prepare_balloon(instant, character, times)
		end
	end

	if StateConfig.convert_wait and (not lastfull or os.clock() - lastfull < StateConfig.convert_wait_time) then
		return nil
	end

	const time_up = StateConfig.gather_time > 0 and
		gather_start ~= nil and
		os.clock() - gather_start >= StateConfig.gather_time * 60

	if
		(balloon or StateConfig.convert_honey)
		and (bag_percentage >= StateConfig.convert_honey_at or time_up)
		and (
			not StateConfig.convert_field
			or lastfull == 0
			or State.FieldName and FindField(root.Position) == State.FieldName
			or (root.Position - Shops.MasterRoomShop).Magnitude < 20
		)
	then
		if balloon and should_convert_balloon_with_bag() then
			return prepare_balloon(instant, character, times)
		end

		if StateConfig.convert_honey and not Remotes.GetBuffInfo("Festive Blessing") then
			if StateConfig.convert_reset then
				reset()
			end

			return "honey"
		end
	end

	return nil
end

local hive: typeof(workspace.Honeycombs.Hive1)?

Manager.Add("convert", function(context, rbc: boolean?)
	if not hive then
		hive = Player.Honeycomb.Value
	end

	if not hive or (not rbc and not StateConfig.convert_honey and not StateConfig.convert_balloon) then
		return true
	end

	const phase = hive.Phase
	const platform = hive.Platform.Value
	const item = should_convert(true, phase.Value ~= "Idle", rbc)

	if not item and not rbc then
		return true
	elseif item == "restart" then
		return false
	end

	const console = assert(State.Console)
	console.Status(true, if rbc then "正在为 RBC 转化蜂蜜" elseif item == "balloon" then "正在转化气球" else "正在转化蜂蜜")

	while should_convert(nil, true) and RunService.Heartbeat:Wait() do
		if not Move(Player.SpawnPos.Value.Position, "Hive") then
			return false
		end

		--[[ if webhook.hourstart and webhook.laststatus ~= 2 and (atlas.webhook.graph or atlas.webhook.dashboard) then
			webhook.graph.status_changes[tostring(os.time() - webhook.hourstart)] = 2
			webhook.laststatus = 2
		end ]]

		if StateConfig.convert_balloon and StateConfig.convert_enzymes and Cache().HiveBalloon then
			Materials(context, { Skip = true, Enzymes = true })
		end

		if StateConfig.convert_cool_breeze and not Remotes.GetBuffInfo("Cool Breeze") then
			const cache = Cache()
			const times = cache.PlayerActiveTimes
			const now = workspace:GetServerTimeNow()
			const minimum = StateConfig.convert_cool_breeze_blessing_min
			const blessing = Items.GetOccupiedHiveBalloonBlessing()
			const use_for_balloon = if not StateConfig.convert_cool_breeze_balloon
				then true
				elseif item == "balloon" then minimum <= 0 or blessing ~= nil and blessing >= minimum
				else false

			if use_for_balloon and (cache.Eggs.Snowflake or 0) > 0 and (not times["Snowflake"] or now - times["Snowflake"] > 3) then
				Remotes.Event.PlayerActivesCommand({ Name = "Snowflake" })
				times["Snowflake"] = now
			end
		end

		if platform and phase.Value == "Idle" then
			Remotes.Button("Hives", nil, Player, platform)

			WaitWhile(function()
				return phase.Value == "Idle"
			end, 2)

			if phase.Value == "Idle" then
				console.Error("按下转换按钮失败")
			end
		end

		if StateConfig.convert_festive_gift then
			--todo use raycasts to check if can collect token
		end

		WaitWhile(function()
			return not Context.Cancelled
		end, 1)
	end

	if not Boosts.DelayConvert() then
		WaitWhile(function()
			return not Context.Cancelled
		end, 5)
	end

	return not Context.Cancelled
end, { "ComboField", "NoField", "SkipConvert" })

Manager.EnabledTasks.convert = true
return nil
