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
assert(urls.SetUrl("") and integration.GetUrl("script.lua"):find("/atlas/bss.lua",1,true))
reply=201 assert(integration.Req({},"")=="ok") reply=402 assert(not integration.Req({},"")) reply=204
local events=require("@s/integrations/webhook_events")
local webhook=require("@s/integrations/webhook")
local pollen=require("@s/features/balloon_pollen")
assert(pollen.Parse("1.5M")==1500000 and pollen.Parse("20%")==nil and pollen.Same(101,100,4,3))
require("@s/listeners/events/webhook")
local item=signals.ServerItemPackEvent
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
local retry={} events.Snapshot(retry) assert(#retry==1)
reply=204 assert(coroutine.resume(thread))
local done={} events.Snapshot(done) assert(#done==0)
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
print("Config lifecycle, rejoin URL, balloon parsing, 10 event categories, retries, disconnect and graph routing OK (mock transport)")
