shader_type spatial;
render_mode unshaded;

uniform sampler2D lcd_tex : source_color, filter_nearest;
uniform float glitch_amount : hint_range(0.0, 1.0) = 0.0;
uniform float grid_strength : hint_range(0.0, 0.5) = 0.08;

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

void fragment() {
	vec2 uv = UV;
	if (glitch_amount > 0.001) {
		float band = floor(uv.y * 28.0);
		float n = hash11(band + floor(TIME * 24.0));
		float shift = (n - 0.5) * 0.14 * glitch_amount;
		uv.x = clamp(uv.x + shift, 0.0, 1.0);
	}

	vec3 col = texture(lcd_tex, uv).rgb;

	// Subtle LCD pixel-grid lines
	float gx = abs(sin(uv.x * 160.0 * 3.14159));
	float gy = abs(sin(uv.y * 48.0 * 3.14159));
	float grid = mix(1.0, 0.88, (1.0 - gx * gy) * grid_strength * 4.0);
	col *= grid;

	// Inner bezel glass vignette shadow
	float edge_x = smoothstep(0.0, 0.04, UV.x) * smoothstep(1.0, 0.96, UV.x);
	float edge_y = smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.92, UV.y);
	col *= mix(0.76, 1.0, edge_x * edge_y);

	// Brief electrical flicker during glitch
	if (glitch_amount > 0.001) {
		float flick = 0.85 + 0.15 * sin(TIME * 55.0);
		col *= flick;
	}

	ALBEDO = col;
}
