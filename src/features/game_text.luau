-- Display localized text on the game GUI. Game logic still reads the original Text.
local Config, services = require("@s/core/config"), require("@s/services")
local runtime = require("@s/state")
local option = require("@s/utils/zhCN").Option
local terms = {
    ["bee swarm simulator"]="蜂群模拟器", ["bee swarm"]="蜂群", ["bee"]="蜜蜂", ["bees"]="蜜蜂",
    ["honey"]="蜂蜜", ["pollen"]="花粉", ["red pollen"]="红色花粉", ["blue pollen"]="蓝色花粉",
    ["white pollen"]="白色花粉", ["goo"]="粘液", ["token"]="代币", ["ability token"]="技能代币",
    ["honey token"]="蜂蜜代币", ["bond"]="羁绊", ["level"]="等级", ["lvl"]="等级", ["capacity"]="容量",
    ["energy"]="能量", ["attack"]="攻击力", ["movespeed"]="移动速度", ["move speed"]="移动速度",
    ["convert rate"]="转化速度", ["critical chance"]="暴击率", ["critical power"]="暴击伤害",
    ["instant conversion"]="即时转化", ["bee attack"]="蜜蜂攻击力", ["bee movespeed"]="蜜蜂移动速度",
    ["honey per pollen"]="每单位花粉产蜜量", ["pollen from bees"]="蜜蜂采集的花粉",
    ["pollen from tools"]="工具采集的花粉", ["honey from tokens"]="代币蜂蜜收益",
    ["hive"]="蜂巢", ["hive slot"]="蜂巢槽位", ["claim hive"]="认领蜂巢", ["claim this hive"]="认领此蜂巢",
    ["make honey"]="酿蜜", ["stop making honey"]="停止酿蜜", ["talk"]="对话", ["present"]="赠送礼物",
    ["quests"]="任务", ["quest"]="任务", ["badges"]="徽章", ["badge"]="徽章", ["inventory"]="背包",
    ["items"]="物品", ["shop"]="商店", ["system"]="系统", ["settings"]="设置", ["stats"]="属性",
    ["beequips"]="蜜蜂装备", ["beequip"]="蜜蜂装备", ["sticker book"]="贴纸册", ["sticker"]="贴纸",
    ["sticker stack"]="贴纸堆叠", ["planter"]="种植器", ["nectar"]="花蜜", ["blender"]="搅拌机",
    ["backpack"]="背包", ["pollen container"]="花粉容器", ["equipped"]="已装备", ["equip"]="装备",
    ["unequip"]="卸下", ["purchase"]="购买", ["buy"]="购买", ["sell"]="出售", ["owned"]="已拥有",
    ["open shop"]="打开商店", ["open"]="打开", ["close"]="关闭", ["back"]="返回", ["next"]="下一步",
    ["accept"]="接受", ["yes"]="是", ["no"]="否", ["ok"]="确定", ["cancel"]="取消", ["confirm"]="确认",
    ["continue"]="继续", ["exit"]="离开", ["leave"]="离开", ["claim"]="领取", ["reward"]="奖励",
    ["rewards"]="奖励", ["completed"]="已完成", ["complete"]="完成", ["quest complete"]="任务完成",
    ["quest completed"]="任务已完成", ["new quest"]="新任务", ["quest rewards"]="任务奖励",
    ["ready"]="已就绪", ["time left"]="剩余时间", ["cooldown"]="冷却时间", ["loading"]="加载中",
    ["use"]="使用", ["discard"]="丢弃", ["keep old"]="保留旧的", ["replace"]="替换", ["keep"]="保留",
    ["collect"]="收集", ["grow"]="种植", ["plant"]="种植", ["harvest"]="收获", ["craft"]="制作", ["donate"]="捐赠",
    ["feed"]="喂食", ["treat"]="零食", ["blueberry"]="蓝莓", ["blueberries"]="蓝莓",
    ["strawberry"]="草莓", ["strawberries"]="草莓", ["pineapple"]="菠萝", ["sunflower seed"]="葵花籽",
    ["ticket"]="票券", ["royal jelly"]="皇家果冻", ["royal jellies"]="皇家果冻", ["gumdrop"]="软糖",
    ["coconut"]="椰子", ["bitterberry"]="苦莓", ["bitterberries"]="苦莓", ["sprout"]="幼苗",
    ["ladybug"]="瓢虫", ["rhino beetle"]="犀牛甲虫", ["spider"]="蜘蛛", ["mantis"]="螳螂",
    ["mantises"]="螳螂", ["scorpion"]="蝎子", ["werewolf"]="狼人", ["werewolves"]="狼人", ["ant"]="蚂蚁",
    ["aphid"]="蚜虫", ["monster"]="怪物", ["puffshroom"]="砰砰蘑菇", ["vicious bee"]="凶恶蜜蜂",
    ["gifted vicious bee"]="天赋凶恶蜜蜂", ["windy bee"]="风之蜜蜂", ["mondo chick"]="Mondo 小鸡",
    ["stump snail"]="树桩蜗牛", ["coconut crab"]="椰子蟹", ["king beetle"]="甲虫王", ["tunnel bear"]="隧道熊",
    ["wind shrine"]="风之神殿", ["wealth clock"]="财富时钟", ["honey dispenser"]="蜂蜜发放器",
    ["blue flower field"]="蓝花田", ["sunflower field"]="向日葵田", ["bamboo field"]="竹林",
    ["your pollen container is full"]="花粉容器已满", ["your backpack is full"]="背包已满",
    ["pollen container full"]="花粉容器已满", ["not enough honey"]="蜂蜜不足", ["not enough tickets"]="票券不足",
    ["click to continue"]="点击继续", ["tap to continue"]="轻触继续", ["welcome user"]="欢迎你",
    ["come back later"]="稍后再来", ["thank you"]="谢谢你", ["well done"]="做得好", ["good luck"]="祝你好运",
}
local function term(source)
    local value = terms[source:lower()]
    if value then return value end
    local key = source:gsub("(%a)([%a']*)",function(first, tail) return first:upper()..tail:lower() end)
    local translated = option(source)
    if translated == source then translated = option(key) end
    if translated ~= source and translated ~= key then return (translated:gsub("（[%a ]+）$", "")) end
    if source:match("[sS]$") then return terms[source:lower():sub(1,-2)] end
    return nil
