const State = require("@s/state")
const Stopped = require("@s/movement/walk").Stopped

const Services = require("@s/services")
const UserInputService = Services.UserInputService
const Heartbeat = Services.RunService.Heartbeat
const Player = Services.LocalPlayer

const function is_enabled(): boolean
	return UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
end

const function lock_button(): GuiButton?
	const gui = Player:FindFirstChild("PlayerGui")
	if not gui then
		return nil
	end
	const mobileContainer = gui:FindFirstChild("ShiftLockButton")
	const mobile = mobileContainer and mobileContainer:FindFirstChild("MouseLockLabel")
	if mobile and mobile:IsA("GuiButton") and mobile.Visible then
		return mobile
	end
	const container = gui:FindFirstChild("ControlGui")
	const frame = container and container:FindFirstChild("BottomLeftControl")
	const button = frame and frame:FindFirstChild("MouseLockLabel")
	return if button and button:IsA("GuiButton") then button else nil
end

local ownsLock = false
const function Release()
	-- Only release a lock acquired by Atlas, never a player's existing lock.
	if not ownsLock then return end
	ownsLock = false
	if not is_enabled() then return end
	const button = lock_button()
	if button then firesignal(button.MouseButton1Click) end
end

const function ShiftLock(enabled: boolean): boolean
	if State.Paused then return false end
	if enabled == is_enabled() then
		return true
	end

	const humanoid = State.Humanoid
	local button = lock_button()

	if not button then
		UserSettings().GameSettings.ControlMode = Enum.ControlMode.MouseLockSwitch
		const end_time = os.clock() + 1

		while not button and os.clock() < end_time and Heartbeat:Wait() do
			if Stopped(humanoid) then
				return false
			end

			button = lock_button()
		end
	end

	if button and not State.Paused then
		ownsLock = enabled
		firesignal(button.MouseButton1Click)
		return true
	end

	return false
end

return {
	ShiftLock = ShiftLock,
	Release = Release,
}
