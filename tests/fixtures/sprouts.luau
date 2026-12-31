local now=0
local os={clock=function()return now end}
local workspace={GetServerTimeNow=os.clock}
local function idle()end
local function yes()return true end
local function beat()now+=1 return true end
local task={wait=beat}
local cfg={webhook=true,sprouts_plant=true,sprouts_collect=false,field="Blue"}
local callbacks={}
local context={}
local state={Console={Status=idle,Log=idle},Context=context,Humanoid={Health=10},Root={Position={X=0,Y=0,Z=0}}}
local items={Sprout={},Field={Blue={ItemToken={},Sticker={}}}}
local data={Eggs={MagicBean=3},PlayerActiveTimes={}}
local planted=0
local function plant(cmd)
 assert(cmd.Name=="Magic Bean" and not next(items.Sprout))
 planted+=1
 local sprout={Parent=true}
 items.Sprout[sprout]={Rarity=1,RarityName="Normal",Field="Blue",Pos=state.Root.Position}
 data.PlayerActiveTimes["Magic Bean"]=now
 data.Eggs.MagicBean-=1
end
local function farm()
 local sprout=items.SproutCurrent
 if sprout then sprout.Parent=false items.Sprout[sprout]=nil end
end
local manager={EnabledTasks={},Add=function(k,f)callbacks[k]=f end}
-- insert modules
local function mock(k,v)creators["@s/"..k]=function()return v end end
mock("types",{}) mock("core/manager",manager) mock("state",state)
mock("core/config",{State=cfg,Values=cfg,Subscribe=idle,OnChange=manager.Add,GetUpdateEvent=idle})
mock("services",{RunService={Heartbeat={Wait=beat}},LocalPlayer={},Lighting={ClockTime=12},WaitWhile=idle})
mock("listeners/state",{Items=items})
mock("remotes",{Cache=function()return data end,Event={PlayerActivesCommand=plant}})
mock("movement/field",{Set=idle,Find=function()return "Blue" end})
mock("movement",{}) mock("movement/pathfinding",{}) mock("tasks",{Farm=farm}) mock("features/field_available",yes)
local events=require("@s/integrations/webhook_events")
require("@s/tasks/main/sprouts")
callbacks.sprouts_amount(2)
assert(manager.EnabledTasks.sprouts and callbacks.sprouts(context) and planted==1)
assert(events.Summary()=="种植幼苗：1")
-- A temporary interruption and resuming the same sprout must not double-count it.
context.Cancelled=true
assert(not callbacks.sprouts(context))
context.Cancelled=false
assert(callbacks.sprouts(context) and planted==2)
assert(events.Summary():find("种植幼苗：2",1,true) and events.Summary():find("采集幼苗：2",1,true))
assert(callbacks.sprouts(context) and not manager.EnabledTasks.sprouts)
cfg.webhook=false callbacks.sprouts_amount(1)
assert(callbacks.sprouts(context) and planted==3)
assert(events.Summary():find("种植幼苗：2",1,true))
print("Sprouts: first and chained planting, resumption, count limits and notification opt-out OK")
