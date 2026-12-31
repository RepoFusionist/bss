local vec={}
local mt={}
function vec.new(x,y,z)return setmetatable({X=x,Y=y,Z=z},mt)end
vec.zero=vec.new(0,0,0)
function mt.__add(a,b)return vec.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
function mt.__sub(a,b)return vec.new(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
function mt.__mul(a,b)return vec.new(a.X*b,a.Y*b,a.Z*b)end
function mt.__index(v,k)
    if k=="Magnitude"then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z)end
    if k=="Unit"then return v*(1/v.Magnitude)end
end
local function typeof(v)return if getmetatable(v)==mt then "Vector3"else type(v)end
