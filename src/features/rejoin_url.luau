-- Separate local preference. Imported profiles and the dashboard cannot change it.
const URL_PATH = "atlas/_rejoin_url.txt"
const DEFAULT_URL = "https://bot.sunxiaochuan258.de5.net/atlas/bss.lua"

const function parse(value: string): string?
	if not value:find("%S") then return "" end
	const url = value:match([[https://[^%s"']+]])
	if not url or not url:match("^https://[%w%.%-]+[:%d]*/") or url:find("%c") then return nil end
	return url
end

const function GetUrl(): string
	const ok, value = pcall(function()
		return if isfile(URL_PATH) then readfile(URL_PATH) else ""
	end)
	return if ok and type(value) == "string" then parse(value) or "" else ""
end

const function SetUrl(value: string): boolean
	const url = parse(value)
	if not url then return false end
	const ok = pcall(writefile, URL_PATH, url)
	return ok
end

-- The queued source runs in the new session. A second copy may start while
-- HttpGet yields. Retry only acquisition and compilation, never a running copy.
const LOADER = [[
for attempt = 1, 5 do
	if _G.atlas or _G.loading then return end
	local ok, code = pcall(function() return game:HttpGet(%q) end)
	if _G.atlas or _G.loading then return end
	if ok and type(code) == "string" and code:find("%%S") then
		local compiled, run = pcall(loadstring, code)
		if _G.atlas or _G.loading then return end
		if compiled and type(run) == "function" then return run() end
	end
	if attempt < 5 then task.wait(5) end
end
]]

const function Source(): string
	const url = GetUrl()
	return string.format(LOADER, if url == "" then DEFAULT_URL else url)
end

return { GetUrl = GetUrl, SetUrl = SetUrl, Source = Source }
