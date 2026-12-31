local Vector3=vec
local Color3={fromRGB=function(r,g,b)return r*65536+g*256+b end}
local now=1
local os={clock=function()return now end}
local task={spawn=function(f,...)f(...)end,delay=function(_,f)f()end}
local function signal()
 local t={}
 function t:Connect(f)
  self.fn=f
  return {Disconnect=function()self.fn=nil end}
 end
 function t:Fire(...)if self.fn then self.fn(...)end end
 return t
end
local function node(name,class)
 local o={Name=name,Class=class,Children={},Attributes={},ChildAdded=signal(),ChildRemoved=signal()}
 function o:GetChildren()return self.Children end
 function o:GetDescendants()
  local all={}
  for _,v in self.Children do
   table.insert(all,v)
   for _,item in v:GetDescendants()do table.insert(all,item)end
  end
  return all
 end
 function o:FindFirstChild(k)return self[k]end
 function o:IsA(k)return self.Class==k or (self.Class=="IntValue" and k=="ValueBase")end
 function o:GetAttribute(k)return self.Attributes[k]end
 function o:add(k,kind)
  local c=node(k,kind)
  c.Parent=self self[k]=c table.insert(self.Children,c) self.ChildAdded:Fire(c)
  return c
 end
 function o:remove(c)
  c.Parent=nil self[c.Name]=nil table.remove(self.Children,table.find(self.Children,c))
  self.ChildRemoved:Fire(c)
 end
 return o
end
local workspace=node("Workspace")
workspace.GetServerTimeNow=function()return 1000+now end
local particles=workspace:add("Particles")
local fx,beat=signal(),signal()
local enabled,registered={},{}
local items={Puffshroom={},PuffshroomSpore={},Guiding={},Avoid={},Fuzzbomb={},Field={}}
local state={Context={},Root={Position=vec.zero},Console={Status=function()end}}
local cfg={guiding=true,guidingfieldsbl={},puffs_enabled=true,puffs_min_lvl=2,puffs_max_lvl=15,
 puffs_min_time=30,puffs_min_rarity="Rare",puffs_priority_fields={},puffs_fields_bl={}}
local function field(p)return if p and p.X>0 then "Rose Field" else "Bamboo Field" end
local blessing
-- insert modules
local function mock(k,v)creators["@s/"..k]=function()return v end end
mock("types",{})
mock("state",state)
mock("listeners/state",{Items=items})
mock("services",{RunService={Heartbeat=beat}})
mock("remotes",{Events={LocalFX={OnClientEvent=fx}},GetBuffInfo=function()return blessing,100 end,
 GetBuffTile=function()return {TimerDur=9}end})
mock("movement/field",{Find=field,Set=function(v)state.FieldName=v end})
mock("core/config",{State=cfg,OnChange=function()end,Subscribe=function()end})
mock("features/field_available",function(n)return n=="Rose Field" or n=="Bamboo Field" end)
local quests={State={Puffshrooms={}},Refresh=function()end}
mock("features/quests",quests)
function beat:Wait()return true end
mock("tasks",{Farm=function()state.Context.Cancelled=true end})
mock("core/manager",{EnabledTasks=enabled,Priorities={puffshrooms=1},Add=function(k,f)registered[k]=f end,
 Cancel=function(k,v)enabled[k]=v end})
require("@s/listeners/events/particles")
require("@s/tasks/main/guiding")
local function event(action,zone,bounds)
 fx:Fire("FieldStar",{Type="Guiding Star",Action=action,Zone=zone,BoundingBox=bounds})
