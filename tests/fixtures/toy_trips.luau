local now=100
local os={clock=function()return now end}
local cfg={toys_enabled=true,vials_donate=true,vials_min=5,glider=true}
local data={Eggs={CloudVial=3},SystemTimes={}}
local function idle()end
local function yes()return true end
local function platform(_,n)
 if n=="Wind Shrine" or n=="Mythic Meteor Shower" or n=="Free Royal Jelly Dispenser" then
  return {FindFirstChild=function()return {Position=vec.new(if n=="Wind Shrine" then 2 else 30,0,0),IsA=yes}end}
 end
end
local workspace={GetServerTimeNow=os.clock,NPCs={FindFirstChild=platform},Toys={FindFirstChild=platform}}
local state={Context={},Root={Position=vec.zero},Console={Status=idle}}
local config={State=cfg,Values=cfg}
local changes,scheduled={},{}
config.OnChange=function(k,v)changes[k]=v end
config.Subscribe=config.OnChange
local trips,donations,glides=0,0,0
local remote={Cache=function()return data end,Event={
 WindShrineDonation=function(item,n)assert(n==3 and item=="CloudVial")donations+=1 end,
 WindShrineTrigger=function()data.SystemTimes.WindShrine=now end}}
local function route(_,_,cannon,_,_,_,glide)
 assert(glide and not cannon)
 glides+=1
 return {"flight"}
end
-- insert modules
local function mock(k,v)creators["@s/"..k]=function()return v end end
mock("types",{}) mock("state",state) mock("core/config",config) mock("remotes",remote)
mock("services",{WaitWhile=function(check)return not check() end})
mock("core/manager",{Add=function(k,v)scheduled[k]=v end,Cancel=idle})
mock("movement/shops",{GummyBearShop=vec.new(1000,0,0)})
mock("movement",{}) mock("movement/pathfinding",{GetPath=route})
mock("movement/pathfinding/travel",{Sort=function(stops)return stops end})
mock("features/quests",{State={Toys={}}}) mock("features/boosts",{})
mock("features/gingerbread_house",idle)
local shrine=require("@s/features/wind_shrine")
local used={}
mock("features/toys",{Routed={},
 GetCooldown=function(name,_,d)return if name=="Wind Shrine" then shrine.GetCooldown(d) else if used[name] then 30 else 0 end,
 DoToy=function(name,toy,points)
  trips+=1
  if name=="Wind Shrine" then return shrine.Donate() end
  assert(points[1]=="flight") used[name]=true return true
 end})
require("@s/tasks/main/toys")
local function tick()assert(scheduled.toys(state.Context))end
tick() assert(trips==0)
cfg.vials_min=3
changes.vials_min(3)
tick() tick()
assert(trips==1 and donations==1)
cfg.meteor=true cfg.dispenser_royaljelly=true
changes.glider()
tick()
assert(trips==3 and glides==2 and used["Mythic Meteor Shower"] and used["Free Royal Jelly Dispenser"])
print("Toys: immediate Cloud Vial threshold change, donation cooldown and both glider trips OK")
