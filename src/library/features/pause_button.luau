-- A sibling ScreenGui survives both window minimization and the temporary
-- disabling of the main GUI during Memory Match. Only the button captures input.
const State = require("@s/state")
const Pause = require("@s/core/pause")
const Input = require("@s/services").UserInputService
const WIDTH, HEIGHT, MARGIN = 96, 44, 8
const TOUCH = Enum.UserInputType.Touch
const MOUSE = Enum.UserInputType.MouseButton1

return function(owner: ScreenGui)
	const screen = Instance.new("ScreenGui")
	screen.Name = "AtlasPause"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screen.DisplayOrder = math.max(owner.DisplayOrder + 1, 20)

	const button = Instance.new("TextButton")
	button.Name = "PauseResume"
	button.Size = UDim2.fromOffset(WIDTH, HEIGHT)
	button.BackgroundColor3 = Color3.fromRGB(22, 26, 34)
	button.BackgroundTransparency = 0.06
	button.BorderSizePixel = 0
	button.TextColor3 = Color3.fromRGB(250, 251, 254)
	button.TextSize = 17
	button.Font = Enum.Font.GothamBold
	button.Active = true
	button.Parent = screen

	const corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = button
	const border = Instance.new("UIStroke")
	border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	border.Thickness = 1.5
	border.Parent = button
	const pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 22)
	pad.Parent = button
	const icon = Instance.new("TextLabel")
	icon.Size = UDim2.fromOffset(22, HEIGHT)
	icon.Position = UDim2.fromOffset(-12, 0)
	icon.BackgroundTransparency = 1
	icon.Font = Enum.Font.GothamBold
	icon.TextSize = 17
	icon.Parent = button

	const function paint(paused: boolean)
		const color = if paused then Color3.fromRGB(255, 198, 89) else Color3.fromRGB(93, 222, 187)
		icon.TextColor3, border.Color = color, color
		icon.Text = if paused then "▶" else "Ⅱ"
		button.Text = if paused then "继续" else "暂停"
	end
	paint(State.Paused)
	screen.Parent = owner.Parent

	local pointer: InputObject?
	local startX, startY, baseX, baseY = 0, 0, 0, 0
	local x, y, ratioX, ratioY = 0, 0, 1, 0
	local dragged = false
	local disposed = false
	const function range()
		const size = screen.AbsoluteSize
		return math.max(0, size.X - WIDTH - 2 * MARGIN), math.max(0, size.Y - HEIGHT - 2 * MARGIN)
	end
	const function place()
		pointer = nil
		const w, h = range()
		x, y = MARGIN + w * ratioX, MARGIN + h * ratioY
		button.Position = UDim2.fromOffset(x, y)
	end
	const function toggle()
		if disposed or not State.Active then return end
		const paused = Pause.Set(not State.Paused)
		if not disposed then paint(paused) end
	end

	const links: { RBXScriptConnection } = {}
	table.insert(links, screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(place))
	table.insert(links, button.InputBegan:Connect(function(input)
		if pointer or (input.UserInputType ~= TOUCH and input.UserInputType ~= MOUSE) then return end
		pointer = input
		dragged = false
		baseX, baseY = x, y
		startX, startY = input.Position.X, input.Position.Y
	end))
	const function move(input: InputObject)
		const dx, dy = input.Position.X - startX, input.Position.Y - startY
		if not dragged and dx * dx + dy * dy < 64 then return end
		dragged = true
		const w, h = range()
		x = math.clamp(baseX + dx, MARGIN, w + MARGIN)
		y = math.clamp(baseY + dy, MARGIN, h + MARGIN)
		if w > 0 then ratioX = (x - MARGIN) / w end
		if h > 0 then ratioY = (y - MARGIN) / h end
		button.Position = UDim2.fromOffset(x, y)
	end
	table.insert(links, Input.InputChanged:Connect(function(input)
		const held = pointer
		if not held then return end
		if input == held or (held.UserInputType == MOUSE and input.UserInputType == Enum.UserInputType.MouseMovement) then
			move(input)
		end
	end))
	table.insert(links, Input.InputEnded:Connect(function(input)
		const held = pointer
		if not held or (held ~= input and (held.UserInputType ~= MOUSE or input.UserInputType ~= MOUSE)) then return end
		pointer = nil
		if input.UserInputState == Enum.UserInputState.Cancel then return end
		move(input)
		if not dragged then toggle() end
	end))
	table.insert(links, Input.WindowFocusReleased:Connect(function() pointer = nil end))
	table.insert(links, button.Activated:Connect(function(input)
		-- Touch and mouse are handled on release so dragging never toggles twice.
		if input and input.KeyCode == Enum.KeyCode.ButtonA then toggle() end
	end))
	const function dispose()
		if disposed then return end
		disposed = true
		pointer = nil
		for _, link in links do link:Disconnect() end
		table.clear(links)
	end
	table.insert(links, screen.Destroying:Connect(dispose))
	table.insert(links, owner.Destroying:Connect(function()
		dispose()
		screen:Destroy()
	end))
	place()
	return button
end
