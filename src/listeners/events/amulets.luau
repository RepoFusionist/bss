const Config = require("@s/core/config")
const State = require("@s/state")
const Listeners = require("@s/core/listeners")
const Remotes = require("@s/remotes")
const Amulets = require("@s/features/amulet_rules")
const Services = require("@s/services")
const Rewards = require("@s/features/amulets")
const gui = Services.LocalPlayer.PlayerGui:FindFirstChild("ScreenGui")
const Question = gui and gui:FindFirstChild("QuestionBox")

const function click(button: GuiButton)
	const connections = getconnections(button.MouseButton1Click)
	for _, connection in connections do
		const fn = connection.Function
		if fn then
			Remotes.SecureCall(fn, Services.ReplicatedStorage.Gui.QuestionBox)
		end
	end
end

const function prompt()
	if State.Paused or State.Active == false then return end
	const epoch = State.PauseEpoch
	if not Question.Visible or not Config.State.star_amulet or not Amulets.Pending(os.clock()) then
		return
	end
	const text = Question.Box.TextBox.Text
	if not text:find("500 billion honey", 1, true) or not text:find("2 passive abilities", 1, true) then
		return
	end
	task.delay(0.3, function()
		if State.Paused or State.Active == false or epoch ~= State.PauseEpoch then return end
		if not Question.Visible or not Config.State.star_amulet or not Amulets.Pending(os.clock()) then
			return
		end
		if Question.Box.TextBox.Text ~= text then
			return
		end
		click(if Config.State.star_amulet_double then Question.Box.YesButton else Question.Box.NoButton)
	end)
end

Listeners.Add("amulets_offer", Remotes.Events.ServerOfferReward.OnClientEvent:Connect(Rewards.Offer))
if Question then
	Listeners.Add("amulets_prompt", Question:GetPropertyChangedSignal("Visible"):Connect(prompt))
end

return nil
