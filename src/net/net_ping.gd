class_name NetPing
extends Node
## F758: how good each friend's connection is. The host pings every friend every 2 s (a tiny message: works on a
## direct IP game and on Steam alike) and tells everyone the result; the bars over each friend's name show it.

const EVERY := 2.0
const GOOD_MS := 150.0  ## a round trip up to this: 3 green bars
const SLOW_MS := 400.0  ## up to this: 2 yellow bars; slower: 1 red bar
const LOST_S := 5.0  ## no answer for this long: a red cross

var players: Node  ## the dwarves (Main's players_root): their name tags get the bars
var quality := {}  ## peer id -> 0 lost, 1 bad, 2 slow, 3 good (on every computer, sent by the host)
var _rtt := {}  ## peer id -> last round trip in ms (host)
var _heard := {}  ## peer id -> clock of the last answer (host)
var _clock := 0.0
var _next := 0.0


func _process(delta: float) -> void:
	_clock += delta
	if _clock < _next or multiplayer.multiplayer_peer == null or not multiplayer.is_server():
		return
	_next = _clock + EVERY
	var peers := multiplayer.get_peers()
	var q := {}
	for id in peers:
		if not _heard.has(id):
			_heard[id] = _clock  # (just joined: not "lost" yet)
		_ping.rpc_id(id, _clock)
		q[id] = grade(float(_rtt.get(id, 0.0)), _clock - float(_heard[id]))
	for id in _heard.keys():
		if not id in peers:
			_heard.erase(id)
			_rtt.erase(id)
	if not q.is_empty():
		_quality.rpc(q)
	_set_quality(q)


## 0 lost, 1 bad, 2 slow, 3 good.
static func grade(ms: float, silent_s: float) -> int:
	if silent_s > LOST_S:
		return 0
	return 3 if ms <= GOOD_MS else (2 if ms <= SLOW_MS else 1)


## The mark for a grade: [text, colour].
static func look(level: int) -> Array:
	match level:
		3: return ["▂▄▆", Color(0.45, 0.9, 0.4)]
		2: return ["▂▄", Color(1.0, 0.85, 0.3)]
		1: return ["▂", Color(1.0, 0.35, 0.3)]
	return ["✕", Color(1.0, 0.35, 0.3)]


@rpc("authority", "unreliable")
func _ping(t: float) -> void:
	_pong.rpc_id(1, t)


@rpc("any_peer", "unreliable")
func _pong(t: float) -> void:
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	_rtt[id] = maxf(0.0, _clock - t) * 1000.0
	_heard[id] = _clock


@rpc("authority", "unreliable")
func _quality(q: Dictionary) -> void:
	_set_quality(q)


func _set_quality(q: Dictionary) -> void:
	quality = q
	if players == null:
		return
	for d in players.get_children():
		var sig := d.get_node_or_null("Signal") as Label3D
		if sig == null:
			continue
		# Everything goes through the host, so a friend's bars are their link to it; on a friend's computer the
		# host's bars are your own link.
		var id: int = multiplayer.get_unique_id() if d.peer_id == 1 else d.peer_id
		var l := look(int(quality.get(id, 3)))
		sig.text = l[0]
		sig.modulate = l[1]
