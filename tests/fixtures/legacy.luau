local task={spawn=function(fn,...)fn(...) end}
local os={clock=function()return 5 end}
local cfgdata={}
local fieldState={FieldName="Blue"}
local items={DupedSmiley={key=true},Mark={}}
local function idle()end
local function isfolder()return true end
local saved,encoded
local function writefile(path,content)saved=path end
local function pick(_,_,skip)
 return not skip("key",{End=100})
end
local test
-- insert modules
local function mock(key,value) creators["@s/"..key]=function() return value end end
mock("types",{}) mock("state",fieldState) mock("remotes",{})
mock("core/manager",{Add=function(name,fn) assert(name=="duped_smiley") test=fn end})
mock("listeners/state",{Items=items}) mock("features/config/autoload",{})
mock("movement/field",{FieldNames={Blue=true},Find=idle})
mock("tasks/farm/duped/farm",pick)
mock("services",{HttpService={JSONDecode=function()return table.clone(cfgdata)end,
 JSONEncode=function(_,data)encoded=data return "{}" end}})
local cfg=require("@s/core/config")
local order=require("@s/utils/bear_priorities")
local files=require("@s/features/config/files")
local zh=require("@s/utils/zhCN")
for _,item in require("@s/utils/constants/smiley") do
 assert(zh.Option(item.title)~=item.title,item.title)
end
for key,v in {quest_bear_order=order.Default,smiley=true,smiley_marks=false,smiley_marks_min=2,
 smiley_honey_marks=false,smiley_honey_marks_min=1,fuzz_bombs=false,planters_nectar_harvest_at_percentage=false}do
 cfg.Defaults[key]=v
end
local function load(values)
 cfgdata=values
 assert(files.ImportJSON("{}","test"))
 return cfg.State
end
assert(load({}).quest_bear_order==order.Default)
local config=load({quest_priority_bee_bear=14,quest_priority_spirit_bear=1,quest_priority_unknown=1,
 smiley_marks=true,smiley_marks_min=3,fuzzbombs=true,planters_nectar_harvest_atpercentage=true})
local bears=order.Parse(config.quest_bear_order)
assert(#bears==14 and bears[1]=="Spirit Bear" and bears[2]=="Black Bear" and bears[14]=="Bee Bear")
assert(config.fuzz_bombs and config.planters_nectar_harvest_at_percentage)
assert(config.smiley_marks and config.smiley_marks_min==3)
require("@s/tasks/farm/duped/duped_smiley")
items.Mark={{Type="Honey",Field="Blue"},{Type="Precise",Field="Blue"},{Type="Pollen",Field="Rose"}}
assert(not test({}))
items.Mark[3].Field="Blue"
assert(test({}))
cfg.Set("smiley_honey_marks",true,true) cfg.Set("smiley_honey_marks_min",2,true)
assert(not test({}))
items.Mark[2].Type="Honey"
assert(test({}))
config=load({quest_bear_order="Onett,Bee Bear",quest_priority_spirit_bear=1,
 smiley_honey_marks=true,smiley_honey_marks_min=2,fuzz_bombs=false,fuzzbombs=true})
assert(config.quest_bear_order=="Onett,Bee Bear" and not config.fuzz_bombs and not config.smiley_marks)
items.Mark[3]=nil
assert(test({}))
assert(load({quest_priority_onett="invalid"}).quest_bear_order==order.Default)
local localOnly={webhook=true,webhook_url="url",webhook_graph=true,webhook_graph_url="graph",
 webhook_interval=12,webhook_disconnect_id="1234",dashboard=true,dashboard_key="key",private_server_link="link"}
for k,v in localOnly do
 cfg.Defaults[k]=if type(v)=="boolean" then false elseif type(v)=="number" then 5 else ""
end
load(localOnly)
cfg.Export()
for k in localOnly do assert(encoded[k]==nil,k)end
cfgdata={smiley_marks=true,webhook=false,dashboard=false,webhook_disconnect_id="other",webhook_interval=30}
assert(files.ImportJSON("{}"))
assert(saved=="atlas/test.json" and encoded.smiley_marks)
for k,v in localOnly do assert(cfg.State[k]==v and encoded[k]==v,k)end
load({})
cfgdata=localOnly
assert(files.ImportJSON("{}"))
assert(not cfg.State.dashboard and not cfg.State.webhook and cfg.State.webhook_disconnect_id=="")
print("Profiles: old and new bear order, mixed and typed marks, field filtering, Chinese labels and aliases OK")
