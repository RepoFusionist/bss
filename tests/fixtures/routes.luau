local Vector3=vec
local workspace={Gravity=196.2}
local state={Humanoid={WalkSpeed=26,JumpPower=75},Character={},Bees=35,Root={}}
local data={EquippedParachute="Glider"}
local cfg={glider=true,cannon=false}
local closed={}
local obstacle=false
local nextGoal=136
local function yes()return true end
local function no()return false end
local active=false
local function pulse()
 if state.Humanoid.Jump then active=not active end
 return 1/60
end
function state.Character:FindFirstChild(k)return if active and k=="Glider" then self else nil end
local moved=0
function state.Humanoid:Move(direction)
 if direction.Magnitude>0 then
  assert(active) moved+=1 state.Root.Position=state.Root.Position+direction*2
 end
end
-- insert modules
local function mock(k,v)creators["@s/"..k]=function()return v end end
local prefix="movement/pathfinding/"
mock("types",{}) mock("state",state) mock("remotes",{Cache=function()return data end})
mock("services",{LocalPlayer={},RunService={Heartbeat={Wait=pulse},PreRender={Wait=pulse}}})
mock("core/config",{State=cfg,Subscribe=function()end})
mock(prefix.."access",function()return closed end)
mock(prefix.."find_nodes",{Find=function()return 973,nextGoal end,HasObstacle=function()return obstacle end})
mock(prefix.."glide",{GetRoute=function(_,path)return path end,Glide=no})
mock("movement/walk",{WaitUntilLanded=yes,InAir=yes,Stopped=no,WalkRoute=yes})
for _,name in {"diamond","drop","jump","kingbeetle","cannon","toys"}do mock(prefix.."paths/"..name,{})end
local nav=require("@s/movement/pathfinding")
local points=require("@s/"..prefix.."mesh_data/waypoints")
local graph=require("@s/"..prefix.."mesh_data/connections")
for _,serial in require("@s/"..prefix.."glider").LaunchNodes do assert(graph[serial] and points[serial]) end
local src=points[973]
state.Root.Position=src
local function path()return nav.GetPath(src,points[nextGoal],false,false,nil,nil,true)end
local function cost()return nav.GetCosts(src,{points[nextGoal]})[1]end
nextGoal=974
assert(path() and cost()<math.huge)
-- Block every existing exit while preserving the real mesh. Synthetic
-- destinations, blocked edges and missing equipment exercise both planners.
closed[973]={}
for id in graph[973] do closed[973][id]=true end
assert(not path() and cost()==math.huge)
nextGoal=136
local route=assert(path())
assert(#route==3 and route[2].Label=="Glider" and cost()<math.huge)
assert(graph[973][136]==nil)
assert(nav.Pathfind(points[nextGoal],"toy",route))
assert(moved>0 and not active)
closed[973][136]=true
assert(not path() and cost()==math.huge)
closed[973][136]=nil
obstacle=true
assert(not path() and cost()==math.huge)
obstacle=false
data.EquippedParachute="Parachute"
assert(not path() and cost()==math.huge)
data.EquippedParachute="Glider"
cfg.glider=false
assert(not path() and cost()==math.huge)
assert(graph[973][136]==nil)
print("Map: real navigation mesh, disabled edges, glider path and movement dispatch, equipment and trip costs OK")
