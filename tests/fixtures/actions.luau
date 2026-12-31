local Vector3=vec
local now=10000
local os={clock=function()return now end}
local function obj(name,kind,value)
 local v={Name=name,Position="Rose Field",Parent=true,Value=value}
 function v:FindFirstChild(k)return self[k]end
 function v:IsA(k)return kind==k end
 return v
end
local workspace=obj("World")
workspace.Toys=obj("Toys")
workspace.NPCs=obj("NPCs")
function workspace:GetServerTimeNow()return now end
local function machine(folder,name)
 local v=obj(name)
 v.Platform=obj("Platform","BasePart")
 v.Cooldown=obj("Cooldown","NumberValue",10)
 folder[name]=v
 return v
end
local toy=machine(workspace.Toys,"Special Toy")
toy.CostAmount=obj("CostAmount","IntValue",3)
local match=machine(workspace.Toys,"Memory Match")
machine(workspace.Toys,"Mega Memory Match").CostAmount=obj("CostAmount","IntValue",2)
match.CostAmount=obj("CostAmount","IntValue",2)
machine(workspace.Toys,"Blender")
machine(workspace.Toys,"Ant Challenge")
machine(workspace.NPCs,"Wind Shrine")
local task={wait=function()end}
local cfg={quest_enabled=true,quest_motherbear=true,quest_claim={},autofarm=true,quest_rj_bee_bl={}}
local callbacks,fn,enabled={},{},{}
local function subscribe(k,f)
 callbacks[k]=callbacks[k] or {}
 table.insert(callbacks[k],f)
end
local function set(k,v)
 cfg[k]=v
 for _,f in callbacks[k] or {} do f(v) end
end
local config={State=cfg,Values=cfg,Subscribe=subscribe,OnChange=subscribe,Set=set,Defaults={planters_rewards_enabled=false}}
local calls={}
local function record(...)table.insert(calls,{...})end
local ctx={}
local console={Status=function()end,Log=function()end,Error=function()end}
local state={Root={Position="Rose Field"},Context=ctx,Console=console,Active=true,Bees=44,FieldName="Rose Field"}
local user={Name="User",Honeycomb={Value=true},CoreStats={Honey={Value=0}}}
local others={user}
local self={Lvl=2,Type="Basic"}
local data={Eggs={},Quests={Active={{Name="Test"}}},Honeycomb={x1={y1=self}},PlayerActiveTimes={},SystemTimes={},Settings={},Honey=0,ToyTimes={}}
local quest={NPC="Mother Bear",Name="Test",Tasks={}}
local progress,boosts={},{}
local definitions={Treat={TreatValue=10},RoyalJelly={},JellyBeans={DisplayName="Jelly Beans",Usable=true},Oil={Usable=true,UseCooldown=10},Blueberry={DonatableToWindShrine=true,TreatValue=4}}
local function no() return false end
local function yes() return true end
local items={Aphid={}}
local phase="Start"
local npc={Name="Mother Bear",Events={{Type="Single Quest",Quest="Test"}},Model=machine(workspace.NPCs,"Mother Bear")}
local dialog={Visible=false}
local remote={
 Cache=function()return data end,QuestData={Test=quest},QuestProgress=function()return progress end,
 GetEggType=function(k)return definitions[k]end, HiveNear=yes,GetAutoJellyTools=function()end,
 NPCData={["Mother Bear"]=npc},GetNextEventPhase=function()return 1,phase end,ResolveOverrideEvent=function()end,
 BlenderRecipe=function(k)if k=="Gumdrops"then return {Ingredients={{Category="Eggs",Type="Blueberry",Amount=3}},Time=10} end end,
 StatTools={GetTotalPlaytime=function()return now end,CheckReqs=yes},
 Event={
  WindShrineDonation=function(k,n)record("donate",k,n) return {}end,
  WindShrineTrigger=function()record("trigger")end,
  PlayerActivesCommand=function(v)record("active",v.Name)end,
  BlenderCommand=function(cmd,o)record(cmd,o) return o end,
  ItemPackageEvent=function(cmd,o)record(cmd,o) return true end,
  GetBondToLevel=function()return 39,2 end,
  ConstructHiveCellFromEgg=function(x,y,k,n)record("feed",k,n,x,y) return data.Eggs[k]-n,true end,
 },
 RefreshCache=function()data.BlenderState=nil end,
 Button=function(group,check,_,v)if check then return "Go","Green" end record(group,v.Name) dialog.Visible=true end,
 Events=obj("Events"),GetPlanters=function()return {} end,
 GetBuffTile=function(k)return boosts[k]end,GetBuffInfo=function()end,
}
local abort=false
local move={Move=function(_,name)if abort then ctx.Cancelled=true end return true end,GummyLeave=yes}
-- insert modules
local function mock(k,v)creators["@s/"..k]=function()return v end end
mock("types",{})
mock("core/manager",{Add=function(k,f)fn[k]=f end,Cancel=function(k,v)enabled[k]=v end})
mock("core/config",config)
mock("state",state)
mock("services",{Players={GetPlayers=function()return others end},RunService={},LocalPlayer=user,
 ReplicatedStorage=obj("Storage"),WaitWhile=no,Lighting={ClockTime=23}})
