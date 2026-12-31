require("@s/listeners/expire_items")
require("@s/listeners/events/disconnect")
require("@s/listeners/events/monsters")
require("@s/listeners/events/particles")
local rewards_ok, rewards_error = pcall(function() require("@s/listeners/events/planter_rewards") end)
if not rewards_ok then warn("种植器奖励计时未启动", rewards_error) end
local amulets_ok, amulets_error = pcall(function() require("@s/listeners/events/amulets") end)
if not amulets_ok then warn("护符监听未启动", amulets_error) end

const CloudsToggle = require("@s/listeners/events/clouds")
CloudsToggle()

const PassivesToggle = require("@s/listeners/events/passives")
PassivesToggle()

require("@s/listeners/hooks/alerts")
require("@s/listeners/hooks/monsters")
require("@s/listeners/hooks/movement")
require("@s/listeners/hooks/particles")
require("@s/listeners/hooks/tokens")

const MarksToggle = require("@s/listeners/hooks/marks")
MarksToggle()

const DupedToggle = require("@s/listeners/hooks/duped")
DupedToggle()

const Websocket = require("@s/integrations/websocket")
Websocket.Connect()
return nil
