set("quest_enabled",false)
set("ladybug",true)
labels.MushroomBush.Visible=true
labels.MushroomBush.Text="Ladybug: 00:00"
local zeroReady=a.timers().Read("MushroomBush")
print("Zero cooldown ready",zeroReady)
labels.MushroomBush.Visible=false
buffOn=true
tick("farm",10)
tick("farm",3)
tick("farm",3)
assert(state.FieldName=="Mushroom Field","ready mob starved by continuous passive")
assert(zeroReady==true,"00:00 treated as still cooling down")
labels.MushroomBush.Visible=true
labels.MushroomBush.Text="00:45"
for i=1,8 do tick("farm")end
assert(state.FieldName==cfg.field)
set("ladybug",false)
print("Mobs: zero timer and passive starvation ok")
for _,text in {"0","00:00","00:00:00","0 秒","0s","Ladybug: 00:00"} do
 labels.MushroomBush.Text=text
 assert(a.timers().Read("MushroomBush")==true,text)
end
labels.MushroomBush.Text="00:02"
set("ladybug",true)
tick("boss_timers",1)
assert(output.mob_hunt_status=="出战：等待刷新")
labels.MushroomBush.Text="00:00"
local function taskStub(name)
 return {Name=name, Priority=runner.Priorities[name]}
end
state.Task1=taskStub("setfield")
state.Task2=taskStub("flower")
state.Context.Cancelled=nil
tick("boss_timers",1)
assert(not state.Context.Cancelled and output.mob_hunt_status=="出战：等待怪物出现")
state.Task2=taskStub("convert")
tick("boss_timers",5)
assert(not state.Context.Cancelled and output.mob_hunt_status=="出战：已就绪，等待调度")
state.Task1=taskStub("combat")
state.Task2=taskStub("flower")
tick("boss_timers",1)
assert(not state.Context.Cancelled)
state.Task1=taskStub("setfield")
tick("boss_timers",1)
assert(state.Context.Cancelled,"notify a busy farmer")
state.Task1=nil
state.Task2=nil
tick("farm")
assert(state.FieldName=="Mushroom Field")
set("ladybug",false)
tick("farm")
tick("farm")
assert(state.FieldName==cfg.field)
print("Mobs: independent ready signal, walk interruption, conversion and boss protection ok")
