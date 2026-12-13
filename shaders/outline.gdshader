// Inverted-hull outline: draws the back faces pushed out along the normal.
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque;

uniform vec4 outline_color : source_color = vec4(0.16, 0.1, 0.17, 1.0);
uniform float thickness = 0.035;

void vertex() {
	VERTEX += normalize(NORMAL) * thickness;
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