mock("movement",move)
mock("movement/shops",{TreatShop="Treat Shop"})
mock("movement/pathfinding",{GetPath=yes})
mock("movement/pathfinding/travel",{Sort=function(v)return v end})
mock("movement/field",{FieldNames={["Rose Field"]=true},Find=function(pos)return pos end,Set=function(s)state.FieldName=s end})
mock("remotes",remote)
mock("remotes/secure_call",function(f,_,...)return f(...)end)
mock("listeners/state",{Items=items})
mock("utils/bear_priorities",{Parse=function()return {} end})
mock("features/dialog",{Gui=dialog})
mock("features/field_available",yes)
mock("listeners/events/flowers",yes)
mock("features/vicious_daily",{Claimed=yes})
mock("features/planters",{RetryAt={}})
mock("features/planters/quests",{Harvest=no,IsForQuests=no,Plant=yes})
mock("features/planters/rewards",function()record("reward") return false,{} end)
for _,k in {"features/wind_shrine","tasks","features/reach","features/boosts","features/dodge","core/listeners",
 "utils/constants/planters/nectars","utils/constants/planters/nectar_presets","features/planters/nectar","features/planters/cycles","features/planters/manual"}do mock(k,{})end
local q=require("@s/features/quests")
local tools=require("@s/features/toys")
for _,name in {"Free Royal Jelly Dispenser","Mythic Meteor Shower"} do
 local v=machine(workspace.Toys,name)
 cfg.cannon,cfg.glider=false,true
 data.EquippedParachute="Parachute"
 assert(tools.GetCooldown(name,v,data)>0)
 data.EquippedParachute="Glider"
 assert(tools.GetCooldown(name,v,data)==0)
 cfg.glider=false
 assert(tools.GetCooldown(name,v,data)>0)
 cfg.cannon=true
 assert(tools.GetCooldown(name,v,data)==0)
end
tools.DoToy=function(name)record("toy",name) return not name:find("Memory Match",1,true) end
for _,name in {"quests_priority","claim_quests","boosters","ant_challenge","vicious","planters"}do require("@s/tasks/main/"..name)end
local function scenario(info,done,total,delay)
 table.clear(calls)
 now+=delay or 61
 quest.Tasks={info}
 progress={{if done==total then 1 else 0,done or 0,total or 1}}
 if not done then progress[1][1]=0 end
 ctx.Cancelled=false
 q.Reset()
 return fn.quests_priority(ctx)
end
local function expect(k,item,n)
 local c=calls[1]
 assert(c and c[1]==k and (item==nil or c[2]==item) and (n==nil or c[3]==n),k.." expected, got "..tostring(c and c[1]))
