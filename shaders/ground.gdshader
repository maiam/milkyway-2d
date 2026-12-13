// Ground: painted grass and path textures (assets/jogo/lote-1) blended per
// terrain kind with a noise-warped mask, so there are no transition tiles.
// The plane is drawn below y = 0 (Iso.GROUND_DROP); `shift` moves the
// texture back so the map lines up with y = 0 on screen. See ADR 0005.
shader_type spatial;
render_mode unshaded, cull_back;

uniform sampler2D terrain : filter_linear, repeat_disable;
uniform sampler2D grass_a : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grass_b : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path : source_color, filter_linear_mipmap, repeat_enable;
uniform float map_size = 96.0;
uniform float shift = 0.0;
// Tiles covered by one copy of each texture.
uniform float grass_a_tiles = 5.5;
uniform float grass_b_tiles = 3.5;
uniform float path_tiles = 5.5;
uniform vec3 forest_tint = vec3(0.56, 0.72, 0.52);
uniform vec3 rock_tint = vec3(0.66, 0.72, 0.68);
uniform vec3 lizard_tint = vec3(0.86, 0.8, 0.62);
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

void vertex() {
	map_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz + vec2(shift);
}

void fragment() {
	vec2 p = map_xz;
	float n1 = value_noise(p * 0.35);
	float n2 = value_noise(p * 1.3 + 17.0);
	// Two grasses mixed in large soft patches break up the repetition.
	vec3 ga = texture(grass_a, p / grass_a_tiles).rgb;
	vec3 gb = texture(grass_b, p.yx / grass_b_tiles + 0.37).rgb;
	vec3 color = mix(ga, gb, smoothstep(0.35, 0.65, n1));
	// Wobbly edges between terrain kinds.
	vec2 warp = (vec2(n2, value_noise(p * 1.3 + 51.0)) - 0.5) * 0.9;
	vec4 kind = texture(terrain, (p + warp) / map_size);
	float edge = 0.08 + n2 * 0.1;
	float forest = smoothstep(0.5 - edge, 0.5 + edge, kind.g);
	float rock = smoothstep(0.5 - edge, 0.5 + edge, kind.b);
	float plaza = smoothstep(0.5 - edge, 0.5 + edge, kind.r);
	float lizard = smoothstep(0.5 - edge, 0.5 + edge, kind.a);
	color = mix(color, color * forest_tint, forest);
	color = mix(color, color * rock_tint, rock);
	vec3 dirt = texture(path, p / path_tiles).rgb;
	color = mix(color, dirt, plaza);
	color = mix(color, dirt * lizard_tint, lizard);
	// Outside the map: dark forest.
	vec2 inside = step(vec2(0.0), p) * step(p, vec2(map_size));
	color = mix(outside, color, inside.x * inside.y);
	ALBEDO = color;
}
