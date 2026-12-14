// Ground: painted textures (assets/jogo/lote-1 and lote-2) blended per
// terrain kind with a noise-warped mask, so there are no transition tiles.
// Four grasses mix in large soft patches; dark grass rings forest and rock;
// forest floor lies under the groves; cream flagstone around the Posto,
// trampled mud around the lizard fort, dirt path on the central plaza.
// Drawn on one big Polygon2D in 2D world pixels; the vertex step turns
// them back into map tiles (the inverse of Iso.to_screen). See ADR 0007.
shader_type canvas_item;

// R central path, G forest, B rock, A lizard plaza.
uniform sampler2D terrain : filter_linear, repeat_disable;
// R human plaza, G edge of forest or rock (dark grass).
uniform sampler2D terrain_b : filter_linear, repeat_disable;
uniform sampler2D grass_a : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grass_b : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grass_c : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grass_d : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grass_dark : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D forest_floor : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D human_plaza : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D lizard_plaza : source_color, filter_linear_mipmap, repeat_enable;
uniform float map_size = 96.0;
uniform float tile_w = 128.0;
uniform float tile_h = 64.0;
// Tiles covered by one copy of each texture.
uniform float grass_a_tiles = 5.5;
uniform float grass_b_tiles = 3.5;
uniform float grass_c_tiles = 6.0;
uniform float grass_d_tiles = 7.0;
uniform float grass_dark_tiles = 5.0;
uniform float forest_tiles = 4.0;
uniform float path_tiles = 5.5;
uniform float human_plaza_tiles = 3.0;
uniform float lizard_plaza_tiles = 4.5;
uniform vec3 rock_tint = vec3(0.78, 0.84, 0.86);
uniform vec3 outside = vec3(0.1, 0.2, 0.12);

varying vec2 map_xz;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float band(float v, float edge) {
	return smoothstep(0.5 - edge, 0.5 + edge, v);
}

void vertex() {
	vec2 w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	float a = w.x / (tile_w * 0.5);
	float b = w.y / (tile_h * 0.5);
	map_xz = vec2(a + b, b - a) * 0.5;
}

void fragment() {
	vec2 p = map_xz;
	float n1 = value_noise(p * 0.35);
	float n2 = value_noise(p * 1.3 + 17.0);
	float n3 = value_noise(p * 0.22 + 91.0);
	float n4 = value_noise(p * 0.13 + 33.0);
	// Four grasses in large soft patches, each copy turned or offset
	// differently, so no one texture repeats in a grid.
	vec3 ga = texture(grass_a, p / grass_a_tiles).rgb;
	vec3 gb = texture(grass_b, p.yx / grass_b_tiles + 0.37).rgb;
	vec3 gc = texture(grass_c, vec2(-p.x, p.y) / grass_c_tiles + 0.21).rgb;
	vec3 gd = texture(grass_d, vec2(p.y, -p.x) / grass_d_tiles + 0.63).rgb;
	vec3 color = mix(mix(ga, gb, smoothstep(0.35, 0.65, n1)), mix(gc, gd, smoothstep(0.4, 0.6, n3)), smoothstep(0.3, 0.7, n4));
	// Wobbly edges between terrain kinds.
	vec2 warp = (vec2(n2, value_noise(p * 1.3 + 51.0)) - 0.5) * 0.9;
	vec2 uv = (p + warp) / map_size;
	vec4 kind = texture(terrain, uv);
	vec4 kind_b = texture(terrain_b, uv);
	float edge = 0.08 + n2 * 0.1;
	float forest = band(kind.g, edge);
	float rock = band(kind.b, edge);
	float near = smoothstep(0.1, 0.6, kind_b.g);
	vec3 dark = texture(grass_dark, p.yx / grass_dark_tiles + 0.11).rgb;
	color = mix(color, dark, near * (0.55 + 0.45 * n2));
	color = mix(color, texture(forest_floor, p / forest_tiles).rgb, forest);
	color = mix(color, dark * rock_tint, rock);
	color = mix(color, texture(path, p / path_tiles).rgb, band(kind.r, edge));
	color = mix(color, texture(human_plaza, p / human_plaza_tiles).rgb, band(kind_b.r, edge * 0.6));
	color = mix(color, texture(lizard_plaza, p / lizard_plaza_tiles).rgb, band(kind.a, edge));
	// Outside the map: dark forest.
	vec2 inside = step(vec2(0.0), p) * step(p, vec2(map_size));
	color = mix(outside, color, inside.x * inside.y);
	COLOR = vec4(color, 1.0);
}
