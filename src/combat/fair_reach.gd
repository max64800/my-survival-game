class_name FairReach
## F789 fair hitboxes (owner, Dec 4: "dwarf +40 cm, enemies -15 cm"): a blow lands by how far its weapon LOOKS like it
## reaches, measured from the real swings (tools/reach_measure.gd writes FairReachTable). Before this both sides hit
## 1-2 m past their weapon. The dwarf's swing now lands up to 40 cm past his blade; an enemy's only when its weapon
## gets within 15 cm of really touching you. Charges, leaps, dives, waves and thrown bolts keep their own rules (they
## really travel to you), and so does every attack the table doesn't know.

const DWARF_EXTRA := 0.40  ## m the dwarf's swing reaches past where his weapon looks to reach
const ENEMY_SHORT := 0.15  ## m an enemy's swing falls short of where its weapon looks to reach
const START_ROOM := 0.25   ## m an enemy starts a fair swing inside where it lands, so standing still still gets you hit
const LEAST := 0.9         ## m: no fair swing lands shorter than this from the creature's middle


## How far (m, centre to the target's skin) the dwarf's swing of weapon `w` lands; -1 = not measured (old rule).
static func dwarf_reach(w: String, heavy: bool) -> float:
	var t: Dictionary = FairReachTable.HEAVY if heavy else FairReachTable.WEAPON
	if not t.has(w):
		return -1.0
	return float(t[w]) + DWARF_EXTRA


## How far a creature's body sticks out toward the dwarf (m): measured, or a guess from its size.
static func body(kind: String, size: float, leader := false) -> float:
	var b := float(FairReachTable.BODY.get(kind, 0.0))
	if b < 0.05:
		return size * 0.4
	return b * (float(Monsters.LEADER.size) if leader else 1.0)


## How far (m, centre to centre, flat) creature `kind`'s attack lands on a dwarf; -1 = not measured (old rule).
static func enemy_reach(kind: String, attack: String, leader := false) -> float:
	var key := kind + "|" + attack
	if not FairReachTable.ATTACK.has(key):
		return -1.0
	var tip := float(FairReachTable.ATTACK[key]) * (float(Monsters.LEADER.size) if leader else 1.0)
	return maxf(LEAST, tip + FairReachTable.DWARF_BODY - ENEMY_SHORT)


## How near (m) the creature must be to start attack `a` (its old `reach`, or less so the fair swing can land).
static func enemy_start(kind: String, a: Dictionary, leader := false) -> float:
	var f := enemy_reach(kind, String(a.get("name", "")), leader)
	var reach := float(a.get("reach", 1.5))
	return reach if f < 0.0 else minf(reach, f - START_ROOM)
