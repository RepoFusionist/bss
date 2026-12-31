function mt.__div(v,n)return v*(1/n)end
local Vector3=vec
local time=123
local os={clock=function()return time end}
local task={spawn=function(f,...)f(...)end}
local function signal()
 local e={}
 function e:Connect(cb)
  e.cb=cb
  return {Disconnect=function()e.cb=nil end}
 end
 return e
end
local workspace={GetServerTimeNow=function()return time end,Monsters={ChildAdded=signal(),ChildRemoved=signal(),GetChildren=function()return {}end}}
local cfg={priority={["Other Tokens"]=true},priority_loot={Honey=true},priority_tokens={},honey_tokens=true}
local field={Token={},BuffToken={},ItemToken={},TokenLink={},TreatToken={},PriorityToken={},Sticker={},Categories={}}
local items={Field={Rose=field},TokensIdMap={},Mob={},Aphid={},TaskPrioTokens={}}
local user={Name="Test"}
local state={Active=true,FieldName="Rose",Context={},Root={Position=vec.zero},Humanoid={WalkSpeed=16}}
local fn,enabled,links={},{},{}
local picked=nil
local event=signal()
local function yes()return true end
local function no()return false end
-- insert modules
local function mock(k,v)creators["@s/"..k]=function()return v end end
mock("types",{})
mock("state",state)
mock("core/config",{State=cfg})
mock("core/manager",{EnabledTasks=enabled,Add=function(k,f)fn[k]=f end,Cancel=function(k,b)enabled[k]=b end,CancelTask1=no})
mock("listeners/state",{Items=items,List={}})
mock("core/listeners",{Get=function(k)return links[k]end,Add=function(k,c)links[k]=c end})
mock("services",{LocalPlayer=user,ReplicatedStorage={EggTypes={GetChildren=function()return {}end}}})
mock("movement/field",{Find=function()return "Rose" end})
mock("remotes",{Events={CollectibleEvent={OnClientEvent=event}},GetBuffTile=function()end})
mock("tasks/farm/utils/check_range",yes)
mock("tasks/farm/overlap",yes)
mock("tasks/farm/utils/hit",no)
mock("movement",{FarmParticle=function(_,_,_,id,_,_,_,_,token)assert(token) picked=id return true end})
mock("utils/constants/bear_morph",{})
mock("utils/constants/priority/duped",{})
mock("utils/constants/priority/tokens",{Ability={},Loot={},Treats={}})
require("@s/listeners/hooks/tokens")
for _,k in {"prio_token","token_link","token"}do require("@s/tasks/farm/tokens/"..k)end
local priority=require("@s/features/token_priority")
assert(priority.Honey("rbxassetid://1472135114") and priority.Honey("url=2028574353"))
assert(priority.Category("http://test/?id=1629649299")=="Focus")
local function spawn(id,icon,x,rainbow,age)
 event.cb("Spawn",{ID=id,Pos=vec.new(x,0,0),Icon=icon,Rainbow=rainbow,SpawnTime=time-(age or 0)})
end
spawn(1,"rbxassetid://1472135114",2)
spawn(2,nil,4)
spawn(3,nil,3,false,310)
assert(not items.TokensIdMap[3] and field.Categories[2])
fn.prio_token({}) assert(picked==2)
fn.prio_token({LootOnly=true}) assert(picked==1)
cfg.ignore_honey_tokens=true picked=nil
fn.prio_token({LootOnly=true}) fn.token({LootOnly=true,LootTreats=true})
assert(not picked)
cfg.priority_loot["Other Tokens"]=true
fn.prio_token({LootOnly=true}) assert(picked==2)
spawn(2,"ignored",3,true)
assert(not field.Token[2] and field.Sticker[2])
event.cb("Collect",{ID=2}) event.cb("Destroy",1)
assert(not next(items.TokensIdMap))
for _,bucket in field do assert(not next(bucket)) end
spawn(4,"rbxassetid://1629547638",1)
fn.token_link({}) assert(picked==4)
local walk=require("@s/movement/token")
local function try(y)
 local pos=vec.zero
 local target=vec.new(2,y,0)
 local frames=0
 local obj={End=time+20}
 local result=walk.Farm(target,{Position=function()return pos end,Move=function(dir)pos=pos+dir*.5 end,
  Exists=yes,Wait=function()time+=0.1 frames+=1 assert(frames<100)end,Clock=os.clock,Cancelled=no,Token=obj})
 assert(obj.Attempts==1 and not priority.Reachable(obj,0,16,time))
 return result
end
assert(try(0) and not try(9))
require("@s/listeners/events/monsters")
cfg.avoid_mobs=true
local target={Changed=signal(),IsA=function(_,k)return k=="ObjectValue"end}
local mob={Name="Ladybug (Lvl 1)",Parent=true,IsA=yes,WaitForChild=function()return target end}
workspace.Monsters.ChildAdded.cb(mob)
assert(not enabled.avoid_mobs and items.Mob[mob])
target.Value=user target.Changed.cb()
assert(enabled.avoid_mobs)
workspace.Monsters.ChildRemoved.cb(mob)
assert(not items.Mob[mob] and not target.Changed.cb)
print("Token events, unknown and rainbow cleanup, auto vs loot, honey veto, 3D confirmation, retry and monster retargeting OK")
