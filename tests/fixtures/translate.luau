local a={cache={}}
local now=1
local os={clock=function() return now end}
local function signal()
    local connections={}
    return { Connect=function(_,fn)
        local c={}
        function c:Disconnect()connections[self]=nil end
        connections[c]=fn
        return c
    end,
    Once=function(_,fn)connections[fn]=fn end,
    Fire=function(_,...)
        for _,fn in connections do fn(...)end
    end }
end
local pg={ChildAdded=signal(),ChildRemoved=signal()}
local function node(name,class,p,text)
    local v={Parent=p,Name=name,Changed=signal(),Text=text,TextTransparency=0.2,TextStrokeTransparency=0.7}
    function v:IsA(c)return class==c end
    function v:FindFirstChildWhichIsA()return nil end
    return v
end
local gui=node("ScreenGui","ScreenGui",pg)
local npc=node("NPC","Frame",gui)
local dialog=node("TextBox","TextLabel",npc,"Hello, beekeeper!")
local chat=node("Chat","Frame",gui)
local private=node("Phone","TextLabel",chat,"Secret")
local input=node("Input","TextBox",gui,"Secret")
local button=node("Yes","TextButton",gui,"Cancel")
local unknown=node("Title","TextLabel",gui,"Mystery With No Entry")
gui.DescendantAdded=signal()
gui.DescendantRemoving=signal()
local children={dialog,private,input,button,unknown}
function gui:GetDescendants()return children end
local guiNow=gui
function pg:FindFirstChild(k)if k=="ScreenGui"then return guiNow end end
local callback,network
local config={State={bss_translate=true,bss_translate_online=true}}
function config.Subscribe(k,fn)
    if k=="bss_translate"then callback=fn return function()callback=nil end end
    network=fn return function()network=nil end
end
local status
function config.GetUpdateEvent()return function(s)status=s end end
local heartbeat=signal()
local services={LocalPlayer={FindFirstChildOfClass=function()return pg end},RunService={Heartbeat=heartbeat}}
function a.a()return services end
function a.h()return config end
local rendered={}
local Instance={new=function(class)
    local overlay=node("","TextLabel",nil)
    function overlay:Destroy()self.Parent=nil end
    table.insert(rendered,overlay)
    return overlay
end}
local task={spawn=function(fn)fn()end}
local UDim2={fromScale=function()return {}end}
local translator={Translate=function(_,o,s)
    assert(o~=private and o~=input,"private")
    if s=="Hello, beekeeper!"then return "你好，养蜂人！"end
    if s=="Fails"then error("no translation service") end
    return s
end}
local game={GetService=function(_,name)
    assert(name=="LocalizationService")
    return {GetTranslatorForLocaleAsync=function(_,locale)assert(locale=="zh-cn")return translator end}
end}
local requested={}
local quota=false
local hold,suspended=false,nil
services.Players={GetPlayers=function()return {{Name="SafeUser",DisplayName="User Alias"}}end}
services.HttpService={UrlEncode=function(_,s)return s:gsub(" ","%%20") end,JSONDecode=function(_,s)return s end}
function game:HttpGet(url)
    table.insert(requested,url)
    if hold then suspended=coroutine.running() coroutine.yield()end
    if quota then return {responseStatus=429}end
    return {responseStatus=200,responseData={translatedText="还有更多任务。"}}
