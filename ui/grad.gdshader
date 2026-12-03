shader_type canvas_item;
uniform float y0 = 0.0;
uniform float y1 = 100.0;
uniform vec4 c0 : source_color = vec4(1.0);
uniform vec4 c1 : source_color = vec4(1.0);
uniform vec4 c2 : source_color = vec4(1.0);
uniform vec4 c3 : source_color = vec4(1.0);
uniform vec4 stops = vec4(0.0, 0.35, 0.65, 1.0);
varying float vy;
void vertex() { vy = VERTEX.y; }
void fragment() {
	float t = clamp((vy - y0) / max(y1 - y0, 0.001), 0.0, 1.0);
	vec4 col;
	if (t < stops.y) col = mix(c0, c1, clamp((t - stops.x) / max(stops.y - stops.x, 0.001), 0.0, 1.0));
	else if (t < stops.z) col = mix(c1, c2, (t - stops.y) / max(stops.z - stops.y, 0.001));
	else col = mix(c2, c3, clamp((t - stops.z) / max(stops.w - stops.z, 0.001), 0.0, 1.0));
	COLOR = vec4(col.rgb, COLOR.a);
}
