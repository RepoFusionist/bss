local time=250
local os={clock=function()return time end}
local task={wait=coroutine.yield}
local payload,last,reply,requests=nil,nil,204,0
local function request(o)
 requests+=1 last={url=o.Url,payload=payload}
 return {StatusCode=reply,Body="ok"}
end
local function no()return false end
local function yes()return true end
local function idle()end
local workspace={FindFirstChild=idle,GetServerTimeNow=os.clock}
local FS={}
local function isfile(k)return FS[k]~=nil end
local function writefile(k,t)FS[k]=t end
local function readfile(k)return FS[k] end
local DateTime={now=function()return {ToIsoDate=function()return "time" end}end}
local state={Active=true,Notify=idle}
local user={Name="Test",FindFirstChild=idle}
local service={LocalPlayer=user,HttpService={JSONEncode=function(_,v)payload=v return "{}"end}}
local signals={}
local remote={Events={},QuestData={},PlanterTypes={},StickerTypes={},GetEggType=idle,GetStickerTypeByID=idle,
 GetBeequipType=idle,GetPlanters=function()return {}end,Cache=function()return {Quests={Completed={}}}end}
function remote.Events:FindFirstChild(name)
 return {IsA=yes,OnClientEvent={Connect=function(_,fn)signals[name]=fn return {} end}}
end
local thread
local function begin(name,fn)
 if name=="webhook" then
  thread=coroutine.create(fn)
  assert(coroutine.resume(thread))
 else fn() end
end
-- insert modules
local function mock(k,v)creators["@s/"..k]=function()return v end end
mock("types",{}) mock("state",state) mock("services",service)
mock("remotes",remote) mock("features/session_stats",{})
mock("core/tasks",{Get=idle,Add=begin,Cancel=idle})
mock("core/listeners",{Add=idle})
mock("movement/field",{Find=function()return "Field" end})
local config=require("@s/core/config")
local cfg=config.State
local function set(k,v)config.Set(k,v,true)end
assert(config.IsPrivate("rejoin_url") and config.ValidName("采集") and not config.ValidName("../x") and not config.ValidName("_autoload"))
assert(config.GetSliderValue(0/0,3,6)==3 and config.GetSliderValue(5,1,9,0)==5)
local fired=0
local unsubscribe
unsubscribe=config.Subscribe("setting",function()unsubscribe() end)
config.Subscribe("setting",function()fired+=1 end)
set("setting",true) assert(fired==1)
local function instance()
 local o={Destroying={}}
 function o.Destroying:Once(cb)o.destroy=cb end
 return o
end
local old,new=instance(),instance()
config.BindUpdate(old,"slot",no) config.BindUpdate(new,"slot",yes)
old.destroy() assert(config.GetUpdateEvent("slot")==yes)
local urls=require("@s/features/rejoin_url")
local integration=require("@s/integrations")
assert(not urls.SetUrl("http://bad.example/test"))
assert(urls.SetUrl([[loadstring(game:HttpGet("https://example.test/script"))()]]))
assert(urls.GetUrl()=="https://example.test/script" and integration.GetUrl("script.lua"):find("example.test",1,true))
-- Execute the exact queued string with fake transport, clock and compiler.
local function queued(mode,url)
 local downloads,waits,runs,compiles=0,0,0,0
 local flags={atlas=mode=="loaded",loading=mode=="starting"}
 local source=integration.GetUrl("script.lua")
 local run=assert(loadstring("return function(game,task,_G,loadstring)\n"..source.."\nend"))()
 local function get(_,address)
  assert(address==url) downloads+=1
  if mode=="interrupt" then flags.loading=true end
  if mode=="errors" or mode=="other" or (mode=="retry" and downloads==1) then error("network") end
  if mode=="retry" then return ({[2]=" ",[3]="invalid",[4]="broken"})[downloads] or "ready" end
  return "ready"
 end
 local function compile(code)
  compiles+=1
  if code=="invalid" then return nil end
  if code=="broken" then error("compile") end
  assert(code=="ready")
  return function()runs+=1 if mode=="runtime" then error("run")end end
 end
 local function wait(t)assert(t==5)waits+=1 if mode=="other" then flags.atlas=true end end
 local ok=pcall(run,{HttpGet=get},{wait=wait},flags,compile)
 assert(ok==(mode~="runtime"))
 return table.concat({downloads,waits,compiles,runs},",")