end
local verbs = {collect="收集",gather="采集",get="获得",make="制作",defeat="击败",kill="击败",use="使用",
    craft="制作",harvest="收获",feed="喂食",donate="捐赠",pop="戳破",complete="完成",buy="购买",hatch="孵化"}
local function phrase(line)
    local direct = term(line)
    if direct then return direct end
    local key, value = line:match("^([^:]+):%s*(.+)$")
    if key and term(key) and (term(value) or not value:find("%a%a")) then return term(key).."："..(term(value) or value) end
    local pre, after = line:match("^([%+%-]?[%d,%.]+[kKmMbBtT]?%%?%s+)(.+)$")
    if pre and term(after) then return pre..term(after) end
    local item, count = line:match("^(.-)%s+([xX%d][%d,./:%% ]*)$")
    if item and term(item) then return term(item).." "..count end
    local prompt, action = line:match("^[Pp]ress%s+([%w%[%]]+)%s+to%s+(.+)$")
    if prompt then
        local label=phrase(action)
        if label then return "按 "..prompt.." "..label end
    end
    local who = line:match("^[Tt]alk [Tt]o (.+)$")
    if who then return "与"..(term(who) or who).."对话" end
    local kind, level = line:match("^(.-)%s+%([Ll]vl%.?%s+(%d+)%)$")
    if kind and term(kind) then return term(kind).."（"..level.." 级）" end
    local verb, amount, what = line:match("^(%a+)%s+([%d,%.]+[kKmMbBtT]?)%s+(.+)$")
    if not verb then verb, what = line:match("^(%a+)%s+(.+)$") end
    if verb and verbs[verb:lower()] then
        local v = verbs[verb:lower()]
        local object, place = what:match("^(.+) [Ff]rom (.+)$")
        if not object then object, place = what:match("^(.+) [Ii]n (.+)$") end
        if place then place = place:gsub("^[Tt]he ", "") end
        local thing = term(object or what)
        if not thing then return nil end
        if thing:find("花粉",1,true) then v = "采集" end
        if thing == "蜂蜜" and verb:lower()=="make" then v = "酿造" end
        return (if place then "在"..(term(place) or place) else "")..v..(if amount then " "..amount.." " else "")..thing
    end
    return nil
end
local function localize(line)
    local raw, progress = line:match("^(.-)%s*(%([%d,%. /]+%))$")
    local body, suffix = (raw or line):match("^(.-)([.!?]+)$")
    local result = phrase(body or raw or line)
    if not result then return nil end
    return result..(suffix or "")..(if progress then " "..progress else "")
