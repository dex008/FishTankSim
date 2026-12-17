shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform float uTime = 0.0;
uniform float uOn = 1.0;
varying vec2 vUv;

void vertex() {
	vUv = UV;
}

void fragment() {
	vec2 p = vUv * 8.0;
	float a = sin(p.x + uTime * 0.9) + sin(p.y * 1.3 - uTime * 1.1) + sin((p.x + p.y) * 0.7 + uTime * 0.6);
	float v = pow(abs(sin(a * 1.2)), 6.0);
	ALBEDO = vec3(0.45, 0.85, 1.0) * v * 0.55 * uOn;
	ALPHA = clamp(v * 0.5 * uOn, 0.0, 1.0);
}
