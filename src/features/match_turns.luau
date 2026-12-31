-- One outstanding selection. As in Atlas #91, a pending reply blocks input
-- even if the grid has already enabled its buttons again.
local TIMEOUT = 10
local SETTLE = 0.18

local function count(t)
    local n = 0
    for _, value in t do if value then n += 1 end end
    return n
end

local function choose(board, first, blacklist, priorities)
    local slots = board.Grid.SlotArray
    local matched, revealed = board.MatchedTiles, board.RevealedTiles
    local seen, fresh, other = {}, {}, {}
    local pair, score = nil, -1
    local function rank(item)
        return if type(priorities) == "table" and type(priorities[item]) == "number" then priorities[item] else 0
    end
    local wanted = first and revealed[first]
    if first and not wanted then return nil end
    for index = 1, board.NumTiles do
        if index == first or matched[index] then continue end
        local slot = slots[index]
        local tile = slot and slot.Tile
        if not tile or not tile.Button or tile.Alive == false or slot.Alive == false then continue end
        if tile.Flipped == false or tile.InputActive == false or not tile.Button.Visible then continue end
        local reward = revealed[index]
        if not reward then
            table.insert(fresh, index)
        else
            if not blacklist[reward] then
                if wanted == reward then return index end
                if not first and seen[reward] then
                    if rank(reward) > score then pair, score = seen[reward], rank(reward) end
                    seen[reward] = 0
                else
                    seen[reward] = index
                end
            end
            table.insert(other, index)
        end
    end
    if pair and priorities and #fresh > 0 then
        for name, single in seen do
            if single > 0 and rank(name) > score then pair = nil; break end
        end
    end
    if pair then return pair end
    if #fresh > 0 then return fresh[math.random(#fresh)] end
    if #other > 0 then return other[math.random(#other)] end
    return nil
end

local function step(session, board, now, selectCard, values, console, names)
    if session.manual or session.done then return end
    if board and board.Frame and board.Frame ~= session.frame
        and not board.Frame:IsDescendantOf(session.frame) and not session.frame:IsDescendantOf(board.Frame) then
        if now - session.started >= TIMEOUT then return "正在等待新牌盘" end
        return
    end
    local grid = board and board.Grid
    if not grid or not grid.Alive or not grid.SlotArray or not board.GameType
        or not board.MatchedTiles or not board.RevealedTiles or not board.NumTiles or not board.Chances then
        if now - session.started > TIMEOUT then return "未能读取牌盘" end
        return
    end
    if session.game and session.game ~= board then return "牌盘已更换" end
    session.game = board
    local matched, revealed = board.MatchedTiles, board.RevealedTiles
    local total, known = count(matched), count(revealed)
    if board.Finished or board.Chances <= 0 or (board.NumTiles > 0 and total >= board.NumTiles) then
        local rewards, seen = {}, {}
        for index, yes in matched do
            local reward = revealed[index]
            if yes and reward and not seen[reward] then
                seen[reward] = true
                table.insert(rewards, require("@s/utils/zhCN").Option(reward))
            end
        end
        session.done = true
        if console and #rewards > 0 then console.Status(true, "记忆配对奖励", table.concat(rewards, "、")) end
        return
    end
    -- The selected index alone can change on an ignored click (upstream #55).
    if board.Chances ~= session.chances or total ~= session.matched or known ~= session.known then
        session.chances, session.matched, session.known = board.Chances, total, known
        session.progress = now
        if console then console.Status(true, names[board.GameType.Name] or "记忆配对", "剩余机会", board.Chances) end
    end
    if now - session.progress >= TIMEOUT then return "牌盘长时间没有进展" end
    if not grid.InputActive or board.WaitingForResponse then
        session.readyAt = nil
        return
    end
    if not session.readyAt then session.readyAt = now + SETTLE end
    if now < session.readyAt then return end
    local pending = session.pending
    if pending then
        local index = pending.index
        if board.Chances ~= pending.chances or total ~= pending.matched then
            session.first = nil
        elseif not pending.second and revealed[index] then
            local slot = grid.SlotArray[index]
            local tile = slot and slot.Tile
            if pending.known and (not tile or tile.Flipped ~= false) then return end
            session.first = index
        else
            if now - pending.at >= 7 then return "上一张牌尚未确认" end
            return
        end
        session.pending = nil
        session.readyAt = now + SETTLE
        return
    end
    local first = session.first
    if not first then
        local last = board.LastSelectedIndex
        local slot = last and grid.SlotArray[last]
        if slot and slot.Tile and not matched[last] and slot.Tile.Flipped == false then first = last end
    end
    local blacklist = values[`memorymatch_bl_{board.GameType.Name}`]
    local priorities = values.memorymatch_rare_hunt and values["memorymatch_rare_" .. board.GameType.Name]
    local index = choose(board, first, if type(blacklist) == "table" then blacklist else {}, priorities)
    if not index then return end
    session.pending = {index=index, chances=board.Chances, matched=total, known=revealed[index],
        second=first ~= nil, at=now}
    session.readyAt = nil
    if not selectCard(grid.SlotArray[index]) then return "卡牌按钮尚未就绪" end
end

return step
