// Painted sprite on a camera-facing quad (scripts/sprites.gd, ADR 0005).
// Alpha scissor keeps sprites in the opaque pass, so the depth buffer sorts
// them by their foot point. Instance color tints each tree or rock a little.
shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D sprite : source_color, filter_linear_mipmap, repeat_disable;
uniform float alpha_cut = 0.5;
// Only multimesh instances carry a color; single sprites use white.
uniform bool tinted = false;

void fragment() {
	vec4 tex = texture(sprite, UV);
	ALBEDO = tinted ? tex.rgb * COLOR.rgb : tex.rgb;
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
}
