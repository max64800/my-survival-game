class_name DwarfTired
extends DwarfWeight
## F1300 (owner, Dec 8: "it just says exhausted"): an exhausted dwarf SHOWS it. He hunches forward (back bent, head
## down, shoulders sagging) and pants: quick, short breaths that lift the chest and shoulders.
## Runs after the animation and the dwarf shaping (DwarfProportions), like DwarfWeight, whose helpers it reuses
## (_begin/_turn/_squash and the forward/side signs worked out from the rest pose). It only touches the spine and
## collar bones, and does nothing while `amount` is 0.

## How far each spine bone bends forward at full tiredness (degrees, belly to chest).
const HUNCH_DEG := [9.0, 7.0, 5.0]
## The shoulders sag this much (degrees) and lift by PANT_SHRUG on each breath in.
const SAG_DEG := 7.0
const PANT_SHRUG := 3.5
## Panting: PANT_PER_SEC short breaths a second; each one swells the chest by PANT_SWELL.
const PANT_PER_SEC := 2.2
const PANT_SWELL := 0.03

var tired := false  ## set by DwarfRig every frame
var amount := 0.0   ## 0 = fresh, 1 = fully hunched (eases in and out)


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or delta <= 0.0:
		return
	delta = minf(delta, 0.05)
	amount = move_toward(amount, 1.0 if tired else 0.0, delta * (2.5 if tired else 1.5))
	for b in _spine:
		_begin(sk, b)
	for b in _clav:
		_begin(sk, b)
	if amount <= 0.0:
		return
	_t += delta
	var k := smoothstep(0.0, 1.0, amount)
	var pant := maxf(0.0, sin(_t * TAU * PANT_PER_SEC))  # (a quick breath in, then a pause)
	for i in _spine.size():
		_turn(sk, _spine[i], _side, _lean_sign * deg_to_rad(HUNCH_DEG[i] * k - (1.5 * pant * k if i == 2 else 0.0)))
	_squash(sk, _spine[2], -PANT_SWELL * pant * k)
	for c in _clav:
		_turn(sk, c, _fwd, _clav_sign[c] * deg_to_rad((SAG_DEG - PANT_SHRUG * pant) * k))