end
local function none()assert(#calls==0,tostring(calls[1] and calls[1][1]))end
local feed={Type="Feed Treats",Item="Treat"}
data.Eggs.Treat=9
scenario(feed) none()
set("quest_feed_bees",true)
assert(scenario(feed,2,8)==false) expect("feed","Treat",6)
scenario(feed,0,2,1) none()
scenario(feed,2,2) none()
scenario({Type="Use Items",Item="Treat"},0,10) expect("feed","Treat",3)
set("quest_level_bees",true)
set("quest_treats",true)
local level={Type="Have Bees",Level=3,BeeType="Basic"}
scenario(level) none()
data.Honey=q.TreatCost(0,10)
scenario(level) expect("Purchase") assert(calls[1][2].Amount==10)
scenario(level) expect("feed","Treat",2)
self.Lvl=3
scenario(level) none()
self.Lvl=2
set("quest_rj",true)
data.Eggs.RoyalJelly=9
local rj={Type="Use Items",Item="RoyalJelly"}
self.Gifted=true scenario(rj) none()
self.Gifted=nil cfg.quest_rj_bee_bl.BasicBee=true scenario(rj) none()
cfg.quest_rj_bee_bl={Basic=true} scenario(rj) none()
cfg.quest_rj_bee_bl={BasicBee=true}
cfg.quest_rj_bee_bl.BasicBee=nil data.Settings.RollToMythic=true scenario(rj) none()
data.Settings={} scenario(rj) expect("feed","RoyalJelly",1)
set("quest_items",true)
data.Eggs.Oil=3
local use={Type="Use Items",Item="Oil"}
scenario(use) expect("active","Oil")
scenario(use,nil,nil,1) none()
data.Eggs.Oil=0 scenario(use) none()
set("quest_windshrine",true)
data.Eggs.Blueberry=11
local donation={Type="Donate To Wind Shrine",Item="Blueberry"}
abort=true scenario(donation,0,20) none()
abort=false scenario(donation,0,20) expect("donate","Blueberry",11) assert(calls[2][1]=="trigger")
scenario(donation) none()
set("quest_craft",true)
local craft={Type="Craft Ingredients"}
scenario(craft,0,6) expect("PlaceOrder") assert(calls[1][2].Count==3)
data.BlenderState.StartTime=now
scenario(craft,0,6,16) none()
scenario(craft) expect("StopOrder")
set("quest_share_beans",true)
data.Eggs.JellyBeans=2
local share={Type="Share Jelly Beans"}
scenario(share) none()
others[2]={Character={PrimaryPart={Position="Rose Field"}}}
scenario(share) expect("active","Jelly Beans")
scenario(share,nil,nil,10) none()
set("quest_toys",true)
local exact={Type="Use Toy",Toy="Special Toy"}
scenario(exact) none()
data.Eggs.Ticket=3
scenario(exact) expect("toy","Special Toy")
set("quest_memory_match",true)
local pairs={Type="Match Pairs"}
data.Eggs.Ticket=1 scenario(pairs) none()
data.Eggs.Ticket=2 scenario(pairs) expect("toy","Memory Match") assert(#calls==1)
data.ToyTimes["Mega Memory Match"]=now
scenario(pairs,nil,nil,1) none()
set("quest_enabled",false) scenario(pairs) none()
set("quest_enabled",true)
set("quest_ants",true)
data.Eggs.AntPass=1
scenario({Type="Defeat Monsters",MonsterType="Army Ant"})
assert(q.Wants("Ant") and enabled.ant_challenge) fn.ant_challenge(ctx) expect("Toys","Ant Challenge")
set("quest_mobs",true)
scenario({Type="Defeat Monsters",MonsterType="Vicious"})
assert(q.Wants("Vicious Bee") and enabled.vicious)
items.Vicious={Instance=obj("Vicious"),Root=obj("Root","BasePart"),Lvl=8,Gifted=false}
assert(fn.vicious(ctx)=="farm")
scenario({Type="Defeat Monsters",MonsterType="Aphid"})
assert(q.Wants("Aphid") and fn.vicious(ctx)==true)
set("quest_puffs",true)
cfg.puffs_fields_bl={} cfg.puffs_min_time=10
scenario({Type="Defeat Puffshrooms",Zone="Rose Field",Level=6,Rarity="Epic"})
local puff=require("@s/features/puffshrooms")
local p={Field="Rose Field",Level=5,Rarity=3,TimeLabel={Text="45s"}}
assert(not puff.IsAllowed(p)) p.Level=6 p.Rarity=2 assert(not puff.IsAllowed(p)) p.Rarity=3 assert(puff.IsAllowed(p))
set("quest_planters",true)
scenario({Type="Collect Items",Item="Oil",Source={"Planter","Other"}})
assert(q.State.Planters[1].Item=="Oil")
set("quest_planters",false)
set("planters_rewards_enabled",true)
data.RoboChallenges={ActiveChallenge={Round=3,RoundState="Running"}}
set("rbc_enabled",false)
assert(enabled.planters and fn.planters(ctx)==true) none()
data.RoboChallenges.ActiveChallenge.RoundState="Complete"
assert(enabled.planters) fn.planters(ctx) expect("reward")
data.RoboChallenges=nil
set("planters_rewards_enabled",false) assert(not enabled.planters)
table.clear(calls)
fn.claim_quests(ctx) expect("NPCs","Mother Bear")
table.clear(calls) phase="Finish" now+=2 fn.claim_quests(ctx) none()
set("quest_claim",{["Mother Bear"]=true}) fn.claim_quests(ctx) expect("NPCs","Mother Bear")
set("boosters_enabled",true)
set("boosters_allowed",{Glitter=true,["Field Dice"]=true,["Red Field Booster"]=true})
cfg.boosters_required=true cfg.boosters_wanted=5 cfg.boosters_dice_time=90
data.Eggs.Glitter=1 data.Eggs.FieldDice=2
table.clear(calls) fn.boosters(ctx) none()
data.ToyTimes["Red Field Booster"]=now
local tile={TimerStart=now,TimerDur=90,Combo=4}
boosts["Rose Field Boost"]=tile
now+=6 fn.boosters(ctx) expect("active","Glitter")
table.clear(calls) now+=6 fn.boosters(ctx) expect("active","Field Dice")
table.clear(calls) tile.Combo=5 now+=6 fn.boosters(ctx) none()
tile.Combo=2 set("boosters_fields_bl",{["Rose Field"]=true}) fn.boosters(ctx) none()
data.Eggs.Oil=1 cfg.materials_oil=true cfg.materials_oil_after_interval=true
data.PlayerActiveTimes.Oil=nil
local mats=require("@s/features/materials")
mats.Run(ctx,{Skip=true},data,true) none()
mats.Run(ctx,{Skip=true,UseConfig=true},data,true) expect("active","Oil")
-- Seasonal priority must work without the separate bear-order option.
cfg.quest_xmas=true cfg.quest_xmas_prio=true cfg.quest_bear_priority=false
cfg.quest_pollen=true cfg.quest_planters=true cfg.quest_toys=true cfg.quest_puffs=true
quest.Tasks={{Type="Collect Pollen",Zone="Rose Field"},{Type="Use Toy",Toy="Special Toy"},
 {Type="Defeat Puffshrooms",Zone="Rose Field"},{Type="Collect Items",Source="Planter",Item="Oil"}}
progress={{0,0,1},{0,0,1},{0,0,1},{0,0,1}}
local festive=table.clone(quest)
festive.Name="Winter" festive.Theme="Xmas"
festive.Tasks=table.clone(quest.Tasks)
festive.Tasks[4]={Type="Collect Nectar",NectarType="Comforting"}
data.Quests.Active[2]={Name="Winter"} remote.QuestData.Winter=festive
q.Reset() q.Refresh()
for _,key in {"List","Priority","Puffshrooms","Planters"} do
 assert(#q.State[key]==2 and q.State[key][1].Theme=="Xmas",key)
end
cfg.quest_xmas=false q.Reset() q.Refresh()
for _,key in {"List","Priority","Puffshrooms","Planters"} do
 assert(#q.State[key]==1 and not q.State[key][1].Theme,key)
end
print("Four seasonal quest queues, seasonal opt-out and manual round yield OK")
print("Quest parsing -> action, supplies, cancellation, cooldowns, toys, ant, Vicious, puffs, claims, independent rewards, boosts and RBC materials OK")
