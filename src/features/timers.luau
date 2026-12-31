-- Based on atlasbss #76 (nightlywave) and the spawner map in #62.
const config = require("@s/core/config")
const mobs = require("@s/features/mobs_core").SPAWNERS
const bosses = {
    {"突击小鸡", "Commando Chick", "timer_commando"},
    {"椰子蟹", "CoconutCrab", "timer_crab"},
    {"隧道熊", "TunnelBear", "timer_tunnel"},
    {"甲虫王", "King Beetle Cave", "timer_beetle"},
    {"树桩蜗牛", "StumpSnail", "timer_snail"},
}
const names = {ladybug="瓢虫", beetle="犀牛甲虫", spider="蜘蛛", mantis="螳螂", scorpion="蝎子", werewolf="狼人"}
local function labelTime(spawners, id)
    local spawner = spawners and spawners:FindFirstChild(id)
    if not spawner then return nil end
    local attachment = spawner:FindFirstChild("TimerAttachment") or spawner:FindFirstChild("Attachment")
    local gui = attachment and attachment:FindFirstChild("TimerGui")
    local label = gui and gui:FindFirstChild("TimerLabel")
    if not label then label = spawner:FindFirstChild("TimerLabel", true) end
    if not label or not label:IsA("TextLabel") then return nil end
    if not label.Visible then return true, "已刷新" end
    local text = label.Text:gsub("<[^>]+>", ""):gsub("^[^:0-9]+:%s*", ""):match("^%s*(.-)%s*$")
    if text == "" or text == "..." or text == "?" then return nil end
    if text:lower() == "ready" or text == "已刷新" or text:match("^0+$")
        or text:match("^0+:0+$") or text:match("^0+:0+:0+$") or text:match("^0+%s*[sS]$") or text:match("^0+%s*秒$") then
        return true, "已刷新"
    end
    if gui and gui:IsA("BillboardGui") and not gui.Enabled then return nil end
    if not text:find("%d") then return nil end
    return false, text
end
local stats={}
local function read(id)
    local ok, ready, text = pcall(labelTime, workspace:FindFirstChild("MonsterSpawners"), id)
    if ok and ready ~= nil then return ready, text end
    -- Consult the existing stat cache when the game's timer has not replicated.
    local now=os.clock()
    local entry=stats[id]
    if not entry or now>=entry.retryAt then
        local success, value, seconds = pcall(require("@s/remotes").IsMobReady, id)
        entry={retryAt=now+0.8, valid=success, value=value, seconds=seconds}
        stats[id]=entry
    end
    local success, value, seconds = entry.valid, entry.value, entry.seconds
    if success and type(seconds) == "number" and seconds >= 0 and seconds < math.huge then
        if value == true then return true, "已刷新" end
        seconds = math.ceil(seconds)
        return false, string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
    end
    return nil, "暂时无法读取"
end
local function duration(text)
    local h,m,s=text:match("^(%d+):(%d+):(%d+)$")
    if h then return tonumber(h)*3600+tonumber(m)*60+tonumber(s) end
    m,s=text:match("^(%d+):(%d+)$")
    if m then return tonumber(m)*60+tonumber(s) end
    return math.huge
end
local function update(id, value)
    local fn = config.GetUpdateEvent(id)
    if fn then fn(value) end
end
local onMobs
local function refresh()
    for _, row in bosses do
        local _, text = read(row[2])
        update(row[3], row[1] .. "：" .. text)
    end
    local groups, snapshot = {}, {}
    for id, info in mobs do
        if require("@s/movement/field").FieldNames[info.Field] then
            local group = groups[info.Setting] or {count=0, ready=0, unknown=0}
            groups[info.Setting] = group
            local ready, text = read(id)
            snapshot[id] = ready
            group.count += 1
            if ready == true then group.ready += 1
            elseif ready == nil then group.unknown += 1
            elseif not group.time or duration(text)<duration(group.time) then group.time = text end
        end
    end
    for key, name in names do
        local g = groups[key]
        local label = "田地未解锁"
        if g then
            if g.count == g.unknown then label = "暂时无法读取"
            elseif g.ready > 0 then label = string.format("已刷新 %d/%d",g.ready,g.count)
            elseif g.count == 1 then label = g.time
            elseif duration(g.time)<math.huge then label = "最快 "..g.time
            else label = "冷却中" end
            if g.unknown > 0 and g.unknown < g.count then label ..= "（部分未知）" end
        end
        update("timer_mob_" .. key, name .. "：" .. label)
    end
    if onMobs then onMobs(snapshot) end
end
return {
    Read = read,
    WatchMobs = function(fn) onMobs = fn end,
    Start = function()
        require("@s/core/tasks").Add("boss_timers", function()
            while require("@s/state").Active do
                refresh()
                task.wait(1)
            end
        end)
    end,
}
