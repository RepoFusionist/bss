-- Atlas #46 (amer6767, 7c17265d), boss subset for the Chinese build.
export type Boss = { Name: string, Key: string, Spawner: string, Config: string, Field: string? }
export type CombatQuest = { read Type: string, read MonsterType: string? }

const BOSSES: { Boss } = {
	{ Name = "King Beetle", Key = "KingBeetle", Spawner = "King Beetle Cave", Config = "king_beetle" },
	{ Name = "Tunnel Bear", Key = "TunnelBear", Spawner = "TunnelBear", Config = "tunnel_bear" },
	{ Name = "Coconut Crab", Key = "CocoCrab", Spawner = "CoconutCrab", Config = "crab", Field = "Coconut Field" },
	{ Name = "Stump Snail", Key = "StumpSnail", Spawner = "StumpSnail", Config = "snail", Field = "Stump Field" },
}

const MOBS: { [string]: string } = {
	Ladybug = "ladybug",
	["Rhino Beetle"] = "beetle",
	Spider = "spider",
	Mantis = "mantis",
	Scorpion = "scorpion",
	Werewolf = "werewolf",
}

const function mob_config(name: string): string?
	for key, config in MOBS do
		if name:lower():find(key:lower(), 1, true) then
			return config
		end
	end
	return nil
end

const function quest_ant(quests: { read CombatQuest }?): boolean
	if not quests then
		return false
	end
	for _, quest in quests do
		if quest.Type == "Ant" then
			return true
		end
	end
	return false
end

const function quest_mob(name: string, quests: { read CombatQuest }?): boolean
	if not quests then
		return false
	end
	for _, quest in quests do
		if quest.Type == "Mob" and quest.MonsterType and quest.MonsterType ~= "" and name:lower():find(quest.MonsterType:lower(), 1, true) then
			return true
		end
	end
	return false
end

const function model_key(name: string): string?
	const base = name:gsub(" %(Lvl %d+%)$", "")
	for _, boss in BOSSES do
		if boss.Name == base then return boss.Key end
	end
	return nil
end

return { MobConfig = mob_config, QuestAnt = quest_ant, Bosses = BOSSES, QuestMob = quest_mob, ModelKey = model_key }
