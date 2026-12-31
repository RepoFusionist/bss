-- One session per visible Memory Match board. Never change the game's input flags.
local services, config = require("@s/services"), require("@s/core/config").Values
local state = require("@s/state")
local player = services.LocalPlayer
local screen, current, restoreScreen

local function findBoard()
    local pg = player:FindFirstChildOfClass("PlayerGui")
    local gui = pg and pg:FindFirstChild("ScreenGui")
    local layer = gui and gui:FindFirstChild("MinigameLayer")
    if not layer or not layer.Visible or (not gui.Enabled and not config.hide_bss_ui) then return end
    for _, frame in layer:GetChildren() do
        if not frame:IsA("GuiObject") or not frame.Visible then continue end
        local grid = frame:FindFirstChild("GuiGrid")
        if not grid or (grid:IsA("GuiObject") and not grid.Visible) then continue end
        local chances = frame:FindFirstChild("ChancesFrame")
        if not chances and not grid:FindFirstChild("MemoryMatchGuiSlot", true) then continue end
        local counter = chances and chances:FindFirstChild("CountLabel")
        if counter and counter:IsA("TextLabel") and counter.Text:match("^%s*0+%s*$") then continue end
        -- A bottom-anchored panel may have Y.Scale == 1 even while on screen.
        local p, size, viewport = frame.AbsolutePosition, frame.AbsoluteSize, gui.AbsoluteSize
        if size.X > 0 and size.Y > 0 and viewport.X > 0 and viewport.Y > 0
            and (p.X >= viewport.X or p.Y >= viewport.Y or p.X+size.X <= 0 or p.Y+size.Y <= 0) then continue end
        return frame, grid, gui
    end
end

local function restore()
    if restoreScreen and screen.Parent then screen.Enabled = true end
    restoreScreen = false
end

local function close()
    if not current then return end
    local previous = current
    current = nil
    for _, link in previous.links do link:Disconnect() end
    restore()
end

local function update()
    local frame, grid, gui = findBoard()
    if current and current.frame == frame and current.grid == grid then
        if state.Paused then
            current.pausedAt = current.pausedAt or os.clock()
        elseif current.pausedAt then
            local elapsed = os.clock() - current.pausedAt
            current.started += elapsed
            if current.progress then current.progress += elapsed end
            if current.pending then current.pending.at += elapsed end
            current.readyAt, current.pausedAt = nil, nil
        end
        if current.done or (current.failed and not current.manual and os.clock() - current.failed >= 15) or not gui.Enabled then
            restore()
        elseif screen.Enabled then
            restoreScreen = true
            screen.Enabled = false
        end
        return
    end
    close()
    if not frame then return end
    local session = {frame=frame, grid=grid, links={}, started=os.clock(), manual=false,
        pausedAt=if state.Paused then os.clock() else nil}
    current = session
    -- Keep the previous visibility of the window, console, modals and mobile toggle.
    if gui.Enabled and screen.Enabled then
        restoreScreen = true
        screen.Enabled = false
    end
    local function takeOver(input)
        if current ~= session then return end
        local kind = input.UserInputType
        if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonA then
            session.manual = true
        end
    end
    local function watch(node)
        if session.links[node] or not node:IsA("GuiObject") then return end
        if node == grid or node:IsA("GuiButton") or node.Name == "MemoryMatchGuiSlot" then
            session.links[node] = node.InputBegan:Connect(takeOver)
        end
    end
    session.links.add = grid.DescendantAdded:Connect(watch)
    session.links.remove = grid.DescendantRemoving:Connect(function(node)
        local link = session.links[node]
        if link then link:Disconnect() session.links[node]=nil end
    end)
    watch(grid)
    for _, node in grid:GetDescendants() do watch(node) end
end

local function start(atlasScreen)
    screen = atlasScreen
    local listener = services.RunService.Heartbeat:Connect(update)
    screen.Destroying:Once(function()
        listener:Disconnect()
        close()
        screen = nil
    end)
    update()
end

local function handle(play, context)
    if state.Paused then return false end
    local session = current
    if not session then return true end
    if session.pausedAt then return false end
    if session.done then return true end
    if context.Cancelled or session.manual or config.memorymatch_autoplay == false then return false end
    local now = os.clock()
    if session.failed then return now - session.failed >= 15 end
    if now - session.started < 0.35 or now < (session.pollAt or 0) then return false end
    session.pollAt = now + 0.05
    local ok, reason = pcall(play, session, now)
    if current ~= session then return false end
    if not ok or reason then
        session.failed = os.clock()
        local console = require("@s/state").Console
        if console then console.Warn("记忆配对已停止自动翻牌，可手动操作", if ok then reason else "牌盘暂时不可用") end
    end
    return false
end

return {Start=start, Handle=handle}
