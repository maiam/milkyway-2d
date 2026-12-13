// Soft round contact shadow under units and buildings (cheap on mobile).
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform vec4 color : source_color = vec4(0.08, 0.1, 0.22, 0.38);

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	ALBEDO = color.rgb;
	ALPHA = color.a * smoothstep(1.0, 0.3, d);
}