end
task.spawn=function(fn)local c=coroutine.create(fn) local ok,e=coroutine.resume(c)assert(ok,e) end
local screen={Destroying=signal()}
local runtime={Paused=false,PauseEpoch=0}
function a.f()return runtime end
-- insert modules
local ui=a.game_text()
local grid=node("GuiGrid","Frame",gui)
local card=node("Card","TextButton",grid,"Honey")
assert(not ui.Eligible(card,gui))
local check={
    ["Yes"]="是",["Cancel"]="取消",["Blue Flower Field"]="蓝花田",
    ["Collect 1,500 Pollen from the Sunflower Field."]="在向日葵田采集 1,500 花粉.",
    ["Defeat 3 Ladybugs (1/3)"]="击败 3 瓢虫 (1/3)",["Talk to Black Bear"]="与黑熊对话",
    ["Rhino Beetle (Lvl 2)"]="犀牛甲虫（2 级）",["Press E to Make Honey"]="按 E 酿蜜",
    ["+20 Honey"]="+20 蜂蜜",["Pollen: 100/120"]="花粉：100/120",
    ["<b>Honey</b> +123"]="<b>蜂蜜</b> +123",
    ["Quests\nBadges"]="任务\n徽章",
}
for en,cn in check do local v=ui.Translate(dialog,en,nil) assert(v==cn,en.." got "..tostring(v)) end
assert(ui.Translate(button,"Fails",translator)==nil)
assert(ui.Translate(button,"已翻译",translator)==nil)
assert(ui.Translate(button,"1234",translator)==nil)
ui.Start(screen)
heartbeat:Fire()
local function show(v)
    for _,x in rendered do if x.Parent==v then return x.Text end end
    return nil
end
assert(dialog.Text=="Hello, beekeeper!" and show(dialog)=="你好，养蜂人！")
assert(button.Text=="Cancel" and show(button)=="取消" and button.TextTransparency==1)
assert(not show(private) and not show(input) and not show(unknown))
button.Text="Keep Old" button.Changed:Fire("Text")
heartbeat:Fire()
assert(show(button)=="保留旧的")
button.Text="No match" button.Changed:Fire("Text")
heartbeat:Fire()
assert(not show(button) and button.TextTransparency==0.2)
local added=node("Extra","TextButton",gui,"Use")
gui.DescendantAdded:Fire(added)
heartbeat:Fire()
assert(show(added)=="使用")
gui.DescendantRemoving:Fire(added)
assert(not show(added) and added.TextStrokeTransparency==0.7)
config.State.bss_translate=false callback(false)
assert(not show(dialog) and dialog.TextTransparency==0.2 and status=="已关闭")
config.State.bss_translate=true callback(true)
heartbeat:Fire()
assert(show(dialog))
guiNow=nil pg.ChildRemoved:Fire(gui)
assert(not show(dialog))
guiNow=gui pg.ChildAdded:Fire(gui) heartbeat:Fire()
assert(show(dialog))
local playerLine=node("Message","TextLabel",npc,"Welcome SafeUser!")
local urlLine=node("Message","TextLabel",npc,"Visit example.com")
local online=node("Line","TextLabel",npc,"There are more quests.")
local copy=node("Line2","TextLabel",npc,"There are more quests.")
for _,n in {playerLine,urlLine,online,copy}do gui.DescendantAdded:Fire(n)end
local function step()now+=2 heartbeat:Fire()end
for i=1,12 do step()end
assert(#requested==1 and requested[1]:find("There%%20are%%20more%%20quests%."))
assert(show(online)=="还有更多任务。" and show(copy)==show(online))
assert(not show(playerLine) and not show(urlLine))
hold=true
online.Text="Look at my new tools!" online.Changed:Fire("Text")
step()step()assert(suspended)
online.Text="Use" online.Changed:Fire("Text")step()
assert(coroutine.resume(suspended))step()
assert(show(online)=="使用","stale response")
hold=false
config.State.bss_translate_online=false network()
step()assert(not show(copy))
config.State.bss_translate_online=true network()
step()assert(show(copy))
quota=true
online.Text="Do you know the next task?" online.Changed:Fire("Text")
step()step()step()
assert(#requested==3 and not show(online) and status:find("限额"))
for i=1,6 do step()end
assert(#requested==3)
runtime.Paused=true runtime.PauseEpoch+=1
step()
assert(not show(dialog) and #requested==3,"paused translations")
runtime.Paused=false
step()
assert(show(dialog),"resume translation")
print("Online: scope, debounce, quota, cache, pause, stale response and opt-out OK")
screen.Destroying:Fire()
assert(not show(dialog) and not callback and not network)
print("Game UI: templates, rich text, native fallback, dialogue/display isolation, filtering, GUI reset and teardown OK")
