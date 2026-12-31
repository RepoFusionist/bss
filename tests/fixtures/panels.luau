-- insert modules
local services=require("@s/services")
local remotes=require("@s/remotes")
local state=require("@s/state")
local helpers=require("@s/library/utils")
state.Notify=function(title,msg) warn(title,msg) end
state.Console={Log=noop}
local stock,stockModule={},{}
creators[stockModule]=function() return {GetCache=function() return stock end} end
local shopTools={FindFirstChild=function(_,key) if key=="CyclingShopTools" then return stockModule end end}
services.ReplicatedStorage={EggTypes={FindFirstChild=noop},FindFirstChild=function(_,key)
    if key=="ShopTools" then return shopTools end
end}
services.GuiService={GetGuiInset=function()return vec.zero end}
services.TweenService={Create=function()return {Play=noop} end}
services.TextService={GetTextSize=function()return vec.new(80,20,0) end}
remotes.StickerTypes["Alert Icon"]={CosmeticType="Sticker",StackBuffDesc="+5% Pollen"}
remotes.MemoryMatchGameTypes.Basic.Pool={{Name="Honey"},{Name="Blueberry15",Prize={Amount=150,Category="Eggs",Type="Blueberry"}},{Name="Honey"}}
remotes.GetBuffInfo=noop
local used={}
remotes.Event={PlayerActivesCommand=function(data) table.insert(used,data.Name) end}
local now=10000
function workspace:GetServerTimeNow() return now end
local timers={}
creators["@s/features/planter_rewards_store"]=function()
    return {Now=function()return now end,Timers=function() return timers end,
        Mark=function(id) timers[id]=now end,Reset=function(id) timers[id]=nil end}
end
creators["@s/features/hive_roll"]=function()return {Bee=noop,Rarity=noop}end
helpers.AddListLayout=function()return {}end
helpers.AddCorner,helpers.AddPadding,helpers.AddSwitchIcon=noop,noop,noop
creators["@s/library/show_if"]=function()
    return {SetVisible=function(obj,value)obj.Visible=value end,Track=function()return {ApplyPending=noop}end}
end
local config=require("@s/core/config")
local zh=require("@s/utils/zhCN")
local function translated(text)
    assert(text and text:find("[\128-\255]"),tostring(text).." was not translated")
end
local window,controls,buttons,labels,folders
creators["@s/library/elements/window"]=function()
    return function(frame,title,parent,size,min)
        translated(title)
        controls,buttons,labels,folders={},{},{},{}
        window=frame
        local bar=Instance.new("Frame")
        bar.Parent=frame
        frame.Size=UDim2.fromOffset(size.X,size.Y)
        return {Bar=bar,GetExpandedSize=function() return size end}
    end
end
local function element(name,fn)
    creators["@s/library/elements/"..name]=function()return fn end
end
local function button(parent,text)
    translated(text)
    local btn=Instance.new("TextButton")
    btn.Parent,btn.Text=parent,text
    buttons[text]=buttons[text] or btn
    return btn
end
element("button",button)
element("button_bar",button)
element("label",function(parent,title)
    translated(title)
    local item=Instance.new("TextLabel")
    item.Parent,item.Text=parent,title
    table.insert(labels,item)
    return item
end)
element("folder",function(_,title,parent)
    translated(title)
    table.insert(folders,title)
    local folder=Instance.new("Frame")
    folder.Parent=parent
    return {Instance=folder,Box=folder}
end)
local function control(parent,title,id,value,change)
    translated(title)
    assert(not controls[id],id)
    local c=Instance.new("Frame")
    controls[id]=c
    c.Parent,c.title,c.value=parent,title,value
    c.change=function(v)change(id,v)end
    config.BindUpdate(c,id,function(v)assert(not c.dead,id) c.value=v end)
    return c