end
event("Make","Rose Field",{Min=vec.new(10,0,0),Max=vec.new(20,10,20)})
assert(items.Guiding["Rose Field"].Position.X==15)
assert(registered.guiding()=="farm" and state.FieldName=="Rose Field")
event("Make","Bamboo Field")
cfg.guidingfieldsbl["Rose Field"]=true
assert(registered.guiding()=="farm" and state.FieldName=="Bamboo Field")
cfg.guidingfieldsbl={}
local star=node("Guiding Star","BasePart")
star.Position=vec.new(5,0,0) star.Parent=particles
particles.ChildAdded:Fire(star)
assert(items.Guiding[star])
event("Destroy","Rose Field")
assert(not items.Guiding[star] and not items.Guiding["Rose Field"])
event("Destroy","Bamboo Field")
assert(registered.guiding()==true)
particles.ChildAdded:Fire(star)
assert(registered.guiding()=="farm" and state.FieldName=="Rose Field")
particles.ChildRemoved:Fire(star)
assert(not next(items.Guiding))
local reader=require("@s/features/puff_reader")
local puffs=require("@s/features/puffshrooms")
local toggle=require("@s/listeners/events/puffshrooms")
require("@s/tasks/main/puffshrooms")
toggle()
local folder=workspace:add("Happenings"):add("Puffshrooms")
now+=1 beat:Fire()
local m=folder:add("PuffballModelEpic","Model")
assert(not items.Puffshroom[m])
m:add("Puffball Stem","BasePart").Position=vec.new(2,0,0)
m.Attributes={Level=7,TimeLeft=73}
now+=1 beat:Fire()
local function current()return items.Puffshroom[m] end
assert(current().Level==7 and current().Rarity==3 and reader.Remaining(current())==73)
assert(puffs.IsAllowed(current()))
now+=50 beat:Fire()
assert(not puffs.IsAllowed(current()) and reader.Remaining(current())==23)
m.Attributes={Expiration=workspace:GetServerTimeNow()+85}
m:add("Lvl","IntValue").Value=5
now+=1 beat:Fire()
assert(current().Level==5 and reader.Remaining(current())==84)
m.Attributes={SpawnTime=workspace:GetServerTimeNow()-180}
now+=1 beat:Fire()
assert(reader.Remaining(current())==119)
m.Attributes={}
local first=current().FirstSeen
now+=1 beat:Fire()
assert(reader.Remaining(current())==300-(now-first))
m:remove(m.Lvl)
m.Name="Puffball"
local label=m:add("Other","TextLabel") label.Text="Level 8 Legendary"
local clock=m:add("AlternateTimer","TextLabel") clock.Text="1:24"
now+=1 beat:Fire()
assert(current().Rarity==4 and current().Level==8 and reader.Remaining(current())==84)
clock.Text="23s"
assert(not puffs.IsAllowed(current()))
local gui=m:add("Puffball Top"):add("Attachment"):add("Gui")
gui:add("NameRow"):add("TextLabel","TextLabel").Text="Lvl. 9 Mythic"
local bar=gui:add("BarRow"):add("Bar")
bar:add("FillBar","Frame").BackgroundColor3=Color3.fromRGB(157,114,73)
bar:add("NumberLabel","TextLabel").Text="2:15"
now+=1 beat:Fire()
assert(current().Rarity==5 and current().Level==9 and reader.Remaining(current())==135)
local second=folder:add("PuffballModelEpic","Model")
second:add("Puffball Stem","BasePart").Position=vec.new(-20,0,0)
second.Attributes={Level=11,TimeLeft=120}
now+=1 beat:Fire()
local function choose(expected)
 items.PuffshroomCurrent=nil
 state.Context.Cancelled=false
 assert(registered.puffshrooms()==false)
 assert(items.PuffshroomCurrent==expected and state.Context.Cancelled)
 state.Context.Cancelled=false
end
choose(m)
cfg.puffs_high_lvl_priority=true choose(second)
cfg.puffs_high_lvl_priority=false
cfg.puffs_priority_fields["Bamboo Field"]=true choose(second)
cfg.puffs_priority_fields={}
cfg.quest_enabled=true cfg.quest_puffs=true cfg.quest_xmas_prio=true
local seasonal={Field="Bamboo Field",Level=10,Rarity="Epic",Theme="Xmas"}
local normal={Field="Rose Field"}
quests.State.Puffshrooms={seasonal,normal}
choose(second)
seasonal.Level=12 choose(m)
seasonal.Level=10
cfg.quest_xmas_prio=false cfg.quest_bear_priority=true
choose(second)
quests.State.Puffshrooms={normal,seasonal}
choose(m)
cfg.quest_bear_priority=false cfg.quest_xmas_prio=true
quests.State.Puffshrooms={seasonal,normal}
cfg.puffs_fields_bl["Bamboo Field"]=true choose(m)
cfg.puffs_fields_bl={}
-- Recreate the lower-rarity priority target during a live farm.
folder:remove(second)
state.Task1={Name="puffshrooms",Priority=1}
second=folder:add("PuffballModelEpic","Model")
second:add("Puffball Stem","BasePart").Position=vec.new(-21,0,0)
second.Attributes={Level=11,TimeLeft=120}
now+=1 beat:Fire()
assert(state.Context.Cancelled and not items.PuffshroomCurrent)
state.Context.Cancelled=false state.Task1=nil
cfg.quest_enabled=false cfg.quest_xmas_prio=false
folder:remove(second)
cfg.puffs_maintain=true blessing=workspace:GetServerTimeNow()
assert(not puffs.IsAllowed(current()))
now+=10
assert(puffs.IsAllowed(current()))
cfg.puffs_fields_bl["Rose Field"]=true
assert(not puffs.IsAllowed(current()))
folder:remove(m) assert(not current())
cfg.puffs_enabled=false toggle()
assert(not beat.fn and not folder.ChildAdded.fn and not enabled.puffshrooms)
print("Field stars, particles, destroy/blacklist, delayed puff attributes, UI, timers, expiry and cleanup OK")
