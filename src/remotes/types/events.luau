const Types = require("@s/types")

export type ItemData = {
	Name: Types.Material
		| Types.PlanterTypeDisplayName
		| "Sprinkler Builder"
		| "Coconut"
		| "Micro-Converter"
		| "Whirligig"
		| "Magic Bean",
}

export type EquipData = {
	Type: string,
	Category: "Accessory" | "Collector" | "Eggs",
	Amount: number?,
}

export type BlenderRecipes = {
	[string]: {
		Time: number,
		Ingredients: { { Type: string, Amount: number } },
	},
}

export type PurchaseData = {
	Type: string,
	Category: "Bundle",
}

export type Events = {
	-- RemoteEvents
	PlayerActivesCommand: (data: ItemData) -> (),
	StickerPrinterActivate: (egg_name: string) -> (),
	PlayerSettingsEvent: (setting: string, value: boolean) -> (),
	PlanterModelCollect: (actor_id: number) -> (),
	WindShrineTrigger: () -> (),
	BadgeEvent: (action: "Collect", name: string) -> (),

	RoboBearQuestSelect: (option: number) -> (),
	RoboBearBeeSelect: (option: number) -> (),
	RoboBearUpgradeSelect: (option: number) -> (),
	RoboBearReroll: () -> (),
	RoboBearRoundStart: () -> (),
	RoboBearRoundEnd: (quit: boolean) -> (),
	RoboBearClaimRewards: () -> (),

	-- RemoteFunctions
	NectarCondenser: (nectar: string) -> (),
	BlenderCommand: (action: "PlaceOrder" | "StopOrder", order: Types.BlenderOrder?) -> Types.BlenderState?,
	WindShrineDonation: (item: string, amount: number) -> (),
	ItemPackageEvent: (action: string, data: EquipData) -> boolean,
	BeequipEvent: (action: string, data: BeequipData) -> ...unknown,
	RetrievePlayerStat: (path: { string }) -> unknown,
	GetBondToLevel: (x: number, y: number, item: string) -> (number?, number?),
	ConstructHiveCellFromEgg: (
		x: number,
		y: number,
		item: string,
		amount: number,
		until_gifted: boolean
	) -> (number?, boolean?, Types.Honeycomb?),
}
