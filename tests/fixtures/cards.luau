local a={cache={}}
local now=1
local os={clock=function()return now end}
local Enum={UserInputType={Touch=1,MouseButton1=2},KeyCode={ButtonA=9}}
local function signal()
 local connections={}
 local event={}
 function event:Connect(callback)
  local link={}
  connections[link]=callback
  function link:Disconnect()connections[self]=nil end
  return link
 end
 event.Once=event.Connect
 function event:Fire(...)for _,fn in connections do fn(...)end end
 function event:empty()return not next(connections) end
 return event
end
local function node(name,isButton)
 local v={Name=name,Visible=true,InputBegan=signal(),Parent=true}
 function v:FindFirstChild(name)return self[name]end
 function v:IsA(class)return class=="GuiObject" or (isButton and class=="GuiButton")end
 return v
end
local pg=node("PlayerGui")
local gui=node("ScreenGui")
gui.Enabled=true
pg.ScreenGui=gui
local layer=node("MinigameLayer")
gui.MinigameLayer=layer
local frame=node("MemoryMatch")
frame.ChancesFrame=node("ChancesFrame")
frame.Position={Y={Scale=1}}
frame.AbsolutePosition={X=100,Y=15}
frame.AbsoluteSize={X=380,Y=310}
gui.AbsoluteSize={X=580,Y=350}
function layer:GetChildren()return {frame}end
local grid=node("GuiGrid")
frame.GuiGrid=grid
grid.DescendantAdded=signal()
grid.DescendantRemoving=signal()
local btn=node("Card",true)
function grid:GetDescendants()return {btn}end
local screen={Parent=true,Enabled=true,Destroying=signal()}
local heartbeat=signal()
local player={FindFirstChildOfClass=function()return pg end}
local cfg={memorymatch_autoplay=true}
local warnings=0
local console={Status=function()end,Warn=function()warnings+=1 end}
function a.h()return {Values=cfg}end
local runtime={Console=console,Paused=false}
function a.f()return runtime end
function a.a()return {RunService={Heartbeat=heartbeat},LocalPlayer=player}end
-- insert modules
local guard=a.match_board()
local step=a.match_turns()
local active
local function makeBoard()
 local b={Chances=4,MatchedTiles={},RevealedTiles={},NumTiles=4,GameType={Name="Basic"},
  Grid={InputActive=true,Alive=true,SlotArray={}}}
 for i=1,4 do
  b.Grid.SlotArray[i]={Index=i,Tile={Button=node("card",true),Flipped=true,Alive=true,InputActive=true}}
 end
 return b
end
local selected={}
local function selectCard(slot)
 assert(not active.WaitingForResponse and active.Grid.InputActive)
 table.insert(selected,slot.Index)
 return true
end
local function play(session,stamp)
 return step(session,active,stamp,selectCard,cfg,console,{})
end
local function tick(delay)
 now+=delay or 0.25
 heartbeat:Fire()
 return guard.Handle(play,{})
end
local function newGame()
 layer.Visible=false
 assert(tick() and screen.Enabled)
 layer.Visible=true
 active=makeBoard()
 table.clear(selected)
 assert(not tick() and not screen.Enabled)
