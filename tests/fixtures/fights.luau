local a={cache={}}
local time=1000
local os={clock=function()return time end}
local task={wait=coroutine.yield,spawn=function(fn,...)fn(...)end}
local Vector3=vec
local function node(name,x)
 local v={Name=name,Parent=true,Position=vec.new(x or 0,0,0),AssemblyLinearVelocity=vec.zero}
 function v:FindFirstChild(key)return self[key] end
 function v:WaitForChild(key)return self[key]end
 function v:IsA(k)return k==(self.Class or "BasePart")end
 return v
end
local workspace=node("workspace")
function workspace:GetServerTimeNow()return time end
local sp=node("MonsterSpawners")
workspace.MonsterSpawners=sp
local zones=node("FlowerZones")
workspace.FlowerZones=zones
local labels={}
local function add(id,s,visible)
 local spawn=node(id)
 local attach=node("TimerAttachment")
 spawn[if id=="King Beetle Cave" then "Attachment" else "TimerAttachment"]=attach
 sp[id]=spawn
 local gui=node("TimerGui")
 attach.TimerGui=gui
 local label=node("TimerLabel")
 label.Class="TextLabel"
 label.Text=s
 label.Visible=visible
 gui.TimerLabel=label
 labels[id]=label
end
for _,id in {"CoconutCrab","King Beetle Cave","TunnelBear","StumpSnail","Commando Chick"}do add(id,"01:23:45",true)end
labels["CoconutCrab"].Text="Coconut Crab: 03:45"
labels.TunnelBear.Visible=false
add("MushroomBush","",false)
add("Spider Cave","00:12",true)
local func,events,output={}, {}, {}
local listeners={}
local cfg={autofarm=true,field="Sunflower Field",ladybug=true,mondo=false,mondo_time=15,mondo_loot=false}
local config={State=cfg,Values=cfg}
function config.Subscribe(id,f)
 listeners[id]=listeners[id] or {}
 table.insert(listeners[id],f)
end
function config.GetUpdateEvent(id)return function(v)output[id]=v end end
function a.h()return config end
local function set(key,val) cfg[key]=val for _,f in listeners[key] or {} do f(val)end end
local user={Name="mock",CharacterAdded={Wait=function() end}}
local state={Active=true,Bees=26,Root=node("player"),Context={},Humanoid={Health=100}}
function state.Notify(reason,s)error(reason.." "..s)end
local history={}
local function note(...)table.insert(history,{...})end
state.Console={Status=note,Log=note,Warn=note}
local field={FieldNames={}}
for i,id in {"Sunflower Field","Mushroom Field","Spider Field","Mountain Top Field"}do
 zones[id]=node(id,i*10)
 field.FieldNames[id]=true
end
function field.Set(name)
 state.FieldName=name
 state.FieldPosition=zones[name].Position
 state.FieldSize=vec.new(70,0,70)
end
function field.Find(pos)
 for name in field.FieldNames do if pos.X==zones[name].Position.X then return name end end
end
local items={Mob={},Field={},KillTime={},Aphid={},WindyMob={},Snowbear={},StickBug={}}
local quests={State={Priority={}},Refresh=function()end}
local remotes={IsPlayerFrozen=function()return false end}
local service={LocalPlayer=user,RunService={Heartbeat={Wait=coroutine.yield}}}
function a.a()return service end
function a.b()return true end
function a.B()return {Add=function(key,f)func[key]=coroutine.create(f)end} end
function a.f()return state end
function a.d()return remotes end
function a.i()return field end
function a.v()return {Items=items}end
function a.w()return quests end
local uses,walks={},{}
local walkOK,walkHook=true,nil
function a.aq()return {Run=function(_,options)table.insert(uses,options)end}end
function a.bC()return {Move=function(pos,name)
 table.insert(walks,{pos=pos,name=name})
 if walkHook then walkHook()end
 if walkOK then state.Root.Position=pos end
 return walkOK
end} end
local steps={}
function state.Humanoid:Move(dir,cam)table.insert(steps,dir)end
local n={GetSpawnerCooldown=true}
local f={ClientScripts={Listeners={}}}
local function e(_,__,id) if id=="CoconutCrab" then return 100 elseif id=="Missing"then error("missing")end end
local function x()return {MonsterTimes={CoconutCrab=950}}end
-- insert modules
local function tick(name,delta)
 time+=delta or 1
 local ok,e=coroutine.resume(func[name],0.1)
 assert(ok,e)
 assert(coroutine.status(func[name])=="suspended")
