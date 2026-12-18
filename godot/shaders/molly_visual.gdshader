shader_type spatial;
render_mode cull_disabled;

// TankSim v0.3 molly base shader (B1 prototype).
// One shader is used for the Body (uMeshMode = 0) and for all Fin* meshes
// (uMeshMode = 1). Mesh COLOR.rgb carries masks:
//   Body: R = belly, G = head, B = back
//   Fin : R = root->tip, G = ray mask, B = tip fan mask
// Pattern coordinates are computed in the MollyVisual root's local space using
// the inverse-root uniforms supplied by molly_visual.gd, so spots/bars continue
// from the body onto the fins.

uniform float uMeshMode = 0.0;
uniform float uSwimPhase = 0.0;
uniform float uSwimAmp = 0.0;

// Inverse of the MollyVisual root global transform, supplied as dot-product
// rows: local = (dot(world, rowX) + origin.x, ...). Avoids mat4 parameter APIs.
uniform vec3 uRootInvOrigin = vec3(0.0);
uniform vec3 uRootInvRowX = vec3(1.0, 0.0, 0.0);
uniform vec3 uRootInvRowY = vec3(0.0, 1.0, 0.0);
uniform vec3 uRootInvRowZ = vec3(0.0, 0.0, 1.0);

// Appearance recipe.
uniform float uSilver = 0.65;
uniform float uMelaninOn = 1.0;
uniform float uMelaninCover = 0.0;
uniform float uPatternMode = 0.0; // 0 spots, 1 bars, 2 streaks
uniform float uPiebaldCover = 0.0;
uniform float uXantho = 0.0;
uniform float uXanthoPatchy = 0.0;
uniform float uXanthoHue = 0.0;
uniform float uBlue = 0.0;
uniform float uHeadBoost = 1.0;
uniform float uHeadHue = 0.0;
uniform float uMosaic = 0.0;
uniform float uMosaicSeed = 1.0;
uniform float uMaturity = 1.0;
uniform float uSaturation = 1.0;
uniform float uGravidSpot = 0.0;
uniform float uStress = 0.0;
uniform float uSeed = 1.0;

varying vec3 v_fish_pos;
varying vec4 v_mask;

float hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec3 hash33(vec3 p3) {
	p3 = fract(p3 * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yxz + 33.33);
	return fract((p3.xxy + p3.yxx) * p3.zyx);
}

float vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = hash13(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash13(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash13(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash13(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash13(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash13(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash13(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash13(i + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, f.x);
	float nx10 = mix(n010, n110, f.x);
	float nx01 = mix(n001, n101, f.x);
	float nx11 = mix(n011, n111, f.x);
	float nxy0 = mix(nx00, nx10, f.y);
	float nxy1 = mix(nx01, nx11, f.y);
	return mix(nxy0, nxy1, f.z);
}

float fbm3(vec3 p) {
	return 0.55 * vnoise(p) + 0.30 * vnoise(p * 2.03 + 1.7) + 0.15 * vnoise(p * 4.07 + 3.1);
}

float spot_pattern(vec3 p, float cover) {
	vec3 q = p * 12.0 + vec3(uSeed * 0.37, uSeed * 0.21, uSeed * 0.53);
	vec3 cell = floor(q);
	vec3 f = fract(q);
	vec3 h = hash33(cell + 1.7);
	vec3 center = 0.5 + (h - 0.5) * 0.55;
	float d = length(f - center);
	float rad = clamp(0.18 + 0.30 * cover, 0.18, 0.50) * (0.65 + 0.55 * h.y);
	float spot = smoothstep(rad + 0.035, rad - 0.035, d);
	float keep = step(1.0 - clamp(cover * 1.8 + 0.10, 0.0, 1.0), h.x);
	return spot * keep;
}

float bar_pattern(vec3 p, float cover) {
	float warp = vnoise(p * vec3(2.6, 2.6, 2.6) + vec3(uSeed * 0.3, 1.9, uSeed * 0.7)) * 4.5;
	float s = sin(p.z * 24.0 + warp + p.y * 1.5);
	float th = mix(0.85, -0.45, clamp(cover, 0.0, 1.0));
	float bar = smoothstep(th, th + 0.16, s);
	float ragged = 0.82 + 0.18 * smoothstep(0.15, 0.75, vnoise(p * 8.0 + vec3(2.0, uSeed, 4.0)));
	return bar * ragged;
}

float streak_pattern(vec3 p, float cover) {
	float n = vnoise(p * vec3(4.0, 10.0, 2.2) + vec3(uSeed * 0.4, 2.0, 1.0));
	float s = smoothstep(0.50 - 0.25 * cover, 0.64 - 0.25 * cover, n);
	return s;
}

float melanin_pattern(vec3 p, float cover) {
	float full = smoothstep(0.86, 0.93, cover);
	float pat = 0.0;
	if (uPatternMode < 0.5) {
		float spots = spot_pattern(p, cover);
		float blot = 0.0;
		if (cover > 0.40) {
			float bn = fbm3(p * 3.0 + vec3(uSeed * 0.2, 3.0, uSeed * 0.4));
			float th = 0.58 - 0.25 * cover;
			blot = smoothstep(th, th + 0.10, bn) * smoothstep(0.40, 0.55, cover);
		}
		pat = max(spots, blot);
	} else if (uPatternMode < 1.5) {
		pat = bar_pattern(p, cover);
	} else {
		pat = streak_pattern(p, cover);
	}
	float density = smoothstep(0.01, 0.10, cover);
	pat *= density;
	return clamp(max(pat, full), 0.0, 1.0);
}

float piebald_pattern(vec3 p, float cover) {
	if (cover <= 0.001) {
		return 0.0;
	}
	float n = fbm3(p * 2.7 + vec3(uSeed * 0.45, 5.0, uSeed * 0.15));
	float th = 0.82 - 0.62 * clamp(cover, 0.0, 1.0);
	return smoothstep(th - 0.05, th + 0.05, n);
}

float xantho_patch(vec3 p) {
	if (uXanthoPatchy <= 0.001) {
		return 1.0;
	}
	float n = fbm3(p * 3.1 + vec3(7.0, 3.0, uSeed * 0.2));
	float m = smoothstep(0.42, 0.60, n);
	return mix(1.0, m, uXanthoPatchy);
}

void vertex() {
	vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
	vec3 wp = world.xyz;
	v_fish_pos = vec3(
		dot(wp, uRootInvRowX) + uRootInvOrigin.x,
		dot(wp, uRootInvRowY) + uRootInvOrigin.y,
		dot(wp, uRootInvRowZ) + uRootInvOrigin.z
	);
	v_mask = COLOR;

	if (uMeshMode < 0.5) {
		// Body: lateral swim wave travelling head -> tail. Head is +Z.
		float tailness = smoothstep(0.38, -0.35, VERTEX.z);
		VERTEX.x += sin(uSwimPhase + VERTEX.z * 6.5) * 0.018 * uSwimAmp * tailness;
		VERTEX.y += cos(uSwimPhase * 0.8 + VERTEX.z * 4.0) * 0.004 * uSwimAmp * tailness;
	} else {
		// Fins: root->tip weight drives a soft flutter; fins are separate nodes.
		float r = COLOR.r;
		float ph = uSwimPhase - 1.8 - r * 2.4;
		VERTEX.x += sin(ph) * 0.028 * uSwimAmp * r;
		VERTEX.y += cos(ph * 0.7 + 0.4) * 0.008 * uSwimAmp * r;
		VERTEX.z += sin(ph * 0.5 + 1.1) * 0.010 * uSwimAmp * r * COLOR.g;
	}
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	vec3 p = v_fish_pos;
	float belly = 0.0;
	float head = 0.0;
	float back = 0.0;
	if (uMeshMode < 0.5) {
		belly = v_mask.r;
		head = v_mask.g;
		back = v_mask.b;
	}
	float maturity = clamp(uMaturity, 0.0, 1.0);

	// ---- dermal base: silver / slate with optional blue iridescence ----------
	vec3 base = mix(vec3(0.33, 0.38, 0.38), vec3(0.86, 0.89, 0.88), clamp(uSilver, 0.0, 1.0));
	float irid = vnoise(p * 9.0 + vec3(uSeed * 0.4, 1.0, 3.0));
	base = mix(base, vec3(0.30, 0.61, 0.91), clamp(uBlue * (0.55 + 0.45 * irid), 0.0, 1.0));
	base = mix(base, vec3(0.35, 0.52, 0.78), uBlue * 0.20);

	// countershading masks (body only; fins get a faint equivalent)
	if (uMeshMode < 0.5) {
		base *= 1.0 - 0.32 * back;
		base = mix(base, base * 1.14 + 0.025, belly * 0.55);
	} else {
		base *= 0.97 + 0.08 * v_mask.g;
	}

	// ---- xanthophores (yellow / gold / orange / red) --------------------------
	vec3 xcol = mix(vec3(0.95, 0.83, 0.28), vec3(1.0, 0.58, 0.12), smoothstep(0.0, 0.55, uXanthoHue));
	xcol = mix(xcol, vec3(0.93, 0.28, 0.22), smoothstep(0.55, 1.0, uXanthoHue));
	// Head xanthophores can shift hue independently (lemonhead / orange head).
	vec3 head_xcol = mix(vec3(1.0, 0.58, 0.12), vec3(0.93, 0.28, 0.22), uHeadHue);
	float head_hue_mix = clamp(head * max(0.0, uHeadBoost - 1.0), 0.0, 1.0);
	xcol = mix(xcol, head_xcol, head_hue_mix);
	float xpatch = xantho_patch(p);
	float xboost = 1.0 + 0.55 * max(0.0, uHeadBoost - 1.0) * head;
	float xm = clamp(uXantho * xpatch * xboost * mix(0.25, 1.0, maturity), 0.0, 1.0);
	base = mix(base, xcol, xm);

	// ---- melanin pattern ------------------------------------------------------
	float gate = smoothstep(0.02, 0.20, maturity);
	float melanin = uMelaninOn * gate * melanin_pattern(p, uMelaninCover);
	base = mix(base, vec3(0.012, 0.014, 0.016), clamp(melanin, 0.0, 1.0));

	// ---- piebald / white leucophore patches (overlay after melanin) -----------
	float white = piebald_pattern(p, uPiebaldCover) * gate;
	base = mix(base, vec3(0.93, 0.94, 0.93), white * 0.96);

	// ---- optional somatic mosaic overlay (cosmetic; no germline meaning) -----
	if (uMosaic > 0.001) {
		float mn = fbm3(p * 4.5 + vec3(uMosaicSeed * 0.33, 2.7, uMosaicSeed * 0.57));
		float mth = 0.68 - 0.18 * clamp(uMosaic, 0.0, 1.0);
		float mm = smoothstep(mth, mth + 0.055, mn) * clamp(uMosaic, 0.0, 1.0);
		base = mix(base, vec3(0.015, 0.018, 0.022), mm * 0.80);
	}

	// ---- skin detail: scale grid, gill cover, mouth, eye socket --------------
	if (uMeshMode < 0.5) {
		// Fish-local scale grid (overlapping rows); fades over the operculum.
		float su = p.z * 34.0;
		float sv = p.y * 28.0;
		su += 0.5 * floor(sv);
		vec2 sf = abs(fract(vec2(su, sv)) - 0.5);
		float scale_edge = smoothstep(0.40, 0.49, max(sf.x, sf.y));
		float scale_mask = (1.0 - 0.80 * head) * smoothstep(-0.22, 0.18, p.z);
		base *= 1.0 - 0.075 * scale_edge * scale_mask;
		base *= mix(0.992, 1.008, (1.0 - scale_edge) * vnoise(p * 7.0 + vec3(1.3, 2.1, 4.0)));
		// Gill cover arc behind the eye.
		float gill_z = 0.255 + 0.020 * pow(clamp(p.y / 0.16, -1.0, 1.0), 2.0);
		float gill = 1.0 - smoothstep(0.003, 0.010, abs(p.z - gill_z));
		gill *= smoothstep(-0.15, -0.09, p.y) * (1.0 - smoothstep(0.085, 0.15, p.y));
		base *= 1.0 - 0.17 * gill;
		// Small terminal mouth line near the snout.
		float mouth = exp(-pow((p.y + 0.012) / 0.007, 2.0));
		mouth *= smoothstep(0.445, 0.470, p.z) * (1.0 - smoothstep(0.485, 0.498, p.z));
		base *= 1.0 - 0.42 * mouth;
		// Darker orbit around the eye anchor.
		float orbit = length(vec2(p.z - 0.33, p.y - 0.05));
		float socket = smoothstep(0.026, 0.038, orbit) * (1.0 - smoothstep(0.048, 0.060, orbit));
		base *= 1.0 - 0.16 * socket;
	}

	// ---- fin detail: ray contrast + darker root + lighter tip ---------------
	if (uMeshMode > 0.5) {
		base *= mix(1.06, 0.84, v_mask.g);
		base *= mix(0.90, 1.04, v_mask.r);
		base = mix(base, base + vec3(0.035, 0.035, 0.032), v_mask.b * 0.35);
	}

	// ---- gravid spot: small dark patch near the vent --------------------------
	if (uGravidSpot > 0.001 && uMeshMode < 0.5) {
		vec3 g = vec3(0.0, -0.105, -0.125);
		float gd = length((p - g) * vec3(1.0, 1.0, 0.7));
		float gm = smoothstep(0.045, 0.012, gd);
		base = mix(base, vec3(0.05, 0.04, 0.04), gm * uGravidSpot);
	}

	// ---- stage maturity, saturation and stress --------------------------------
	base = mix(vec3(0.56, 0.60, 0.59), base, mix(0.35, 1.0, maturity));
	float lum = dot(base, vec3(0.299, 0.587, 0.114));
	base = mix(vec3(lum), base, uSaturation);
	base = mix(base, base * vec3(0.72, 0.88, 0.84), clamp(uStress, 0.0, 1.0));

	ALBEDO = base;
	ROUGHNESS = 0.42;
	SPECULAR = 0.55;
	METALLIC = clamp(0.08 + 0.22 * uSilver + 0.18 * uBlue, 0.0, 0.65);
	CLEARCOAT = 0.24;
	CLEARCOAT_ROUGHNESS = 0.16;
}
