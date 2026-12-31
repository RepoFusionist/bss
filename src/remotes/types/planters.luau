const Types = require("@s/types")

export type Planter = {
	read ActorID: number,
	read Type: Types.PlanterTypeName,
	read Pos: Vector3,
	read GrowthPercent: number,
	read Field: string?,
	read FieldDeg: number?,
	read Smoking: boolean?,
	read Puffshroom: boolean?,
	read BulbPart: BasePart?,
	read Active: boolean?,
	Collected: boolean?,
}
