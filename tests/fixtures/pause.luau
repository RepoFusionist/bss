local function getthreadidentity() return 2 end
local function setthreadidentity(id) assert(id==2) end
-- insert modules
local state={Active=true,Paused=false,PauseEpoch=0,Context={old=true},Task1="mobs",Task2="flower",
    Status="farming",StopDig=false,Notify=warn}
local items={TaskPrioTokens={Haste=true},PuffshroomCurrent={},SproutLooting=true}
local moves, gyro, release, resets, digs, starts, one, connects, closes = 0,0,0,0,0,0,0,0,0
state.Humanoid={Health=100,Move=function(_,v) assert(v==Vector3.zero) moves+=1 end}
state.Gyro={Destroy=function() gyro+=1 end}
local controls={autofarm=true}
local input={InputChanged=signal(),InputEnded=signal(),WindowFocusReleased=signal()}
local integration={Close=function() closes+=1 end,Connect=function() connects+=1 end}
local actions={}
local parts={
    state=state,services={UserInputService=input,ReplicatedStorage={}},types={},
    ["listeners/state"]={Items=items}, ["movement/face"]={Release=function() release+=1 end},
    ["integrations/websocket"]=integration,["integrations/dashboard"]=integration,
    ["features/quests"]={Reset=function() resets+=1 end},
    ["core/config"]={State=controls,OnChange=function(k,v) actions[k]=v end},["core/manager"]={Cancel=noop},
    remotes={SecureCall=function(fn) return fn() end,
        LocalCollect={Run=function() digs+=1 end,GetCollectorCooldown=function() return .5 end}}
}
for k,v in parts do creators["@s/"..k]=function() return v end end
local tasks=require("@s/core/tasks")
local pause=require("@s/core/pause")
require("@s/startup/2.farming")
local function worker() starts+=1 task.wait() end
tasks.Add("items",task.wait)
tasks.Add("webhook_test",function() one+=1 task.wait() end)
for _,k in {"farm","stall","face","claim_hive","home","planter_timers","boss_timers","webhook"} do tasks.Add(k,worker) end
local first,passive=tasks.Get("farm"),tasks.Get("items")
local owner=Instance.new("ScreenGui")
owner.Parent,owner.DisplayOrder,owner.Enabled={},23,false
local button=require("@s/library/features/pause_button")(owner)
local screen=button.Parent
assert(screen.Name=="AtlasPause" and screen.Parent==owner.Parent and screen.DisplayOrder>owner.DisplayOrder)
local function press(kind)
    local ev={UserInputType=kind or Enum.UserInputType.Touch,Position=vec.zero}
    button.InputBegan:Fire(ev)
    return ev
end
local function tap(kind)
    local ev=press(kind)
    input.InputEnded:Fire(ev)
    button.Activated:Fire(ev)
end
local drag=press()
drag.Position=vec.new(-500,600,0)
input.InputChanged:Fire(drag)
input.InputEnded:Fire(drag)
assert(button.Position.X.Offset==8 and button.Position.Y.Offset==248)
screen.AbsoluteSize=vec.new(720,400,0)
screen:GetPropertyChangedSignal("AbsoluteSize"):Fire()
assert(button.Position.X.Offset==8 and button.Position.Y.Offset==348)
local cancel=press()
cancel.UserInputState=Enum.UserInputState.Cancel
input.InputEnded:Fire(cancel)
local lost=press()
input.WindowFocusReleased:Fire()
input.InputEnded:Fire(lost)
assert(button.Text=="暂停" and not state.Paused and digs==1 and starts==8)
tap()
assert(state.Paused and button.Text=="继续" and controls.autofarm)
assert(state.Context.Cancelled and state.Context.Cancelled2 and state.PauseEpoch==1)
assert(not state.Task1 and not state.Task2 and not state.Status and not next(items.TaskPrioTokens))
assert(not items.PuffshroomCurrent and not items.SproutLooting)
assert(not tasks.Get("farm") and coroutine.status(first)=="dead" and tasks.Get("items")==passive)
assert(not tasks.Get("autodig") and moves==1 and gyro==1 and release==1 and state.Humanoid.AutoRotate)
assert(pause.Set(true) and state.PauseEpoch==1 and closes==2)
tasks.Add("webhook_test",function() error("replayed a one-shot") end)
tasks.Add("home",worker)
assert(starts==8)
tap(Enum.UserInputType.MouseButton1)
assert(not state.Paused and button.Text=="暂停" and resets==1 and not next(state.Context))
assert(starts==16 and digs==2 and one==1 and connects==2 and tasks.Get("items")==passive)
assert(tasks.Get("farm")~=first and coroutine.status(tasks.Get("farm"))=="suspended")
tap()
controls.autofarm=false
actions.autofarm(false)
tasks.Cancel("face")
tap()
assert(digs==2 and starts==23 and not tasks.Get("autodig") and not tasks.Get("face"))
button.Activated:Fire({KeyCode=Enum.KeyCode.ButtonA})
controls.autofarm=true
actions.autofarm(true)
assert(state.Paused and digs==2)
tap()
assert(digs==3 and state.PauseEpoch==3 and starts==30)
tap()
tasks.CancelAll()
owner:Destroy()
assert(screen.dead)
tap()
assert(state.Paused)
pause.Set(false)
assert(not tasks.Get("farm") and starts==30 and digs==3)
print("Pause: touch/mouse/gamepad, drag, resize, cancellation, 9 workers, settings while paused and cleanup ok")