end
element("switch",control)
element("slider",function(parent,title,id,low,high,value,change)
    assert(value>=low and value<=high,id)
    return control(parent,title,id,value,change)
end)
element("dropdown",function(parent,title,id,values,value,change)
    for _,v in values do translated(zh.Choice(id,v)) end
    return control(parent,title,id,value,change)
end)
local lib={Screen=Instance.new("ScreenGui"),Main=Instance.new("Frame"),SetTitle=noop,SetScale=noop,SetBackground=noop,SetMobileToggle=noop}
lib.Screen.AbsoluteSize=vec.new(640,360,0)
local modals=require("@s/ui_modals")
local tabs=require("@s/ui_schema")
config.GenerateDefaults(tabs)
config.GenerateDefaults(modals.Schemas)
require("@s/ui_config_actions/library")(lib)
local ids={}
local choices=require("@s/library/choices")
local function walk(nodes)
    for _,node in nodes do
        if node.Children then walk(node.Children)
        elseif node.ID then
            if node.ID:match("_open$") then table.insert(ids,node.ID) end
            if node.Options and node.Options.Settings then table.insert(ids,node.Options.Settings) end
            if node.Kind=="dropdown" and not (node.Options and node.Options.Raw) then
                for _,v in choices(node.Values,nil) do
                    if type(v)=="string" and v:find("%a") then translated(zh.Choice(node.ID,v)) end
                end
            end
        end
    end
end
walk(tabs)
local function open(id)
    assert(config.HasAction(id),id)
    local old=window
    config.RunAction(id)
    assert(window and window~=old and not window.dead,id)
end
local function close()
    buttons["关闭"].Activated:Fire()
    assert(window.dead)
end
local function search(text)
    local box=window.ScrollingFrame.TextBox
    assert(not box.dead)
    box.Text=text
    box:GetPropertyChangedSignal("Text"):Fire()
end
local function count()
    local n=0
    for _ in controls do n+=1 end
    return n
end
local function find(class,text)
    for i=#objects,1,-1 do
        local obj=objects[i]
        if not obj.dead and obj.ClassName==class and (not text or obj.Text==text) then return obj end
    end
    error(class.." "..tostring(text))
end
for _,id in ids do
    open(id)
    close()
    open(id)
    close()
    table.clear(objects)
