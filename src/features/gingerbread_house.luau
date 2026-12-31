const Types = require("@s/types")
const State = require("@s/state")
const Remotes = require("@s/remotes")
const FormatTime = require("@s/utils/format").FormatTime

const NAME = "Gingerbread House"

return function()
	const data = Remotes.Cache()
	const playtime = Remotes.StatTools.GetTotalPlaytime(data, true)
	const notify = assert(State.Notify)

	const toy = workspace.Toys:FindFirstChild(NAME)
	const cooldown = if toy then toy:FindFirstChild("PlaytimeCooldown") else nil
	const reqs = if toy then toy:FindFirstChild("Requirements") else nil

	if not cooldown or not cooldown:IsA("NumberValue") or not reqs or not playtime then
		notify("姜饼屋", "暂时无法查询姜饼屋状态。", { Type = "error" })
		return
	end

	if not Remotes.StatTools.CheckReqs(data, require(reqs) :: { Types.StatReq }) then
		notify("姜饼屋", "姜饼屋尚未建成。")
		return
	end

	const elapsed = playtime - (if data.ToyPlaytimes then data.ToyPlaytimes[NAME] or 0 else 0)
	if elapsed < cooldown.Value then
		notify("姜饼屋", `再过 {FormatTime(cooldown.Value - elapsed)} 即可领取。`)
		return
	end

	const last = data.SystemTimes.GingerbreadPlaytime or playtime
	const bears = (playtime - last + 10) / cooldown.Value + (data.Totals.GBCRem or 0)

	--it always gives at least one
	const ready = math.max(bears // 1, 1)
	const next_bear = FormatTime((ready + 1 - bears) * cooldown.Value)
	notify("姜饼屋", `可领取 {ready} 只姜饼熊。\n距离下一只还有 {next_bear}。`)
end
