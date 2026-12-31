-- Read the standard model and the alternate metadata in Atlas #46.
const Types = require("@s/types")
const FindField = require("@s/movement/field").Find
const Rarities = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Mythic = 5 }
const DURATION = 300

const function value(model: Instance, key: string): number?
	local raw = model:GetAttribute(key)
	if raw == nil then
		const child = model:FindFirstChild(key)
		if child and child:IsA("ValueBase") then raw = (child :: any).Value end
	end
	const n = if type(raw) == "string" then tonumber(raw) else raw
	return if type(n) == "number" and n == n and math.abs(n) < math.huge then n else nil
end

const function rarity(name: string): string?
	const lower = name:lower()
	for _, key in { "Mythic", "Legendary", "Epic", "Rare", "Common" } do
		if lower:find(key:lower(), 1, true) then return key end
	end
	return nil
end

const function timer(text: string): number?
	const m, s = text:match("(%d+)%s*:%s*(%d%d)")
	if m and s then return (tonumber(m) or 0) * 60 + (tonumber(s) or 0) end
	const seconds = text:match("(%d+)%s*[sS]") or text:match("(%d+)%s*秒")
	return if seconds then tonumber(seconds) else nil
end

const function level(text: string): number?
	const clean = text:gsub("<[^>]+>", ""):lower()
	const n = clean:match("lvl%s*%.?%s*(%d+)") or clean:match("level%s*(%d+)") or clean:match("(%d+)%s*级")
	return if n then tonumber(n) else nil
end

const function labels(model: Instance): (TextLabel?, TextLabel?)
	const top = model:FindFirstChild("Puffball Top")
	const attachment = top and top:FindFirstChild("Attachment")
	const gui = attachment and attachment:FindFirstChild("Gui")
	if not gui then return nil, nil end
	const row = gui:FindFirstChild("NameRow")
	local title = row and row:FindFirstChild("TextLabel")
	if title and not title:IsA("TextLabel") then title = nil end
	for _, child in gui:GetChildren() do
		const bar = child.Name == "BarRow" and child:FindFirstChild("Bar")
		const fill = bar and bar:FindFirstChild("FillBar")
		const count = bar and bar:FindFirstChild("NumberLabel")
		if fill and count and fill:IsA("Frame") and count:IsA("TextLabel")
			and fill.BackgroundColor3 == Color3.fromRGB(157, 114, 73) then
			return title, count
		end
	end
	return title, nil
end

const function Remaining(data: Types.Puffshroom): number
	if data.TimeLabel then
		const seconds = timer(data.TimeLabel.Text)
		if seconds then return seconds end
	end
	return if data.ExpiresAt then math.max(data.ExpiresAt - os.clock(), 0) else 0
end

const function Read(model: Instance, previous: Types.Puffshroom?): Types.Puffshroom?
	const stem = model:FindFirstChild("Puffball Stem")
	if not stem or not stem:IsA("BasePart") then return nil end
	const field = FindField(stem.Position)
	if not field then return nil end
	const now = os.clock()
	const first = if previous then previous.FirstSeen else now
	local rank = rarity(model.Name)
	local lvl = value(model, "Level") or value(model, "Lvl")
	local seconds = value(model, "TimeLeft") or value(model, "RemainingTime")
	const finish = value(model, "EndTime") or value(model, "ExpireTime") or value(model, "Expiration")
	const spawnTime = value(model, "SpawnTime")
	local expires
	if finish then
		expires = now + finish - workspace:GetServerTimeNow()
	elseif seconds then
		-- A replicated snapshot can stay unchanged for multiple scans.
		expires = if previous and seconds == previous.Snapshot then previous.ExpiresAt else now + seconds
	elseif spawnTime then
		expires = now + spawnTime + DURATION - workspace:GetServerTimeNow()
	end

	local title, clockLabel = labels(model)
	if title then
		lvl = lvl or level(title.Text)
		rank = rank or rarity(title.Text)
	end
	if expires then clockLabel = nil end
	if not lvl or not rank or not (clockLabel or expires) then
		for _, label in model:GetDescendants() do
			if not label:IsA("TextLabel") then continue end
			lvl = lvl or level(label.Text)
			rank = rank or rarity(label.Text)
			if not (clockLabel or expires) and timer(label.Text) then
				const owner = label.Parent
				if label.Name:lower():find("time", 1, true) or (owner and owner.Name:lower():find("time", 1, true))
					or label.Text:lower():find("time", 1, true) or label.Text:find("%d+:%d%d") then
					clockLabel = label
				end
			end
			if lvl and rank and (clockLabel or expires) then break end
		end
	end
	const name = rank or "Common"
	return {
		FirstSeen = first,
		Snapshot = if finish then nil else seconds,
		ExpiresAt = expires or first + DURATION,
		TimeLabel = clockLabel,
		Rarity = Rarities[name],
		RarityName = name,
		Level = lvl or 1,
		Pos = stem.Position,
		Field = field,
	}
end

return { Read = Read, Remaining = Remaining, Rarities = Rarities }
