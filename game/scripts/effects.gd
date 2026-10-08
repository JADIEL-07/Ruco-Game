class_name Effects
extends RefCounted
## Ventajas y desventajas del modo English Challenge. Cada ronda (hasta el siguiente gol) un jugador recibe
## UNA: ventaja si acierta la pregunta, desventaja si falla o no responde.

# id -> nombre mostrado
const NAMES := {
	"x2": "GOAL x2", "x3": "GOAL x3", "speed": "SPEED UP", "jump": "HIGH JUMP", "kick": "POWER KICK",
	"big": "GIANT HEAD", "ice": "FREEZE RIVAL", "smallgoal": "SMALL GOAL",
	"small": "TINY HEAD", "slow": "SLOW", "biggoal": "BIG GOAL", "floaty": "FLOATY JUMP",
	"weak": "WEAK KICK", "lowjump": "LOW JUMP",
}

# Los repetidos suben la probabilidad (x3 es raro)
const BUFFS := ["x2", "x2", "x3", "speed", "speed", "jump", "kick", "kick", "big", "ice", "smallgoal"]
const DEBUFFS := ["small", "slow", "slow", "biggoal", "biggoal", "floaty", "weak", "weak", "lowjump"]

const GOOD_COLOR := Color("34D399")
const BAD_COLOR := Color("F87171")


static func pick(good: bool) -> String:
	var pool: Array = BUFFS if good else DEBUFFS
	return pool[randi() % pool.size()]
