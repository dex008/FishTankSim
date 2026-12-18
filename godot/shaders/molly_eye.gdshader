shader_type spatial;
render_mode cull_disabled;

// TankSim v0.3 molly eye shader (B1 prototype).
// Eye meshes are spheres whose local +/-X axis points outward (the right eye
// uses +X, the left eye -X). uForward tells the shader which side is the iris.

uniform vec4 uIrisColor : source_color = vec4(0.06, 0.06, 0.07, 1.0);
uniform vec3 uForward = vec3(1.0, 0.0, 0.0);
uniform float uPupilAngle = 0.34;
uniform float uIrisAngle = 1.02;
uniform float uFacetStrength = 0.10;

varying vec3 v_eye;

void vertex() {
	v_eye = VERTEX;
}

void fragment() {
	vec3 n = normalize(v_eye);
	vec3 fwd = normalize(uForward);
	float ang = acos(clamp(dot(n, fwd), -1.0, 1.0));

	float iris = 1.0 - smoothstep(uIrisAngle - 0.12, uIrisAngle, ang);
	float pupil = 1.0 - smoothstep(uPupilAngle - 0.05, uPupilAngle, ang);

	vec3 iris_col = uIrisColor.rgb;
	// Iridescent diamond facets for the blue-eye look; subtle on other eyes.
	float facet = 0.5 + 0.5 * sin(n.y * 41.0 + n.z * 31.0 + n.x * 17.0);
	float facet2 = 0.5 + 0.5 * sin(n.y * 23.0 - n.z * 37.0 + 1.7);
	iris_col *= 1.0 + uFacetStrength * ((facet * facet2) * 2.0 - 0.6);

	// Dark limbal ring around the iris.
	float limbal = smoothstep(uIrisAngle - 0.30, uIrisAngle - 0.04, ang);
	iris_col *= 1.0 - 0.35 * limbal;

	vec3 outer = vec3(0.022, 0.025, 0.030);
	vec3 col = mix(outer, iris_col, iris);
	col = mix(col, vec3(0.004, 0.004, 0.006), pupil);

	// Soft painted highlight on the upper outer quadrant of the eye.
	vec3 hl_dir = normalize(fwd + vec3(0.0, 0.38, 0.16));
	float spec = pow(max(dot(n, hl_dir), 0.0), 55.0);

	ALBEDO = col;
	EMISSION = col * 0.035 + vec3(spec * 0.55);
	ROUGHNESS = 0.08;
	SPECULAR = 0.85;
	CLEARCOAT = 0.4;
	CLEARCOAT_ROUGHNESS = 0.06;
}
