class_name MapPins
## The group's own map markers (F1167, owner Dec 5: "players mark the map themselves like in Valheim"). Right-click
## the map to place one and name it; right-click it again to rename or delete it. Everyone in the group sees every
## marker, on the map and on the compass (owner's choice, Dec 5).
##
## Co-op: a player asks (GameAuthority.ask_pin_*), the host checks it here, writes world_state.pins and sends the
## world state to everyone (_ev_state), so the markers are also saved with the world.
## A marker: {id: int, pos: Vector3, name: String}.

const MAX_PINS := 200
const MAX_NAME := 24
const DEFAULT_NAME := "Marker"
const COLOR := Color(0.16, 0.42, 0.62)  ## ink blue: stands out on the brown parchment and the compass


## Every marker in the world state (a list, oldest first).
static func list(state: Dictionary) -> Array:
	return state.get("pins", [])


## A typed name, tidied: no line breaks, not too long, never empty.
static func clean_name(text: String) -> String:
	var t := text.replace("\n", " ").replace("\t", " ").strip_edges()
	t = t.substr(0, MAX_NAME)
	return t if t != "" else DEFAULT_NAME


## Host: adds a marker; returns its id (-1 = refused: too many markers, or a bad spot).
static func add(state: Dictionary, pos: Vector3, text: String) -> int:
	if not pos.is_finite():
		return -1
	var pins: Array = state.get("pins", [])
	if pins.size() >= MAX_PINS:
		return -1
	var id := int(state.get("pin_next", 1))
	state.pin_next = id + 1
	pins.append({id = id, pos = pos, name = clean_name(text)})
	state.pins = pins
	return id


## Host: removes marker `id`; false if there was none.
static func remove(state: Dictionary, id: int) -> bool:
	var pins: Array = state.get("pins", [])
	for i in pins.size():
		if int(pins[i].id) == id:
			pins.remove_at(i)
			return true
	return false


## Host: renames marker `id`; false if there was none.
static func rename(state: Dictionary, id: int, text: String) -> bool:
	for p: Dictionary in state.get("pins", []):
		if int(p.id) == id:
			p.name = clean_name(text)
			return true
	return false


## A map pin drawn with `ci` (a CanvasItem): a round head on a short point, the point's tip at `tip`.
## `r` = the head's size (px), `a` = see-through-ness.
static func draw_pin(ci: CanvasItem, tip: Vector2, r: float, a: float) -> void:
	var head := tip + Vector2.UP * r * 1.9
	var ink := Color(0.12, 0.07, 0.03, 0.9 * a)
	ci.draw_colored_polygon(PackedVector2Array([tip, head + Vector2(-r * 0.75, r * 0.4), head + Vector2(r * 0.75, r * 0.4)]), ink)
	ci.draw_circle(head, r + 1.5, ink)
	ci.draw_circle(head, r, Color(COLOR, a))
	ci.draw_circle(head + Vector2(-r, -r) * 0.3, r * 0.3, Color(1, 1, 1, 0.55 * a))  # (a little shine)
