shader_type spatial;
render_mode cull_disabled;

// Root-fixed, height-weighted bend for all procedural ribbon plants. The
// holder node only carries position/yaw; deformation is per-vertex so leaves
// at the tip bend much more than the stem base (no rigid whole-clump tilt).
uniform float uTime = 0.0;
uniform float uAmp = 0.06;       // local-space tip travel
uniform float uFreq = 1.0;
uniform float uPhase = 0.0;
uniform float uHeight = 1.0;     // local mesh height
uniform float uFlutter = 0.35;   // secondary per-leaf ripple amount
uniform vec2 uGust = vec2(0.0);  // local-space fish-driven bend (spring/overshoot)
uniform vec3 uTint : source_color = vec3(1.0);

void vertex() {
	float h = clamp(VERTEX.y / max(uHeight, 0.05), 0.0, 1.0);
	float bend = pow(h, 1.8);
	float a = uTime * uFreq + uPhase;
	float primary = sin(a) + 0.32 * sin(a * 1.71 + uPhase * 0.4);
	float secondary = cos(a * 0.83 + uPhase * 0.6) + 0.28 * sin(a * 1.37);
	vec2 disp = uAmp * vec2(primary, secondary * 0.62) + uGust;
	// Individual ribbon edges flutter slightly out of phase with the stem.
	float fl = sin(a * 2.1 + VERTEX.x * 4.0 + VERTEX.z * 3.5) * uAmp * uFlutter * h;
	disp += vec2(fl, -fl * 0.55);
	VERTEX.xz += disp * bend;
	// Bending shortens the curved stem slightly instead of stretching it.
	VERTEX.y -= dot(disp, disp) * bend * 0.22 / max(uHeight, 0.1);
}

void fragment() {
	ALBEDO = COLOR.rgb * uTint;
	ROUGHNESS = 0.72;
	METALLIC = 0.0;
	SPECULAR = 0.30;
}