end
layer.Visible=false
guard.Start(screen)
assert(screen.Enabled)
newGame()
active.WaitingForResponse=true
tick(1)tick(1)
assert(#selected==0)
active.WaitingForResponse=false
tick()tick()
assert(#selected==1)
local first=selected[1]
active.LastSelectedIndex=first
tick()tick(0.5)
assert(#selected==1,"an index alone should never authorize a second pick")
active.WaitingForResponse=true
active.RevealedTiles[first]="Honey"
local other=first%4+1
active.RevealedTiles[other]="Honey"
active.Grid.SlotArray[first].Tile.Flipped=false
tick(2)tick(2)
assert(#selected==1)
active.WaitingForResponse=false
active.Grid.InputActive=false
tick()tick()
assert(#selected==1)
active.Grid.InputActive=true
tick()tick()tick()
assert(#selected==2 and selected[2]==other)
active.LastSelectedIndex=other
active.Grid.SlotArray[other].Tile.Flipped=false
tick()tick()tick()
assert(#selected==2)
active.MatchedTiles[first]=true
active.MatchedTiles[other]=true
active.LastSelectedIndex=nil
tick()tick()
assert(#selected==3 and selected[3]~=first and selected[3]~=other)
btn.InputBegan:Fire({UserInputType=Enum.UserInputType.Touch})
active.Chances-=1
for i=1,6 do tick(3)end
assert(#selected==3 and warnings==0,"manual takeover")
newGame()
local extra=node("DynamicCard",true)
grid.DescendantAdded:Fire(extra)
extra.InputBegan:Fire({UserInputType=Enum.UserInputType.MouseButton1})
grid.DescendantRemoving:Fire(extra)
assert(extra.InputBegan:empty())
tick(1)tick(1)
assert(#selected==0)
frame.Visible=false
assert(tick() and screen.Enabled and btn.InputBegan:empty())
frame.Visible=true
newGame()
cfg.memorymatch_autoplay=false
tick()tick(3)
assert(#selected==0)
pg.ScreenGui=nil
assert(tick() and screen.Enabled)
pg.ScreenGui=gui
cfg.memorymatch_autoplay=true
newGame()
active.RevealedTiles={[1]="Honey",[2]="Honey",[3]="Royal Jelly",[4]="Royal Jelly"}
cfg.memorymatch_bl_Basic={Honey=true}
tick(1)tick()
assert(#selected==1 and selected[1]==3)
active.Grid.SlotArray[3].Tile.Flipped=false
active.LastSelectedIndex=3
tick()tick()tick()
assert(#selected==2 and selected[2]==4)
active.Finished=true
tick()tick()
assert(#selected==2 and screen.Enabled,"completed sessions restore Atlas")
newGame()
active.Grid.SlotArray[1]=nil
active.Grid.SlotArray[2].Tile=nil
active.Grid.SlotArray[3].Tile.Button=nil
active.Grid.SlotArray[4].Tile.InputActive=false
tick(1)tick()
assert(#selected==0)
active.Grid.SlotArray[4].Tile.InputActive=true
tick()
assert(#selected==1 and selected[1]==4)
for _=1,12 do tick(1)end
assert(#selected==1 and warnings==1)
assert(tick(16) and screen.Enabled,"no endless retries")
newGame()
active.Frame={IsDescendantOf=function()return false end}
function frame:IsDescendantOf()return false end
tick(1)tick(1)
assert(#selected==0,"ignore previous board during replacement")
active.Frame=frame
tick()tick()
assert(#selected==1)
frame.ChancesFrame.CountLabel={IsA=function(_,k)return k=="TextLabel" end,Text="0"}
assert(tick() and screen.Enabled)
frame.ChancesFrame.CountLabel=nil
newGame()
frame.AbsolutePosition.Y=gui.AbsoluteSize.Y
assert(tick() and screen.Enabled)
frame.AbsolutePosition.Y=15
screen.Enabled=false
tick()
layer.Visible=false
tick()
assert(not screen.Enabled,"preserve previously hidden Atlas")
screen.Enabled=true
newGame()
runtime.Paused=true
tick(1) tick(90)
assert(#selected==0,"no automatic turns while paused")
runtime.Paused=false
tick(0.1) tick(1) tick()
assert(#selected==1,"a paused game can resume without timing out")
newGame()
screen.Destroying:Fire()
assert(screen.Enabled and btn.InputBegan:empty() and heartbeat:empty())
print("Cards: mobile layout, passive overlay, delayed reply, pair choice, no repeated clicks, manual touch and mouse takeover, UI rebuild and teardown ok")
