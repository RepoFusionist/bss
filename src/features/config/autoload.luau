const State = require("@s/state")
const Config = require("@s/core/config")

const Services = require("@s/services")
const Player = Services.LocalPlayer
const HttpService = Services.HttpService

const DEFAULT = "default"
const AUTOLOAD_PATH = "atlas/_autoload.json"
const BACKUP_PATH = "atlas/_autoload_backup.json"
const OWN_ID = tostring(Player.UserId)

-- stylua: ignore
if not isfile(`atlas/{DEFAULT}.json`) then
	const ok, err = Config.WriteConfig(DEFAULT, "{}")
	if not ok then warn(`Failed to create default config: {err}`) end
end

type AutoloadMap = { [string]: { string }? }
local autoload_map: AutoloadMap = {}
local load_error: string?

const Store = require("@s/utils/autoload_store")
const function read_map()
	return Store.Read(isfile, readfile, function(raw)
		return HttpService:JSONDecode(raw)
	end, AUTOLOAD_PATH)
end

const initial, reason = read_map()
if initial then
	autoload_map = initial
else
	load_error = reason
	const ok, raw = pcall(readfile, AUTOLOAD_PATH)
	if ok and type(raw) == "string" and pcall(writefile, BACKUP_PATH, raw) then
		load_error = `自动加载文件已损坏，备份保存在 {BACKUP_PATH}`
	end
end

const own_entry = autoload_map[OWN_ID]
const alias = autoload_map[Player.Name]

const function save_autoload_file(map: AutoloadMap): (boolean, string?)
	const ok, err = pcall(function()
		writefile(AUTOLOAD_PATH, HttpService:JSONEncode(map))
	end)

	return ok, if ok then nil else tostring(err)
end

if not own_entry or own_entry[2] ~= Player.Name or alias then
	const old = own_entry or alias

	autoload_map[OWN_ID] = {
		if old then old[1] else DEFAULT,
		Player.Name,
	}

	if alias then
		autoload_map[Player.Name] = nil
	end

	if not load_error then
		-- stylua: ignore start
		const ok, err = save_autoload_file(autoload_map)
		if not ok then warn(`Failed to save autoload map: {err}`) end
	end
end

const function GetMap(): { string }
	const t = {}
	for _, data in autoload_map do
		table.insert(t, data[2])
	end
	table.sort(t)
	return t
end

const function save_autoload(map: AutoloadMap): (boolean, string?)
	const ok, err = save_autoload_file(map)
	if ok then
		autoload_map = map
	end
	return ok, err
end

const function set_autoload_entry(index: string, entry: { string }?): (boolean, string?)
	-- Read before each edit so a second account's changes survive this save.
	const ok, err, updated = Store.Update(read_map, save_autoload_file, function(map)
		map[index] = entry
	end)
	if updated then autoload_map = updated end
	return ok, err
end

const function Add(username: string): (boolean, string?)
	if username == "" then
		return false, "Username cannot be empty"
	elseif username == Player.Name then
		return false, "Cannot add your own username"
	elseif autoload_map[username] then
		return false, "Username already added"
	else
		for _, data in autoload_map do
			if data[2] == username then
				return false, "Username already added"
			end
		end
	end

	-- stylua: ignore start
	const config = State.SelectedConfig
	const ok, err = set_autoload_entry(username, { config, username })
	if not ok then return false, err end
	-- stylua: ignore end

	State.SelectedProfile = {
		UserId = nil,
		Username = username,
		Autoload = config,
	}

	return true, nil
end

const function Delete(): (boolean, string?)
	const selected_profile = State.SelectedProfile
	const index = selected_profile.UserId or selected_profile.Username

	if index == OWN_ID then
		return false, "Cannot delete your own autoload profile"
	end

	-- stylua: ignore start
	const ok, err = set_autoload_entry(index, nil)
	if not ok then return false, err end
	-- stylua: ignore end

	const own_entry = autoload_map[OWN_ID]
	State.SelectedProfile = {
		UserId = OWN_ID,
		Username = Player.Name,
		Autoload = if own_entry then own_entry[1] else State.ActiveConfig,
	}

	return true, nil
end

const function Select(username: string): (boolean, string?)
	for user_id, data in autoload_map do
		if data[2] == username then
			State.SelectedProfile = {
				UserId = user_id,
				Username = username,
				Autoload = data[1],
			}
			return true, nil
		end
	end

	return false, `Autoload not found for {username}`
end

const function Set(): (boolean, string?)
	const config = State.SelectedConfig
	const selected_profile = State.SelectedProfile
	const index = selected_profile.UserId or selected_profile.Username

	-- stylua: ignore start
	const ok, err = set_autoload_entry(index, { config, selected_profile.Username })
	if not ok then return false, err end
	-- stylua: ignore end

	selected_profile.Autoload = config
	return true, nil
end

const function LoadPlayerConfig(load_config: (string) -> (boolean, string?)): string?
	-- stylua: ignore start
	const autoload = autoload_map[OWN_ID]
	if not autoload then return nil end
	-- stylua: ignore end

	const config = autoload[1]
	const ok, err = load_config(config)
	if ok then
		State.SelectedProfile.Autoload = config
		State.SelectedConfig = config
	else
		load_error = load_error or `Failed to load autoload config "{config}": {err}`
		const ok2, err2 = load_config(DEFAULT)

		if ok2 then
			State.SelectedConfig = DEFAULT
			State.SelectedProfile.Autoload = DEFAULT
		else
			warn(`Failed to load default config: {err2}`)
		end
	end

	if load_error then
		Config.Set("autofarm", false, true)
	end

	return load_error
end

const function Redirect(name: string, replacement: string): (boolean, string?)
	if not Config.ValidName(name) or not Config.ValidName(replacement) then return false, "配置名称无效" end
	const old_map, problem = read_map()
	if not old_map then return false, problem end
	local updated: AutoloadMap?

	for index, entry in old_map do
		if entry and entry[1] == name then
			const map = updated or table.clone(old_map)
			map[index] = { replacement, entry[2] }
			updated = map
		end
	end

	if updated then
		if not isfile(`atlas/{replacement}.json`) then
			return false, "Cannot redirect to a missing config"
		end

		-- stylua: ignore start
		const ok, err = save_autoload(updated)
		if not ok then return false, err end
	end

	const selected = State.SelectedProfile
	const ok, err = pcall(delfile, `atlas/{name}.json`)

	if not ok and updated then
		const ok2, err2 = save_autoload(old_map)
		if not ok2 then
			if selected.Autoload == name then
				selected.Autoload = replacement
			end

			return false, `{err}\n{err2}`
		end
	elseif ok and updated and selected.Autoload == name then
		selected.Autoload = replacement
	end

	return ok, if ok then nil else `Failed to delete config file: {err}`
end

return {
	GetMap = GetMap,
	Add = Add,
	Delete = Delete,

	Select = Select,
	Set = Set,

	LoadPlayerConfig = LoadPlayerConfig,
	Redirect = Redirect,
}