end
local function translate(node, text, translator)
    if #text > 2048 or not text:find("%a%a") then return nil end
    local outer, inner, tail = text:match("^(%s*)(.-)(%s*)$")
    if not inner then return nil end
    local out = localize(inner)
    if not out and translator then
        local ok, value = pcall(translator.Translate, translator, node, inner)
        if ok and type(value)=="string" and value~=inner and value:find("[\228-\233][\128-\191][\128-\191]") then
            out = value
        end
    end
    if not out and (inner:find("\n",1,true) or inner:find("<",1,true)) then
        out = (">"..inner.."<"):gsub(">([^<>]*)<",function(part)
            return ">"..part:gsub("[^\n]+",function(piece)
                local left,mid,right = piece:match("^(%s*)(.-)(%s*)$")
                return left..(localize(mid) or mid)..right
            end).."<"
        end):sub(2,-2)
    end
    if out and out ~= inner and out ~= "" then return outer..out..tail end
    return nil
end

local layerName = "__AtlasGameZh"
local function eligible(node, gui)
    if node.Name == layerName then return false end
    local input = node:IsA("TextBox")
    if not (node:IsA("TextLabel") or node:IsA("TextButton") or input) then return false end
    local parent, npc = node, false
    while parent and parent ~= gui do
        local name = parent.Name:lower()
        -- The card grid handles input and animates its own labels.
        if name=="guigrid" or name=="memorymatchguislot" or name=="memorymatchguitile" then return false end
        if name:find("chat",1,true) or name:find("leaderboard",1,true) or name:find("playerlist",1,true)
            or name:find("username",1,true) or name:find("displayname",1,true) or name:find("textboxinput",1,true)
            or name:find("trading",1,true) or name:find("trade",1,true) or name:find("search",1,true) then return false end
        if name=="npc" then npc=true end
        parent=parent.Parent
    end
    return parent==gui and (not input or (npc and not node.TextEditable))
end

-- Only visible, game-authored UI is eligible. No player lists, editable fields,
-- chat messages, private API credentials or player identifiers in requests.
local function scope(node,gui)
    local priority=0
    while node and node~=gui do
        local key=node.Name:lower()
        if node:IsA("TextBox") and (node.TextEditable or key~="textbox") then return 0 end
        for _,term in {"chat","player","trade","trading","whisper","leader","profile","search","input","friend","username","displayname","codebox","custom","giftmessage","notification","alert"} do
            if key:find(term,1,true) then return 0 end
        end
        if key=="npc" or key:find("dialog",1,true) then priority=3
        elseif key:find("quest",1,true) then priority=math.max(priority,2)
        elseif key:find("shop",1,true) or key:find("menu",1,true) or key:find("description",1,true)
            or key:find("tooltip",1,true) or key:find("badges",1,true) or key:find("inventory",1,true)
            or key:find("minigame",1,true) then priority=math.max(priority,1) end
        node=node.Parent
    end
    return if node==gui then priority else 0
end
local function visible(node,gui)
    if not gui or gui.Enabled==false then return false end
    while node and node~=gui do
        if node:IsA("GuiObject") and not node.Visible then return false end
        node=node.Parent
    end
    return node==gui
end
local function publicText(text,players)
    local clean=text:gsub("<[bB][rR]%s*/?>"," "):gsub("<[^>]+>",""):gsub("%s+"," "):match("^%s*(.-)%s*$")
    if #clean<3 or #clean>500 or clean:find("[^ -~]") or not clean:find("%a%a%a") then return nil end
    local lower=clean:lower()
    if lower:find("[@#_<>/\\]") or lower:find("%d%d%d%d%d%d%d") or lower:find("%a%.%a%a")
        or lower:find("https?:") or lower:find("www%.") or lower:find("discord") or lower:find("password")
        or lower:find("token=") or lower:find("api key") or lower:find("player") or lower:find("username") then return nil end
    for _,person in players:GetPlayers() do
        for _,id in {person.Name,person.DisplayName} do
            if id and #id>0 and lower:find(id:lower(),1,true) then return nil end
        end
    end
    return clean
end
local function request(text)
    local http=services.HttpService
    local url="https://api.mymemory.translated.net/get?langpair=en%7Czh-CN&q="..http:UrlEncode(text)
    local payload=http:JSONDecode(game:HttpGet(url))
    local status=tonumber(payload.responseStatus)
    if status==429 or payload.quotaFinished==true then return nil,600 end
    local result=payload.responseData and payload.responseData.translatedText
    if status~=200 or type(result)~="string" or #result>2500 then return nil,30 end
    if not result:find("[\228-\233][\128-\191][\128-\191]") then return nil,0 end
    return result:gsub("&quot;",'"'):gsub("&#39;","'"):gsub("&amp;","&"),0
