// Ground: vertex-painted colors with soft painterly noise.
shader_type spatial;
render_mode unshaded, cull_back;

uniform float noise_strength = 0.12;

varying vec2 world_xz;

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
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec3 base = pow(COLOR.rgb, vec3(2.2));
	float n = value_noise(world_xz * 0.55) * 0.6 + value_noise(world_xz * 2.1) * 0.4;
	base *= 1.0 + (n - 0.5) * 2.0 * noise_strength;
	ALBEDO = base;
}
