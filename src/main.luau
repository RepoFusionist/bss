-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only

while not game:IsLoaded() do
	task.wait()
end

const Services = require("@s/services")
const Player = Services.LocalPlayer

Services.WaitWhile(function()
	const gui = Player.PlayerGui:FindFirstChild("LoadingScreenGui")
	const message = if gui then gui:FindFirstChild("LoadingMessage") else nil
	return not message or message:IsA("GuiObject") and message.Visible
end, 10)

-- stylua: ignore
if _G.loading then return end
_G.loading = true

local autoload_err: string?
const ok, initialized = xpcall(function()
	if not require("@s/checks/executor_support")() then
		return false
	end

	--this also loads other config actions
	const LibraryConfigActions = require("@s/ui_config_actions")
	require("@s/movement/field").Load()

	const ConfigSchema = require("@s/ui_schema")
	const Config = require("@s/core/config")
	Config.GenerateDefaults(ConfigSchema)
	Config.GenerateDefaults(require("@s/ui_modals").Schemas)

	const LoadConfig = require("@s/features/config/files").LoadConfig
	autoload_err = require("@s/features/config/autoload").LoadPlayerConfig(LoadConfig)

	const Title = require("@s/build_title")
	const Library = require("@s/library")(Title)

	const Cleanup = require("@s/cleanup")
	Library.Screen.Destroying:Connect(function()
		Cleanup(Library.Screen)
	end)

	Library:Load(ConfigSchema)
	LibraryConfigActions(Library)
	require("@s/features/match_board").Start(Library.Screen)
	require("@s/features/timers").Start()
	local translated, reason = pcall(function() require("@s/features/game_text").Start(Library.Screen) end)
	if not translated then warn("游戏翻译启动失败", reason) end
	require("@s/integrations/dashboard").Start(ConfigSchema, require("@s/ui_modals").Schemas)
	const CreatePauseButton = require("@s/library/features/pause_button")
	CreatePauseButton(Library.Screen)
	return true
end, function(message)
	return debug.traceback(tostring(message), 2)
end)
_G.loading = nil

if not ok then
	error(initialized, 0)
elseif not initialized then
	return
end

if autoload_err then
	const notify = assert(require("@s/state").Notify)
	notify("自动采集未启动", `{autoload_err}\n请加载配置并设为自动加载。`, {
		Type = "error",
		Persistent = true,
	})
end

const ClaimHive = require("@s/checks/hive")
const State = require("@s/state")
const Tasks = require("@s/core/tasks")
local claimed = false
Tasks.Add("claim_hive", function()
	ClaimHive()
	claimed = true
end)
while State.Active and (State.Paused or Tasks.Get("claim_hive")) do
	Services.RunService.Heartbeat:Wait()
end
if not State.Active or not claimed then return end

require("@s/listeners")
require("@s/tasks/setup")
const TaskLoop = require("@s/tasks")
TaskLoop.Start()
require("@s/core/stall").Start(TaskLoop.Start)
