-- Lightweight Roblox signals and controls. Keep the production modal and action logic.
local function noop() end
local function warn(...) error(table.concat({...}, " ")) end
local function signal()
    local events = {}
    local s = {}
    function s:Connect(fn)
        local link = {}
        function link:Disconnect() events[link] = nil end
        events[link] = fn
        return link
    end
    function s:Once(fn)
        local link
        link = self:Connect(function(...) link:Disconnect() fn(...) end)
        return link
    end
    function s:Fire(...)
        for k, fn in table.clone(events) do if events[k] then fn(...) end end
    end
    return s
end
local Enum = setmetatable({}, {__index=function(self,group)
    local enum = setmetatable({}, {__index=function(_,id) return group.."."..id end})
    self[group] = enum
    return enum
end})
local Vector3,Vector2 = vec,{new=function(x,y) return vec.new(x,y,0) end,zero=vec.zero,one=vec.new(1,1,0)}
local function color() return {Lerp=color} end
local Color3 = {fromRGB=color,new=color}
local UDim = {new=function(s,x) return {Scale=s,Offset=x or 0} end}
local UDim2 = {}
function UDim2.new(a,b,c,d)
    if type(a)=="table" then return {X=a,Y=b} end
    return {X=UDim.new(a,b),Y=UDim.new(c,d)}
end
function UDim2.fromOffset(x,y) return UDim2.new(0,x,0,y) end
function UDim2.fromScale(x,y) return UDim2.new(x,0,y,0) end
local NumberSequence,NumberSequenceKeypoint = {new=noop},{new=noop}
local workspace = {FindFirstChild=noop}
local objects,Instance = {},{}
function Instance.new(class)
    local obj = {ClassName=class,AbsoluteSize=vec.new(360,300,0),AbsolutePosition=vec.zero,Visible=true,
        Activated=signal(),Destroying=signal(),InputBegan=signal(),MouseEnter=signal(),MouseLeave=signal(),
        Position=UDim2.new(),Text="",signals={}}
    function obj:GetPropertyChangedSignal(name)
        self.signals[name] = self.signals[name] or signal()
        return self.signals[name]
    end
    function obj:Destroy()
        if self.dead then return end
        self.dead = true
        self.Destroying:Fire()
        for _,child in objects do if child.Parent==self then child:Destroy() end end
        self.Parent=nil
    end
    function obj:Clone()
        assert(self.Name=="Modal")
        local frame = Instance.new("Frame")
        local box = Instance.new("ScrollingFrame")
        box.TextBox = Instance.new("TextBox")
        box.TextBox.Parent = box
        frame.ScrollingFrame,box.Parent = box,frame
        return frame
    end
    table.insert(objects,obj)
    return obj
end
local task={wait=coroutine.yield,delay=function() return coroutine.create(noop) end}
function task.spawn(fn,...)
    local t = if type(fn)=="thread" then fn else coroutine.create(fn)
    local ok,err=coroutine.resume(t,...)
    assert(ok,err)
    return t
end
task.defer,task.cancel=task.spawn,coroutine.close
