local now=0
local os={clock=function()return now end}
local task={spawn=function(f,...)f(...)end,wait=coroutine.yield}
local function idle()end
local cfg={enable_websocket=true,webhook=true,webhook_disconnect=true,follow="None",follow_fields_bl={Blue=true}}
local state={Active=true,Task1={Name="set_field"},Context={},Console={Warn=idle,Error=idle,Log=idle}}
local function signal()
 local o={}
 function o:Connect(f)self.send=f end
 return o
end
local encoded,packet,last,thread,change
local attempts,notices,graphs=0,0,0
local fail=true
local service={Players={},LocalPlayer={UserId=1},HttpService={
 JSONEncode=function(_,data)encoded=data return "{}" end,
 JSONDecode=function(_,str)if str=="{bad" then error("bad json")end return packet end}}
local function step(co,seconds)
 local ok,t=coroutine.resume(co)
 assert(ok,t)
 assert(t==seconds,tostring(t))
 now+=seconds or 0
end
local function start(key,fn)
 assert(key=="websocket") thread=coroutine.create(fn)
end
local WebSocket={}
function WebSocket.connect()
 attempts+=1
 if fail then error("offline")end
 local s={OnMessage=signal(),OnClose=signal(),sent=0}
 function s:Send()
  if self.fail then error("unavailable")end
  self.sent+=1
 end
 function s:Close()
  self.closed=true
  if self.OnClose.send then self.OnClose.send() end
 end
 last=s
 return s
end
-- insert modules
local function mock(k,v)creators["@s/"..k]=function()return v end end
mock("state",state)
mock("core/config",{State=cfg})
mock("core/tasks",{Add=start,Cancel=idle})
mock("services",service)
mock("integrations",{GetUrl=function()return "offline" end,Req=function(data)
 assert(data.Url=="https://discord.com/api/webhooks/1/valid" and data.Body:find("image.png",1,true))
 graphs+=1
end})
mock("integrations/webhook",{Disconnect=function()notices+=1 end})
mock("movement/field",{FieldNames={Red=true,Blue=true},OnFollow=function(f)change=f end})
local follow=require("@s/features/follow")
local client=require("@s/integrations/websocket")
client.Connect()
for i=1,21 do step(thread,15) end
assert(attempts==21 and notices==2)
fail=false step(thread,1)
assert(last.sent==1 and encoded.type=="follow")
local first=last
first.OnMessage.send("{bad")
first.OnMessage.send({})
packet=123 first.OnMessage.send("{}")
assert(first.sent==1)
packet={type="farm_field",field="Blue"} first.OnMessage.send("{}")
assert(not follow.Field and not state.Context.Cancelled)
packet.field="Red" first.OnMessage.send("{}")
assert(follow.Field=="Red" and state.Context.Cancelled and encoded.type=="ack")
packet.type="follow_stop" first.OnMessage.send("{}")
assert(not follow.Field and not follow.Following)
cfg.webhook_graph_url="https://discord.com/api/webhooks/1/valid"
first.OnMessage.send("gtmock") assert(graphs==0)
cfg.webhook_graph=true
first.OnMessage.send("gtmock") assert(graphs==1)
cfg.webhook_graph_url="https://invalid.example/test"
first.OnMessage.send("gtmock") assert(graphs==1)
first.fail=true change("Red")
assert(first.closed and not follow.Following)
step(thread,15) step(thread,1) assert(first~=last)
packet={type="farm_field",field="Red"} first.OnMessage.send("{}")
first.OnClose.send() assert(not follow.Field)
change("Blue") assert(last.sent==2)
local old=thread
client.Connect()
assert(last.closed)
step(old,nil) step(thread,1)
assert(attempts==24)
cfg.enable_websocket=false
client.Connect() step(thread,nil)
assert(last.closed and attempts==24)
print("WebSocket: 21 failed attempts, throttled notices, reconnect, graph, stale callbacks and opt-out OK")