end

local function start(screen)
    local pg = services.LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not pg then return end
    local bound, records, listeners = nil, {}, {}
    local queue, queued, head = {}, {}, 1
    local translator, disposed, pending = nil, false, false
    local active = 0
    local waiting,cache,cacheOrder={},{},{}
    local nextTry, generation, inFlight, serviceState=0,0,false,""
    local function online()
        return not runtime.Paused and not disposed and bound~=nil and Config.State.bss_translate and Config.State.bss_translate_online
    end
    local function status()
        local update = Config.GetUpdateEvent("bss_translate_status")
        if update then
            update(if not Config.State.bss_translate then "已关闭" elseif not bound then "等待游戏界面"
                else (if translator then "词库和游戏译文" else "本地词库").." · "..active.." 处"..(if online() then " · "..(if serviceState~="" then serviceState else "在线") else ""))
        end
    end
    local function enqueue(node)
        if records[node] and not queued[node] then
            queued[node]=true
            table.insert(queue,node)
        end
    end
    local function pump(now)
        if not online() or inFlight or now < nextTry or not next(waiting) then return end
        nextTry=now+0.5
        local chosen, rank=nil,0
        for node,r in waiting do
            if now>=r.stable and r.rank>rank and visible(node,bound) then
                chosen,rank=node,r.rank
                if rank==3 then break end
            end
        end
        if not chosen then return end
        local r=waiting[chosen]
        waiting[chosen]=nil
        if not eligible(chosen,bound) or scope(chosen,bound)==0 or r.original~=chosen.Text then return end
        local text=publicText(r.original,services.Players)
        if not text then return end
        local function deliver(result)
            if records[chosen]~=r or chosen.Text~=r.original or not online() then return end
            if result then r.remote=result enqueue(chosen) end
        end
        if cache[text]~=nil then deliver(cache[text]) return end
        local epoch, original, pauseEpoch=generation,r.original,runtime.PauseEpoch
        inFlight=true
        nextTry=now+1.25
        task.spawn(function()
            if runtime.Paused or pauseEpoch~=runtime.PauseEpoch then
                inFlight=false
                if records[chosen]==r and r.original==original then waiting[chosen]=r end
                return
            end
            local ok,result,backoff=pcall(request,text)
            inFlight=false
            if pauseEpoch~=runtime.PauseEpoch then
                if records[chosen]==r and r.original==original then waiting[chosen]=r end
                return
            end
            if epoch~=generation or not online() then return end
            if not ok or backoff>0 then
                local delay=if ok then backoff else 30
                serviceState=if delay>=600 then "翻译限额" else "在线暂不可用"
                nextTry=os.clock()+delay
                if records[chosen]==r and r.original==original and not r.translation then waiting[chosen]=r end
                return
            end
            serviceState=""
            cache[text]=result or false
            table.insert(cacheOrder,text)
            if #cacheOrder>500 then cache[table.remove(cacheOrder,1)]=nil end
            if r.original==original then deliver(result) end
        end)
    end
    local function restore(node,r)
        if not r.overlay then return end
        r.writing=true
        local overlay = r.overlay
        r.overlay=nil
        active-=1
        overlay:Destroy()
        pcall(function()
            if node.TextTransparency==1 then node.TextTransparency=r.alpha end
            if node.TextStrokeTransparency==1 then node.TextStrokeTransparency=r.stroke end
        end)
        r.writing=false
    end
    local function remove(node)
        local r=records[node]
        if not r then return end
        records[node]=nil
        waiting[node]=nil
        queued[node]=nil
        r.connection:Disconnect()
        restore(node,r)
    end
    local props={"FontFace","TextSize","TextScaled","TextWrapped","TextXAlignment","TextYAlignment",
        "TextColor3","TextStrokeColor3","TextTruncate","RichText","LineHeight","ZIndex"}
    local style = {}
    for _,key in props do style[key]=true end
    local function display(node,r)
        if node.Parent==nil or not eligible(node,bound) then remove(node) return end
        local text=node.Text
        if r.original~=text then r.remote=nil end
        if r.original~=text or r.translator~=translator or r.online~=online() then
            r.original=text
            r.translator=translator
            r.online=online()
            r.translation=translate(node,text,translator)
            waiting[node]=nil
            if not r.translation and not r.remote and r.online and #text<=800 and text:find("%a%a%a") then
                r.rank=scope(node,bound)
                r.stable=os.clock()+0.6
                if r.rank>0 then waiting[node]=r end
            end
        end
        local value=r.translation or (online() and r.remote)
        if not value then restore(node,r) return end
        if not r.overlay then
            if node:FindFirstChildWhichIsA("UIGridStyleLayout") then return end
            local label=Instance.new("TextLabel")
            label.Name=layerName
            label.Archivable=false
            label.AutoLocalize=false
            label.Active=false
            label.Selectable=false
            label.BackgroundTransparency=1
            label.BorderSizePixel=0
            label.Size=UDim2.fromScale(1,1)
            r.alpha=node.TextTransparency
            r.stroke=node.TextStrokeTransparency
            r.overlay=label
            active+=1
        end
        local label=r.overlay
        for _,key in props do label[key]=node[key] end
        if not r.translation then label.RichText=false end
        label.Text=value
        label.TextTransparency=r.alpha
        label.TextStrokeTransparency=r.stroke
        label.Parent=node
        r.writing=true
        node.TextTransparency=1
        node.TextStrokeTransparency=1
        r.writing=false
    end
    local function add(node)
        if records[node] or not eligible(node,bound) then return end
        local r={}
        records[node]=r
        r.connection=node.Changed:Connect(function(key)
            if r.writing then return end
            if key=="TextEditable" and node.TextEditable then
                remove(node)
            elseif key=="Text" then
                waiting[node]=nil
                r.original=nil
                restore(node,r)
                enqueue(node)
            elseif r.overlay then
                if key=="TextTransparency" and node.TextTransparency~=1 then r.alpha=node.TextTransparency
                elseif key=="TextStrokeTransparency" and node.TextStrokeTransparency~=1 then r.stroke=node.TextStrokeTransparency
                elseif not style[key] then return end
                enqueue(node)
            end
        end)
        enqueue(node)
    end
    local function unbind()
        generation+=1
        for _,connection in listeners do connection:Disconnect() end
        table.clear(listeners)
        for node in records do remove(node) end
        table.clear(queue)
        table.clear(queued)
        head=1
        bound=nil
    end
    local function bind()
        local gui=if not runtime.Paused and not disposed and Config.State.bss_translate then pg:FindFirstChild("ScreenGui") else nil
        if gui~=bound then
            unbind()
            if gui and gui~=screen then
                bound=gui
                table.insert(listeners,gui.DescendantAdded:Connect(add))
                table.insert(listeners,gui.DescendantRemoving:Connect(remove))
                for _,node in gui:GetDescendants() do add(node) end
                if not translator and not pending then
                    pending=true
                    task.spawn(function()
                        local ok,t=pcall(function()
                            return game:GetService("LocalizationService"):GetTranslatorForLocaleAsync("zh-cn")
                        end)
                        pending=false
                        if ok and t and not disposed then
                            translator=t
                            for node in records do enqueue(node) end
                        end
                    end)
                end
            end
        end
        status()
    end
    local subscribe=Config.Subscribe("bss_translate",bind)
    local onlineSubscription=Config.Subscribe("bss_translate_online",function()
        generation+=1
        table.clear(waiting)
        for node,r in records do
            if not online() and not r.translation then restore(node,r) end
            enqueue(node)
        end
        status()
    end)
    local added=pg.ChildAdded:Connect(function(child) if child.Name=="ScreenGui" then bind() end end)
    local removed=pg.ChildRemoved:Connect(function(child) if child==bound then bind() end end)
    local last=0
    local paused=false
    local heartbeat=services.RunService.Heartbeat:Connect(function()
        if disposed then return end
        if runtime.Paused then
            if not paused then paused=true unbind() end
            return
        end
        if paused then paused=false bind() end
        if not bound then return end
        local limit=math.min(#queue,head+31)
        while head<=limit do
            local node=queue[head]
            queue[head]=false
            head+=1
            queued[node]=nil
            local r=records[node]
            if r then
                local ok=pcall(display,node,r)
                if not ok then remove(node) end
            end
        end
        if head>#queue then table.clear(queue) head=1 end
        pump(os.clock())
        if os.clock()-last>=1 then last=os.clock() status() end
    end)
    screen.Destroying:Once(function()
        disposed=true
        subscribe()
        onlineSubscription()
        heartbeat:Disconnect()
        added:Disconnect()
        removed:Disconnect()
        unbind()
    end)
    bind()
end
return {Start=start, Translate=translate, Eligible=eligible}