end
assert(queued("retry",urls.GetUrl())=="5,4,3,1")
assert(queued("errors",urls.GetUrl())=="5,4,0,0")
assert(queued("other",urls.GetUrl())=="1,1,0,0" and queued("interrupt",urls.GetUrl())=="1,0,0,0")
assert(queued("loaded",urls.GetUrl())=="0,0,0,0" and queued("starting",urls.GetUrl())=="0,0,0,0")
assert(queued("runtime",urls.GetUrl())=="1,0,1,1")
assert(urls.SetUrl("") and integration.GetUrl("script.lua"):find("/atlas/bss.lua",1,true))
assert(queued("ready","https://bot.sunxiaochuan258.de5.net/atlas/bss.lua")=="1,0,1,1")
reply=201 assert(integration.Req({},"")=="ok") reply=402 assert(not integration.Req({},"")) reply=204
local events=require("@s/integrations/webhook_events")
local webhook=require("@s/integrations/webhook")
local pollen=require("@s/features/balloon_pollen")
assert(pollen.Parse("1.5M")==1500000 and pollen.Parse("20%")==nil and pollen.Same(101,100,4,3))
require("@s/listeners/events/webhook")
local item=signals.ServerItemPackEvent
local monster=assert(signals.ServerMonsterEvent)
monster({Action="Kill",MonsterType="Ladybug"})
assert(events.Summary()=="")
item("Give",{Category="Eggs",Type="Off"})
local batch={} events.Snapshot(batch) assert(#batch==0)
set("webhook",true) set("webhook_interval",1) set("webhook_url","https://discord.com/api/webhooks/1/normal")
for _,category in {"items","balloon","console","planters","stickers","beequips","drives","dappershop","nectars","quest_done","disconnect"}do
 set("webhook_"..category,true)
end
item("Give",{Category="Eggs",Type="Treat"})
item("Give",{Category="Eggs",Type="Treat"})
item("Give",{Category="Pollen",Amount=450})
item("Give",{Category="Pollen",Amount=120,Source="Balloon"})
item("Give",{Category="Eggs",Type="Blue Drive"})
item("Give",{Category="Sticker",Type="Smile"})
item("Give",{Category="Beequip",Type="Charm",Source="Dapper Bear Shop"})
signals.PlanterModelLoad(1,user,{}, "Blue",0,nil,nil,nil,true)
signals.PlanterModelCollectFinish(1,{})
signals.ServerQuestEvent("Complete",{"QuestA"})
signals.ServerBuffEvent("Apply","Comforting Nectar",time,100)
monster({Action="Kill",MonsterType="Ladybug",Amount=3})
monster({Action="Kill",MonsterType="Rage Aphid"})
monster({Action="Kill",MonsterType="Coconut Crab"})
monster({Action="Kill",MonsterType="Windy Bee",Amount=5})
monster({Action="Kill",MonsterType="Gifted Vicious Bee",Amount=2})
monster({Action="Kill"}) monster({Action="Damage",MonsterType="Ladybug"})
monster({Action="Kill",MonsterType="Ladybug",Amount=-10})
events.Stat("Sprouts Planted") events.Stat("Total Sprouts",2)
events.Stat("invalid") events.Stat("Total Bug Kills",math.huge)
local summary=events.Summary()
for _,v in {"普通怪击杀：4","首领击杀：1","风之蜜蜂击杀：5","凶恶蜂击杀：2","种植幼苗：1","采集幼苗：2","气球花粉：120","收获种植器：1"} do
 assert(summary:find(v,1,true),v)
end
assert(#summary:split("\n")==8)
events.Record("console","https://private.invalid/a")
events.Record("console","message")
local fields={}
local acknowledge=events.Snapshot(fields)
local got={}
for _,f in fields do got[f.name]=f.value end
assert(got["气球新增花粉"]=="120" and got["物品"]=="+1 Treat" and got["控制台"]=="message")
assert(got["贴纸"] and got["蜜蜂装备"] and got["数字蜂驱动器"] and got["绅士熊商店"] and got["任务"] and got["花蜜"])
assert(got["种植器"] and got["收获种植器"]=="1")
events.Record("items","new")
acknowledge()
local pending={} events.Snapshot(pending) assert(#pending==1 and pending[1].value=="new")
webhook.Refresh()
reply=500 assert(coroutine.resume(thread)) assert(last.url==cfg.webhook_url)
local function checkpayload(status)
 local data={}
 for _,f in last.payload.embeds[1].fields do data[f.name]=f.value end
 assert(data["本次累计"]==summary and data["自动采集"]==status)
 assert(#last.payload.embeds[1].fields<=25)
end
checkpayload("已关闭")
set("autofarm",true)
local retry={} events.Snapshot(retry) assert(#retry==1)
reply=204 assert(coroutine.resume(thread))
checkpayload("已开启")
assert(events.Summary()==summary)
local done={} events.Snapshot(done) assert(#done==0)
events.Stat("Balloon Pollen",22)
local prior=events.Snapshot({})
set("webhook_balloon",false) set("webhook_planters",false)
events.Stat("Balloon Pollen",20) events.Stat("Planters Harvested") events.Stat("Total Boss Kills",2)
assert(events.Summary():find("首领击杀：3",1,true) and not events.Summary():find("气球") and not events.Summary():find("种植器"))
set("webhook_balloon",true) events.Stat("Balloon Pollen",7)
prior()
local nextfields={} events.Snapshot(nextfields)
assert(#nextfields==1 and nextfields[1].value=="7")
events.ResetStats() assert(events.Summary()=="")
events.Stat("Total Sprouts",3)
set("webhook_url","https://discord.com/api/webhooks/3/normal")
assert(events.Summary()=="")
set("webhook_graph_url","https://discord.com/api/webhooks/2/graph")
webhook.GraphTest() assert(last.url==cfg.webhook_graph_url)
local count=requests
time+=6 set("webhook_graph_url","https://example.test/untrusted") webhook.GraphTest() assert(requests==count)
time+=6 webhook.Test() assert(last.url==cfg.webhook_url)
set("webhook_disconnect_id","123456789012345678")
webhook.Disconnect() assert(last.payload.allowed_mentions.users[1]==cfg.webhook_disconnect_id)
set("webhook",false) count=requests webhook.Disconnect() assert(count==requests)
local map={["12"]={"missing","Test"},["2"]={"default","Zed"}}
user.UserId=12
state.SelectedProfile={UserId="12",Username=user.Name}
FS["atlas/default.json"]="{}"
FS["atlas/_autoload.json"]="{}"
function service.HttpService:JSONDecode(raw)assert(raw=="{}") return table.clone(map) end
function service.HttpService:JSONEncode(v)map=table.clone(v) return "{}" end
local profiles=require("@s/features/config/autoload")
assert(profiles.LoadPlayerConfig(function(name)return name=="default","no file" end))
assert(state.SelectedConfig=="default" and state.SelectedProfile.Autoload=="default")
map["17"]={"custom","Anna"}
state.SelectedConfig="new"
assert(profiles.Set() and map["17"][1]=="custom" and map["12"][1]=="new")
assert(profiles.GetMap()[1]=="Anna")
FS["atlas/_autoload.json"]="invalid"
assert(not profiles.Set() and FS["atlas/_autoload.json"]=="invalid")
print("Autoload fallback, sorted profiles, sibling account preservation and invalid-file protection OK")
print("Rejoin retries and duplicate guard, 8 session counters, notification delivery, disconnect and graph routing OK (mock transport)")
