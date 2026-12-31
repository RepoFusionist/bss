export type CacheNumberMap = { [string]: number? }
export type CacheNumberMaps = { [string]: CacheNumberMap? }

export type CacheTotals = {
	GBCRem: number?,
	Bundles: CacheNumberMap?,
}

export type HiveBalloonData = {
	Pollen: number,
	LastDecayUpdate: number,
	PollenReached: number,
}

export type BlenderOrder = {
	Recipe: string,
	Count: number,
}

export type BlenderState = BlenderOrder & {
	StartTime: number,
}

export type AbilityData = {
	StartTime: number,
	UseTime: number,
	OnCooldown: boolean,
	TriggerValues: { number },
}

--- Names are the same as in the game's BeequipFile
export type BeequipFile = {
	--- Type
	T: string?,
	--- Quality, from 0 to 1
	Q: number?,
	--- Wax history
	W: { unknown }?,
	--- Upgrade count
	UC: number?,
	--- Inbox time
	IT: number?,
	IDs: { number }?,
}

export type Honeycomb = {
	[string]: { [string]: { Type: string?, Lvl: number, Bond: number? } },
}

export type RBCQuestTask = {
	Type: string,
	Zone: string?,
	Color: string?,
	MonsterType: string?,
	Amount: number?,
}

export type RBCQuest = {
	Tasks: { RBCQuestTask },
	Reward: number?,
}

export type RBCChallenge = {
	Round: number,
	RoundState: (string | boolean)?,
	QuestRerolls: number?,
	RoundBeeRerolls: number?,
	RoundUpgradeRerolls: number?,
	ActiveQuest: RBCQuest?,
	ActiveUpgrades: { { any } }?,
	ActiveBees: { [string | number]: { [string | number]: any } }?,
}

export type RBCUpgrade = {
	read MaxStacks: number?,
	read BuffMods: {
		{
			read Type: string,
			read Op: string?,
			read Value: number?,
			read MinValue: number?,
			read Params: { read Color: string?, read Tag: string? }?,
		}
	}?,
}

export type BeeFile = {
	Type: string,
	Lvl: number?,
}

export type ClientStatCache = {
	RoboChallenges: { ActiveChallenge: RBCChallenge?, HighestRound: number? }?,
	Abilities: { [string]: AbilityData? },
	Accessories: { string },
	Badges: CacheNumberMap?,
	BlenderState: BlenderState?,
	Collectors: { string },
	Eggs: CacheNumberMap,
	Beequips: {
		Case: { { IDs: { number }? } },
		Storage: { BeequipFile },
		Inbox: { BeequipFile },
	}?,
	EquippedCollector: string,
	EquippedParachute: string,
	EquippedSprinkler: string,
	Groups: { number },
	HiveBalloon: HiveBalloonData?,
	Honeycomb: Honeycomb,
	MonsterTimes: CacheNumberMap,
	PlayerActiveTimes: CacheNumberMap,
	Quests: {
		Active: { { Name: string, StartValues: { number } } },
		Completed: { string },
		PoolTimers: CacheNumberMap,
		PoolLastQuests: { [string]: string? },
	},
	Settings: {
		PlayerActivesBar: { string }?,
		RollToGifted: boolean?,
		RollToLegendary: boolean?,
		RollToMythic: boolean?,
		MusicMuted: boolean?,
		PollenPopUps: boolean?,
		PollenTextLarge: boolean?,
		Hotkeys: boolean?,
		MConvHotkey: boolean?,
		TRequests: boolean?,
		HideGlitchFX: boolean?,
		HideOtherBees: boolean?,
		HoneysuckleOn: boolean?,
		HideAds: boolean?,
	},
	Stickers: {
		BookSize: number,
		Book: { [number]: { number }? },
		Inbox: { [number]: { number }? },

		SpreadID: number,
		SpreadEpoch: number,

		Stack: {
			IDs: { number },
			LastAddTime: number,
			LastActivateTime: number,
		},
	},
	Totals: CacheTotals,
	SystemTimes: CacheNumberMap,
	ToyTimes: CacheNumberMap,
	ToyPlaytimes: CacheNumberMap?,
	WindShrine: { WindyFavor: number? }?,
}
