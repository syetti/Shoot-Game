shader_type canvas_item;


uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;

uniform float intensity : hint_range(0.0, 1.0) = 1.0;      // blend between normal and impact frame
uniform bool invert = false;                                // flip black/white (alternate this for flicker)

uniform float threshold : hint_range(0.0, 1.0) = 0.45;      // luminance cutoff
uniform float softness : hint_range(0.0, 0.3) = 0.02;       // 0 = hard pixel edge

uniform float edge_strength : hint_range(0.0, 1.0) = 0.7;   // how strongly outlines flip the tone
uniform float edge_width : hint_range(0.5, 5.0) = 1.5;      // outline thickness in pixels
uniform float edge_sensitivity : hint_range(0.5, 10.0) = 4.0;

uniform vec4 light_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 dark_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);

uniform vec2 focus_point = vec2(0.5, 0.5);                  // hit position in screen UV (0..1)
uniform float speed_lines : hint_range(0.0, 1.0) = 0.35;    // fraction of radial wedges drawn
uniform float line_count : hint_range(8.0, 200.0) = 90.0;
uniform float line_inner_radius : hint_range(0.0, 1.0) = 0.15;
uniform float line_seed = 0.0;                              // change per hit for a different pattern

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

float hash(float n) {
	return fract(sin(n * 127.1 + line_seed * 311.7) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE * edge_width;

	vec3 src = texture(screen_tex, uv).rgb;
	float l = luma(src);

	// Sobel edge detection on luminance
	float tl = luma(texture(screen_tex, uv + vec2(-px.x, -px.y)).rgb);
	float t  = luma(texture(screen_tex, uv + vec2( 0.0,  -px.y)).rgb);
	float tr = luma(texture(screen_tex, uv + vec2( px.x, -px.y)).rgb);
	float le = luma(texture(screen_tex, uv + vec2(-px.x,  0.0)).rgb);
	float ri = luma(texture(screen_tex, uv + vec2( px.x,  0.0)).rgb);
	float bl = luma(texture(screen_tex, uv + vec2(-px.x,  px.y)).rgb);
	float b  = luma(texture(screen_tex, uv + vec2( 0.0,   px.y)).rgb);
	float br = luma(texture(screen_tex, uv + vec2( px.x,  px.y)).rgb);

	float gx = -tl - 2.0 * le - bl + tr + 2.0 * ri + br;
	float gy = -tl - 2.0 * t - tr + bl + 2.0 * b + br;
	float edge = clamp(length(vec2(gx, gy)) * edge_sensitivity, 0.0, 1.0);

	// Threshold to 1-bit-ish tone
	float m = smoothstep(threshold - softness, threshold + softness, l);

	// Outlines flip the tone so they read on both light and dark areas
	m = mix(m, 1.0 - m, edge * edge_strength);

	// Radial speed lines around the hit point (aspect-corrected)
	vec2 d = uv - focus_point;
	d.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float angle = atan(d.y, d.x);
	float wedge = floor((angle / TAU + 0.5) * line_count);
	float on = step(1.0 - speed_lines, hash(wedge));
	float falloff = smoothstep(line_inner_radius, line_inner_radius + 0.15, length(d));
	m = mix(m, 1.0 - m, on * falloff);

	if (invert) {
		m = 1.0 - m;
	}

	vec3 col = mix(dark_color.rgb, light_color.rgb, m);
	COLOR = vec4(mix(src, col, intensity), 1.0);
}