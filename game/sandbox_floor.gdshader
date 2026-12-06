shader_type spatial;

uniform vec4 surface_color : source_color = vec4(0.19, 0.23, 0.29, 1.0);
uniform vec4 grid_color : source_color = vec4(0.47, 0.59, 0.70, 1.0);
uniform vec4 x_axis_color : source_color = vec4(0.83, 0.39, 0.29, 1.0);
uniform vec4 z_axis_color : source_color = vec4(0.25, 0.65, 0.84, 1.0);
uniform vec4 edge_color : source_color = vec4(0.88, 0.70, 0.38, 1.0);

varying vec2 floor_m;

void vertex() {
	floor_m = VERTEX.xz;
}

float grid_line(vec2 point_m, float cell_m, float half_width_m, vec2 pixel_m) {
	vec2 distance_m = abs(fract(point_m / cell_m + 0.5) - 0.5) * cell_m;
	vec2 line = 1.0 - smoothstep(vec2(half_width_m), vec2(half_width_m) + pixel_m, distance_m);
	return max(line.x, line.y);
}

void fragment() {
	vec2 pixel_m = max(fwidth(floor_m), vec2(0.001));
	vec2 tile = floor(floor_m / 5.0);
	float checker = mod(tile.x + tile.y, 2.0);
	vec3 surface = surface_color.rgb * (0.92 + 0.16 * checker);

	float minor = grid_line(floor_m, 1.0, 0.008, pixel_m);
	minor *= 1.0 - smoothstep(0.08, 0.28, max(pixel_m.x, pixel_m.y));
	float major = grid_line(floor_m, 5.0, 0.022, pixel_m);
	surface = mix(surface, grid_color.rgb, max(minor * 0.38, major * 0.73));

	float x_axis = 1.0 - smoothstep(0.026, 0.026 + pixel_m.y, abs(floor_m.y));
	float z_axis = 1.0 - smoothstep(0.026, 0.026 + pixel_m.x, abs(floor_m.x));
	surface = mix(surface, x_axis_color.rgb, x_axis * 0.75);
	surface = mix(surface, z_axis_color.rgb, z_axis * 0.75);

	float border_distance = abs(max(abs(floor_m.x), abs(floor_m.y)) - 9.7);
	float border = 1.0 - smoothstep(0.024, 0.024 + max(pixel_m.x, pixel_m.y), border_distance);
	ALBEDO = mix(surface, edge_color.rgb, border * 0.8);
	ROUGHNESS = 0.86;
}
