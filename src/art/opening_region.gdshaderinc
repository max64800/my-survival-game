// World-space falloff shared by moving characters and the excavated rock.
// No active world (e.g. the outfit viewer) leaves the source materials alone.
global uniform vec3 cavern_origin;
global uniform vec3 cavern_extent;

float cavern_weight(vec3 position_world) {
	if (cavern_extent.x <= 0.0) return 0.0;
	vec3 room = (position_world - cavern_origin) / cavern_extent;
	return 1.0 - smoothstep(0.84, 1.12, max(length(room.xz), abs(room.y)));
}