end
a.timers().Start()
tick("boss_timers",0)
assert(output.timer_crab=="椰子蟹：03:45" and output.timer_tunnel=="隧道熊：已刷新")
assert(output.timer_beetle=="甲虫王：01:23:45" and output.timer_snail=="树桩蜗牛：01:23:45" and output.timer_commando=="突击小鸡：01:23:45")
assert(output.timer_mob_ladybug=="瓢虫：已刷新 1/1")
sp.StumpSnail=nil
sp.CoconutCrab=nil
tick("boss_timers",1)
assert(output.timer_snail=="树桩蜗牛：暂时无法读取")
assert(output.timer_crab=="椰子蟹：00:00:49")
assert(a.timers().Read("Missing")==nil)
items.KillTime.CoconutCrab=time
tick("boss_timers",2)
assert(output.timer_crab=="椰子蟹：00:01:38")
time+=100
assert(a.timers().Read("CoconutCrab")==true)
print("Timers: 5 labels, attachment variants, ready, unavailable, stat cache and fresh kill ok")
local core=a.mobs_core()
local wanted=core.WantedMobs({{Type="Mob",MonsterType="Werewolf"},{Type="Mob",MonsterType="Spider"}})
assert(wanted.werewolf and wanted.spider and not wanted.beetle)
local seen={}
for id,info in core.SPAWNERS do
 local target=core.Next({[info.Setting]=true},{},function(name)return id==name end,{},state.Root.Position,function(name)return vec.zero end)
 assert(target.Field==info.Field and target.Spawners[1]==id)
 seen[info.Setting]=true
end
for _,key in {"ladybug","beetle","spider","scorpion","mantis","werewolf"}do assert(seen[key])end
local runner=a.g()
local buffOn=false
cfg.pop_star=true
state.FarmingField=zones[cfg.field]
function remotes.GetBuffInfo(name) if name=="Pop Star Aura" and buffOn then return 50 end end
a.bT()
a.mondo()
a.bosses()
a.mobs()
a.b_()
a.avoid_mondo()
a.b6()
local visits={}
runner.Add("simulated_field",function(context)
 state.Root.Position=state.FieldPosition
 table.insert(visits,{state.FieldName,context.IgnoreConvert,context.Loot,context.Origin,context.Avoid})
 return true
end,true)
runner.EnabledTasks.simulated_field=true
a.bR().Start()
tick("farm")
tick("farm")
assert(state.FieldName==cfg.field)
tick("farm",3)
tick("farm",3)
assert(state.FieldName=="Mushroom Field")
tick("farm")
assert(visits[#visits][1]=="Mushroom Field" and visits[#visits][2])
labels.MushroomBush.Visible=true
labels.MushroomBush.Text="00:50"
tick("farm")
tick("farm")
assert(visits[#visits][3])
for i=1,5 do tick("farm")end
assert(state.FieldName==cfg.field)
set("ladybug",false)
set("quest_enabled",true)
set("quest_mobs",true)
quests.State.Priority={{Type="Mob",MonsterType="Spider"}}
labels["Spider Cave"].Visible=false
for i=1,3 do tick("farm",3)end
assert(state.FieldName=="Spider Field")
set("quest_mobs",false)
tick("farm")tick("farm")
assert(state.FieldName==cfg.field)
print("All 16 spawners; scheduler farm -> hunt -> loot -> return and quest-only targets, cancel ok")
items.Mondo=node("Mondo Chick")
state.Bees=24
set("mondo",true)
tick("farm")
assert(state.FieldName==cfg.field)
state.Bees=25
cfg.mondo_time=10
tick("farm")
assert(state.FieldName==cfg.field)
tick("farm",301)
assert(state.FieldName=="Mountain Top Field")
tick("farm")
items.Mondo.Parent=nil
items.Mondo=nil
tick("farm")
tick("farm")
assert(state.FieldName==cfg.field)
local c=a.keep_away_core()
assert(c.LeadsInto(vec.new(0,0,0),vec.new(20,0,0),vec.new(10,0,0),4))
assert(not c.LeadsInto(vec.new(0,0,0),vec.new(-20,0,0),vec.new(10,0,0),4))
print("Mondo: bee gate, delay, fight, return and shared movement geometry ok")
set("mondo",false)
set("quest_mobs",true)
quests.State.Priority={{Type="Mob",MonsterType="Mondo Chick"}}
items.Mondo=node("Mondo Chick")
tick("farm")
assert(state.FieldName=="Mountain Top Field")
quests.State.Priority={}
tick("farm") tick("farm")
assert(state.FieldName==cfg.field)
items.Mondo=nil
local aphid=node("Aphid")
aphid.Class="Model"
aphid.HumanoidRootPart=node("HumanoidRootPart",state.Root.Position.X)
items.Aphid[aphid]={Field=state.FieldName,Root=aphid.HumanoidRootPart}
quests.State.Priority={{Type="Mob",MonsterType="Aphid"}}
tick("farm")
assert(visits[#visits][4]==aphid.HumanoidRootPart.Position)
quests.State.Priority={}
tick("farm")
assert(not visits[#visits][4])
items.Aphid[aphid]=nil
set("quest_mobs",false)
set("mondo",true)
print("Quest-only Mondo, Aphid, stop after completion and resume farming OK")
