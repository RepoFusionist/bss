local now=100
local os={clock=function()return now end}
local cfg={rbc_enabled=true,rbc_disable_at_round_min=15,rbc_homepage=true,rbc_homepage_min=3,
 rbc_reroll_upgrades=false,planters_nectar_fields_bl={},planters_nectar_comforting=true,
 planters_nectar_comforting_p=1,planters_nectar_comforting_min=2,planters_nectar_allowed_planters={}}
local active={Round=4,RoundState="Complete",ActiveUpgrades={{"Homepage",1}}}
local info={RoboChallenges={HighestRound=14,ActiveChallenge=active},Eggs={Cog=100,RedDrive=5,WhiteDrive=5,BlueDrive=5}}
local callbacks={}
local events=setmetatable({},{__index=function(_,key)
 return {OnClientEvent={Connect=function(_,fn)callbacks[key]=fn end}}
end})
local calls={}
local player={PlayerGui={ScreenGui={FindFirstChild=function()end}},CoreStats={Honey={Value=1000000}}}
local function log(s)table.insert(calls,s)end
local ctx={}
local state={Context=ctx,Root={Position="Rose"},Console={Status=function()end}}
local plants={}
local remote={Cache=function()return info end,Events=events,Event={
 RoboBearUpgradeSelect=function(i)log("buy"..i)end,
 RoboBearRoundStart=function()log("start")end,
 RoboBearReroll=function()log("reroll")end,
 RoboBearBeeSelect=function(i)log("bee"..i)end,
 PlayerActivesCommand=function()error("planted during round")end,
 PlanterModelCollect=function()error("harvested during round")end},
 RBCUpgrades={GetUpgrades=function()return {Homepage={MaxStacks=3}}end},
 GetPlanters=function()return plants end,PlanterTypes={Paper={DisplayName="Paper Planter"}}}
local run={}
local testFields
local function move() active.RoundState="Running" return true end
local workspace={FlowerZones={FindFirstChild=function()return {Position="Rose"}end}}
-- insert modules
local function mock(k,t)creators["@s/"..k]=function()return t end end
for _,k in {"types","movement/shops","features/equipment","tasks","movement/pathfinding/travel"}do mock(k,{})end
mock("listeners/state",{Items={}})
mock("movement/pathfinding/travel",{Sort=function(entries)return entries end})
mock("services",{LocalPlayer=player,RunService={}})
mock("core/config",{State=cfg,Values=cfg,OnChange=function()end})
mock("core/listeners",{Add=function()end})
mock("core/manager",{Add=function(k,v)run[k]=v end,Cancel=function()end})
mock("state",state)
mock("remotes",remote)
mock("movement",{Move=move})
mock("movement/field",{Find=function(s)return s end})
mock("utils/constants/planters/nectars",{"Comforting"})
mock("utils/constants/planters/nectar_fields",{Comforting={"Rose","Bamboo","Pine","Blue"}})
local last={}
mock("features/planters",{State={LastFields=last},RetryAt={},GetNectar=function()return "Refreshing" end,
 GetNectarHours=function()return 0 end,GetAvailable=function()return {}end,
 FindBest=function(_,fields)testFields=fields end})
local rbc=require("@s/features/rbc")
require("@s/tasks/main/rbc")
require("@s/tasks/main/planter_field")
local function offer()
 callbacks.RoboBearUpgradeSelect({{"Homepage",1}})
 now+=1
 run.rbc(ctx)
end
offer() offer()
assert(calls[1]=="buy1" and calls[2]=="start" and #calls==2)
active.Round=5
offer()
assert(calls[3]=="buy1")
callbacks.RoboBearRoundEnd()
assert(next(rbc.State.Purchased)==nil)
ctx.Cancelled=false
active.ActiveUpgrades[1][2]=3
offer()
assert(calls[4]=="start")
cfg.rbc_cog_upgrades=true
local cogdefs={Flag={BuffMods={{Type="RBCMonetize"}}},Numeric={BuffMods={{Type="CogsPerRound",Value=2}}}}
assert(rbc.ChooseUpgrade({{"Flag",5}},active,5,cfg,cogdefs)==1)
assert(rbc.ChooseUpgrade({{"Flag",5},{"Numeric",5}},active,5,cfg,cogdefs)==2)
cfg.rbc_cog_upgrades=false
assert(not rbc.ChooseUpgrade({{"Flag",5}},active,5,cfg,cogdefs))
active.ActiveUpgrades[1][2]=1
cfg.rbc_reroll_upgrades=true cfg.rbc_reroll_upgrades_max=1
offer() offer() offer()
assert(calls[5]=="buy1" and calls[6]=="reroll" and calls[7]=="start")
cfg.rbc_reroll_bees=true cfg.rbc_reroll_bees_max=1
remote.StatTools={GetBeeFile=function()return {Type="Basic",Lvl=6}end,HasEventBee=function()return true end}
remote.BeeTypes={Get=function()return {}end}
local function bees()
 callbacks.RoboBearBeeSelect({{1,1}})
 now+=1
 run.rbc(ctx)
end
bees() bees()
assert(calls[8]=="reroll" and calls[9]=="bee1")
active.Round+=1
active.RoundBeeRerolls=1
bees()
assert(calls[10]=="bee1" and rbc.State.UpgradeRerolls==0 and rbc.State.BeeRerolls==0)
active.RoundBeeRerolls=0
bees()
assert(calls[11]=="reroll")
callbacks.RoboBearRoundEnd()
ctx.Cancelled=false
assert(not rbc.CanBuyDrive("Glitched",info,1000000))
info.RoboChallenges.HighestRound=15
assert(rbc.CanBuyDrive("Glitched",info,1000000))
assert(not rbc.CanBuyDrive("Glitched",info,999999))
info.Eggs.Cog=99
assert(not rbc.CanBuyDrive("Glitched",info,1000000))
info.Eggs.Cog=100
info.Eggs.BlueDrive=4
assert(not rbc.CanBuyDrive("Glitched",info,1000000))

local harvest=require("@s/features/planters/harvest")
assert(harvest.IsSmoking({Smoking=true}) and harvest.IsSmoking({Puffshroom=true}))
assert(not harvest.IsSmoking({}))
local bulb={FindFirstChild=function()return {IsA=function(_,kind)return kind=="ParticleEmitter"end,Enabled=true}end}
assert(harvest.IsSmoking({BulbPart=bulb}))
assert(not harvest.CanHarvest({Type="Paper",Smoking=true},{IgnoreSmoking=true}))
local nectar=require("@s/features/planters/nectar")
plants={{Field="Bamboo",FieldDeg=0.02},{Pos="Rose",FieldDeg=0.01}}
last.Comforting="Blue"
cfg.planters_nectar_fields_bl.Pine=true
nectar.Plant()
assert(table.concat(testFields,",")=="Rose")
cfg.planters_nectar_ignore_field_degradation=true
nectar.Plant()
assert(table.concat(testFields,",")=="Rose,Bamboo,Blue")
plants={}
local planting=require("@s/features/planters/plant")
cfg.rbc_enabled=false
active.RoundState="Running"
assert(not planting.CanPlant() and run.planter_field(ctx)==true)
active.RoundState="Complete"
assert(planting.CanPlant())
assert(not planting.Plant("Paper","Rose"))
active.RoundState="Lost"
assert(not harvest.HarvestAny({{Type="Paper",Pos="Rose",Active=true,ActorID=3}}))
assert(active.RoundState=="Running")
print("Round menus, upgrade dedup, next round, drive gate, smoking, degraded fields and mid-trip pause OK")
