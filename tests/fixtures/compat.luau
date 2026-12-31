local Vector3=vec
local now=100
local os={clock=function()return now end}
local function node(fields)
 fields=fields or {}
 function fields:FindFirstChild(k)return self[k]end
 function fields:IsA(k)return self.Class==k end
 return fields
end
local button=node({Class="GuiButton",Visible=true,MouseButton1Click="desktop"})
local player=node({PlayerGui=node({ControlGui=node({BottomLeftControl=node({MouseLockLabel=button})})})})
local clicked
local function firesignal(event)clicked=event end
local Enum={MouseBehavior={LockCenter=1},ControlMode={MouseLockSwitch=2}}
local function UserSettings()return {GameSettings={}}end
local task={delay=function(_,f)f()end}
local cfg={}
local state={Context={},Notify=function()end}
local decisions={}
local function add(decision) table.insert(decisions,decision) end
local data={Amulets={}}
local signal={}
function signal:Connect(f)self.fire=f end
local remotes={
 Cache=function()return data end,
 Events={ServerOfferReward={OnClientEvent=signal}},
 Amulets={ModsDescription=function(a)return a.Token end},
 Event={ClientAcceptAmulet=function()add(true)end,ClientRejectAmulet=function()add(false)end},
 RewardsPopUp={Close=function()end}
}
-- insert modules
local function mock(name,v)creators["@s/"..name]=function()return v end end
mock("types",{})
mock("services",{LocalPlayer=player,RunService={Heartbeat={Wait=function()return false end}},UserInputService={MouseBehavior=0}})
mock("state",state)
mock("remotes",remotes)
mock("movement/walk",{Stopped=function()return false end})
mock("core/listeners",{Add=function()end})
mock("core/config",{State=cfg,Values=cfg,OnChange=function()end})
require("@s/listeners/events/amulets")
local rewards=require("@s/features/amulets")
local old={Type="King Beetle Amulet",Mods={{Type="BaseProductionRate",Value=1.2}}}
data.Amulets["King Beetle"]=old
local function offer(token,rate,attack,expect)
 local item={Type=old.Type,Category="Amulet",Token=token,
             Mods={{Type="BaseProductionRate",Op="Mul",Value=rate},{Type="BeeAttack",Value=attack}}}
 data.IncomingAmulets={item}
 local n=#decisions
 signal.fire({item},data.Amulets)
 now+=12
 rewards.CheckKingBeetle()
 if expect==nil then assert(#decisions==n)
 else assert(#decisions==n+1 and decisions[n+1]==expect,token) end
end
offer("off",1.6,4,nil)
cfg.amulet_kb=true
offer("upgrade",1.3,1,true)
offer("downgrade",1.1,2,false)
cfg.amulet_kb_stats={["Bee Attack"]=true,["Convert Rate"]=true}
cfg.amulet_kb_stat_bee_attack=2
cfg.amulet_kb_min=15
offer("low attack",1.4,1,false)
offer("low conversion",1.1,3,false)
offer("meets both",1.16,2,true)
offer("exact threshold",1.15,2,true)
offer("under threshold",1.1499,2,false)
cfg.amulet_kb_old=true
offer("protect",2,4,false)
cfg.amulet_kb=false
offer("standalone protect",2,5,false)
cfg.amulet_kb,cfg.amulet_kb_old=true,false
data.IncomingAmulets[1].Token="cache only"
rewards.CheckKingBeetle()
assert(decisions[#decisions]==true)
local display=require("@s/utils/zhCN").Option
for _,stat in require("@s/utils/constants/amulets").Stats do assert(display(stat.Name)~=stat.Name,stat.Name) end

local shift=require("@s/movement/face").ShiftLock
assert(shift(true) and clicked=="desktop")
player.PlayerGui.ShiftLockButton=node({MouseLockLabel=node({Class="GuiButton",Visible=true,MouseButton1Click="mobile"})})
assert(shift(true) and clicked=="mobile")
player.PlayerGui.ShiftLockButton.MouseLockLabel.Visible=false
assert(shift(true) and clicked=="desktop")
player.PlayerGui=nil
assert(not shift(true))

local can=require("@s/library/can_enable")
cfg.cannon,cfg.glider=false,true
assert(can("meteor",{Cannon=true,Glider=true}) and not can("star",{Cannon=true}))
cfg.glider=false
assert(not can("meteor",{Cannon=true,Glider=true}))
local route=require("@s/movement/pathfinding/glider")
local nodes={vec.new(0,140,0),vec.new(240,30,0)}
local graph={{},{}}
local function clear()return false end
assert(route.AddLinks(graph,nodes,1,2,nil,clear)[1][2]=="Glider" and graph[1][2]==nil)
for _,block in {{Nodes={[2]=true}},{Nodes={[1]=true}},{Edges={{[2]=true}}}} do
 assert(route.AddLinks(graph,nodes,1,2,block,clear)==graph)
end
assert(route.AddLinks(graph,nodes,1,2,nil,function()return true end)==graph)
assert(route.AddLinks(graph,nodes,2,1,nil,clear)==graph)
local mgr=require("@s/core/manager")
local order=require("@s/utils/farm_priorities")
cfg.farm_priorities="sparkles,"..order.Default:gsub("sparkles,","")
for _,entry in order.Items do mgr.Add(entry.Name,function()end) end
require("@s/tasks/apply_priorities")
assert(mgr.Fallback[1].Name=="sparkles")
print("Amulet filters + cached fallback, equipment and glide links, shift-lock fallback, first-load priorities OK")