end
print("Modal entries opened, closed and reopened:",#ids)
assert(#ids>=28)
open("farm_priorities_open")
assert(count()==19)
local order=require("@s/utils/farm_priorities")
local name=order.Items[2].Name
local item=controls["farm_priorities_"..name]
item.change(1)
assert(config.State.farm_priorities:split(",")[1]==name and item.LayoutOrder==1)
buttons["重置"].Activated:Fire()
assert(config.State.farm_priorities==order.Default and item.LayoutOrder==2)
close()
for id,prefix in {priority_tokens_open="priority_tokens",duped_tokens_open="duped_tokens_wl"} do
    open(id)
    assert(count()==(if id=="priority_tokens_open" then 63 else 23),tostring(count()))
    local target=controls[prefix.."_Inspire"]
    search("灵感")
    assert(target.Visible and not controls[prefix.."_Focus"].Visible)
    search("inSPIre")
    assert(target.Visible)
    target.change(false)
    assert(not config.State[prefix].Inspire)
    target.change(true)
    assert(config.State[prefix].Inspire and not config.State[prefix]["灵感"])
    if prefix=="priority_tokens" then
        assert(#folders==3)
        buttons["全不选"].Activated:Fire()
        assert(not target.value)
        buttons["全选"].Activated:Fire()
        assert(controls.priority_tokens_Focus.value)
        buttons["重置"].Activated:Fire()
        assert(target.value and not controls.priority_tokens_Focus.value)
    end
    close()
end
open("memorymatch_rare_open")
local rare=controls.memorymatch_rare_Basic_Blueberry15
assert(rare.title=="蓝莓 ×150")
rare.change(true)
controls.memorymatch_rare_Basic_Blueberry15_prio.change(2)
assert(config.State.memorymatch_rare_Basic.Blueberry15==2)
search("蓝莓")
assert(rare.Visible and not controls.memorymatch_rare_Basic_Honey.Visible)
close()
local main=Instance.new("Frame")
local preset
config.BindUpdate(main,"rbc_preset",function(v)preset=v end)
open("rbc_beepriority_open")
controls.rbc_modal_rbc_preset.change("Blue")
assert(preset=="Blue" and config.State.rbc_preset=="Blue")
config.Set("rbc_preset","White")
assert(controls.rbc_modal_rbc_preset.value=="White")
open("rbc_upgrades_open")
controls.rbc_modal_rbc_homepage_min.change(7)
assert(config.State.rbc_homepage_min==7)
close()
config.Set("rbc_preset","Red")
assert(preset=="Red" and not config.State.rbc_modal_rbc_preset)
open("bqs_buy_open")
assert(labels[2].Text:find("暂无库存"))
stock.Slot3={DisplayName="Pink Shades",Packs={{Quality=.8}}}
buttons["刷新库存"].Activated:Fire()
assert(labels[2].Text:find("粉色墨镜") and labels[2].Text:find("潜力 4"),labels[2].Text)
close()
open("planters_rewards_open")
find("TextButton","已收获").Activated:Fire()
assert(next(timers))
find("TextButton","重置").Activated:Fire()
assert(not next(timers))
close()
local stickers=require("@s/utils/sticker_zh")
for _,name in {-- sticker names
} do translated(stickers.Name(name)) end
for _,mode in {"stacker","discard"} do
    open("sticker_"..mode.."_open")
    local _,filter=next(controls)
    local tile=find("ImageButton")
    filter.change("Enabled")
    assert(not tile.Visible)
    filter.change("Disabled")
    assert(tile.Visible)
    tile.Activated:Fire()
    assert(config.State[mode.."_stickers"]["Alert Icon"] and not tile.Visible)
    filter.change("All")
    search("花粉")
    assert(tile.Visible and labels[1].Text:find("花粉"))
    search("aleRT")
    assert(tile.Visible)
    search("nonexistent")
    assert(not tile.Visible)
    close()
end
print("Chinese panel labels, order, bilingual search, token defaults, sticker filters, match, challenge, shop and rewards ok")
local mats=require("@s/features/materials")
open("item_intervals_open")
local master=controls.interval_modal_materials
assert(not master.value)
master.change(true)
assert(config.State.materials and not config.State.rbc_materials)
assert(#mats.List==13)
for _,item in mats.List do
    local name=item.Name
    local prefix=mats.ConfigPrefix(name)
    local toggle=controls[prefix]
    local slider=controls[prefix.."_interval"]
    local repeatUse=controls[prefix.."_after_interval"]
    search("not found")
    assert(not toggle.Parent.Visible)
    search(zh.Option(name))
    assert(toggle.Parent.Visible)
    search(name)
    assert(toggle.Parent.Visible)
    local seconds=item.Seconds~=nil
    assert(slider.title==(if seconds then "使用间隔（秒）" else "使用间隔（分钟）"))
    local interval=if seconds then 37 else 8
    slider.change(interval)
    toggle.change(true)
    local data={Eggs={[mats.EggType(name)]=1},PlayerActiveTimes={}}
    table.clear(used)
    mats.Run({},nil,data)
    assert(#used==0,name)
    repeatUse.change(true)
    mats.Run({},nil,data)
    assert(#used==1 and used[1]==name,name)
    now+=interval*(if seconds then 1 else 60)-1
    mats.Run({},nil,data)
    assert(#used==1,name)
    now+=1
    mats.Run({},nil,data)
    assert(#used==2,name)
    toggle.change(false)
    now+=3601
    mats.Run({},nil,data)
    assert(#used==2,name)
end
close()
open("materials_open")
assert(controls.interval_modal_materials.value and controls.materials_stinger_interval.value==37)
assert(controls.materials_glue_interval.value==8 and controls.materials_glue_after_interval.value)
open("rbc_materials_open")
assert(not controls.interval_modal_rbc_materials.value and controls.materials_glue_interval.value==8)
close()
print("Item use: 13 switches, bilingual search, exact seconds/minutes, shared intervals and separate challenge switch ok")
