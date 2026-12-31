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

const function Source(): string
	const url = GetUrl()
	return string.format("loadstring(game:HttpGet(%q))()", if url == "" then DEFAULT_URL else url)
end

return { GetUrl = GetUrl, SetUrl = SetUrl, Source = Source }
