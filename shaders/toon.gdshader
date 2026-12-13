// Stylized "vinyl toy" shading: soft two-tone light band, cool shadows,
// hand-painted vertical gradient per mesh and a faint rim light.
// Lighting is computed here (unshaded) so it looks the same on every
// renderer and stays cheap on WebGL 2.
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque;

uniform vec3 sun_direction = vec3(-0.55, 0.85, -0.05);
uniform vec3 shadow_tint : source_color = vec3(0.62, 0.64, 0.92);
uniform float gradient_strength = 0.24;
uniform float gradient_height = 1.6;
uniform float rim_strength = 0.16;

varying float v_height;

void vertex() {
	v_height = VERTEX.y;
}

void fragment() {
	vec3 n_world = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float ndl = dot(n_world, normalize(sun_direction));
	float light = smoothstep(-0.25, 0.4, ndl);
	// Vertex colors are authored in sRGB. MultiMesh instance colors (tints)
	// are already multiplied into COLOR by the engine.
	vec3 base = pow(COLOR.rgb, vec3(2.2));
	float g = clamp(v_height / gradient_height, 0.0, 1.0);
	base *= mix(1.0 - gradient_strength, 1.0 + gradient_strength * 0.4, g);
	vec3 col = mix(base * shadow_tint * 0.72, base * 1.08, light);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	col += rim * rim_strength * mix(0.4, 1.0, light);
	ALBEDO = col;
}
