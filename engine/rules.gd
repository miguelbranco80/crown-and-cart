extends RefCounted

const BUILDINGS = ["Hall", "Farm", "Tower", "Stable", "Works", "Depot"]
const UNITS = ["Pike", "Bow", "Rider", "Ram", "Cart", "Onager"]
const FIGHTERS = ["Pike", "Bow", "Rider", "Ram", "Onager"]
const DATA = {
	"Castle":
	{
		hp = 1900,
		cost = 0,
		time = 0,
		radius = 2,
		damage = 14,
		reach = 6,
		delay = 1.6,
		info = "Your seat of power. Defend it at all costs."
	},
	"Hall":
	{
		hp = 680,
		cost = 260,
		time = 8,
		radius = 1,
		info = "Trains pikemen and archers. Unlocks towers and stables."
	},
	"Farm": {hp = 420, cost = 130, time = 5, radius = 1, info = "Feeds 10 more units."},
	"Tower":
	{
		hp = 550,
		cost = 210,
		time = 7,
		radius = 0,
		requires = "Hall",
		damage = 21,
		reach = 7,
		delay = 1.35,
		info = "Fires on nearby enemies. Range 7."
	},
	"Stable":
	{
		hp = 620,
		cost = 310,
		time = 10,
		radius = 1,
		requires = "Hall",
		info = "Trains mounted riders. Unlocks siege works."
	},
	"Works":
	{
		hp = 600,
		cost = 370,
		time = 12,
		radius = 1,
		requires = "Stable",
		info = "Builds rams and long-range onagers."
	},
	"Depot":
	{
		hp = 450,
		cost = 180,
		time = 6,
		radius = 1,
		info = "Carts deposit loads here. Extends your building area."
	},
	"Pike":
	{
		hp = 105,
		cost = 80,
		time = 4,
		from = "Hall",
		speed = 2.05,
		damage = 16,
		reach = 1.45,
		delay = 1.1,
		info = "Pikeman. Double damage against riders."
	},
	"Bow":
	{
		hp = 62,
		cost = 105,
		time = 5,
		from = "Hall",
		speed = 2.15,
		damage = 14,
		reach = 5.3,
		delay = 1.35,
		info = "Archer. Strong at range, vulnerable to cavalry."
	},
	"Rider":
	{
		hp = 170,
		cost = 165,
		time = 7,
		from = "Stable",
		speed = 3.8,
		damage = 24,
		reach = 1.45,
		delay = 1.05,
		info = "Mounted knight. Excels at raiding carts and archers."
	},
	"Ram":
	{
		hp = 370,
		cost = 240,
		time = 10,
		from = "Works",
		speed = 1.35,
		damage = 85,
		reach = 1.55,
		delay = 1.7,
		info = "Siege ram. Resists arrows, weak against troops."
	},
	"Onager":
	{
		hp = 176,
		cost = 330,
		time = 14,
		from = "Works",
		speed = 1.19,
		damage = 82,
		reach = 8.3,
		minimum = 2.8,
		splash = 1.47,
		delay = 4.7,
		flight = 1.1,
		info = "Lobs stones over defenses. Keep enemies at least 3 tiles away."
	},
	"Cart":
	{
		hp = 120,
		cost = 140,
		time = 6,
		from = "Castle",
		speed = 2.8,
		info = "Hauls 75 gold per trip. Right-click a mine to assign."
	}
}


# Shared by the fog mask and the opponent. Spotting uses the same rounded
# cell as the minimap, including across a narrow river or ridge.
static func sight_radius(kind):
	if kind in ["Castle", "Onager"]:
		return 11
	if kind in ["Rider", "Tower"]:
		return 9
	return 7


static func sees(observer, position):
	var radius = sight_radius(observer.kind)
	return observer.pos.round().distance_squared_to(position.round()) <= radius * radius
