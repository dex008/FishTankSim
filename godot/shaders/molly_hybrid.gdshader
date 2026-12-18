shader_type spatial;
render_mode cull_disabled;

// TankSim B1.5 hybrid molly shader.
// The approved photo-based body/fin meshes bring: photographic scale, gill and
// fin-ray detail (uDetailTex, neutral grayscale) + alpha cutout. This shader
// keeps the B1 recipe-driven pigment system and layers it over that photo
// detail, so colour/pattern remain randomisable without per-fish textures.

uniform sampler2D uDetailTex : source_color, filter_linear_mipmap, repeat_disable;
uniform float uMeshMode = 0.0; // 0 body, 1 fins
uniform float uSwimPhase = 0.0;
uniform float uSwimAmp = 0.0;

// Inverse of the MollyHybridVisual root global transform, supplied as dot rows.
uniform vec3 uRootInvOrigin = vec3(0.0);
uniform vec3 uRootInvRowX = vec3(1.0, 0.0, 0.0);
uniform vec3 uRootInvRowY = vec3(0.0, 1.0, 0.0);
uniform vec3 uRootInvRowZ = vec3(0.0, 0.0, 1.0);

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
	pat *= smoothstep(0.01, 0.10, cover);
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
	// One continuous lateral swim wave across body + fins (tail = -Z in Godot).
	float tailness = smoothstep(0.24, -0.34, v_fish_pos.z);
	VERTEX.x += sin(uSwimPhase + v_fish_pos.z * 6.5) * 0.020 * uSwimAmp * tailness;
	VERTEX.y += cos(uSwimPhase * 0.8 + v_fish_pos.z * 4.0) * 0.004 * uSwimAmp * tailness;
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	vec4 texel = texture(uDetailTex, UV);
	float detail = dot(texel.rgb, vec3(0.299, 0.587, 0.114));
	vec3 p = v_fish_pos;
	bool is_body = uMeshMode < 0.5;
	float belly = 0.0;
	float head = 0.0;
	float back = 0.0;
	if (is_body) {
		head = smoothstep(0.16, 0.38, p.z);
		back = smoothstep(0.00, 0.15, p.y);
		belly = smoothstep(0.00, -0.16, p.y);
	}
	float maturity = clamp(uMaturity, 0.0, 1.0);

	// ---- dermal base: silver / slate with optional blue iridescence ----------
	vec3 base = mix(vec3(0.33, 0.38, 0.38), vec3(0.86, 0.89, 0.88), clamp(uSilver, 0.0, 1.0));
	float irid = vnoise(p * 9.0 + vec3(uSeed * 0.4, 1.0, 3.0));
	base = mix(base, vec3(0.30, 0.61, 0.91), clamp(uBlue * (0.55 + 0.45 * irid), 0.0, 1.0));
	base = mix(base, vec3(0.35, 0.52, 0.78), uBlue * 0.20);
	if (is_body) {
		base *= 1.0 - 0.30 * back;
		base = mix(base, base * 1.14 + 0.025, belly * 0.55);
	}

	// ---- xanthophores (yellow / gold / orange / red) --------------------------
	vec3 xcol = mix(vec3(0.95, 0.83, 0.28), vec3(1.0, 0.58, 0.12), smoothstep(0.0, 0.55, uXanthoHue));
	xcol = mix(xcol, vec3(0.93, 0.28, 0.22), smoothstep(0.55, 1.0, uXanthoHue));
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

	// ---- piebald / white leucophore patches (after melanin) -------------------
	float white = piebald_pattern(p, uPiebaldCover) * gate;
	base = mix(base, vec3(0.93, 0.94, 0.93), white * 0.96);

	// ---- optional somatic mosaic overlay (cosmetic only) ----------------------
	if (uMosaic > 0.001) {
		float mn = fbm3(p * 4.5 + vec3(uMosaicSeed * 0.33, 2.7, uMosaicSeed * 0.57));
		float mth = 0.68 - 0.18 * clamp(uMosaic, 0.0, 1.0);
		float mm = smoothstep(mth, mth + 0.055, mn) * clamp(uMosaic, 0.0, 1.0);
		base = mix(base, vec3(0.015, 0.018, 0.022), mm * 0.80);
	}

	// ---- gravid spot: small dark patch near the vent --------------------------
	if (uGravidSpot > 0.001 && is_body) {
		vec3 g = vec3(0.0, -0.085, -0.105);
		float gd = length((p - g) * vec3(1.0, 1.0, 0.7));
		float gm = smoothstep(0.045, 0.012, gd);
		base = mix(base, vec3(0.05, 0.04, 0.04), gm * uGravidSpot);
	}

	// ---- maturity, saturation and stress --------------------------------------
	base = mix(vec3(0.56, 0.60, 0.59), base, mix(0.35, 1.0, maturity));
	float lum = dot(base, vec3(0.299, 0.587, 0.114));
	base = mix(vec3(lum), base, uSaturation);
	base = mix(base, base * vec3(0.72, 0.88, 0.84), clamp(uStress, 0.0, 1.0));

	// ---- photographic detail layer: scales, gill, mouth, fin rays ------------
	// (linear-space texture sample; strengthens scale contrast over flat B1)
	float shade = mix(0.64, 1.15, clamp(detail, 0.0, 1.0));
	if (!is_body) {
		shade = mix(0.68, 1.16, clamp(detail, 0.0, 1.0));
	}
	base *= shade;

	ALBEDO = base;
	ALPHA = texel.a;
	ALPHA_SCISSOR_THRESHOLD = 0.36;
	ROUGHNESS = 0.48;
	SPECULAR = 0.34;
	METALLIC = clamp(0.03 + 0.15 * uSilver + 0.16 * uBlue, 0.0, 0.50);
	CLEARCOAT = 0.10;
	CLEARCOAT_ROUGHNESS = 0.22;
}
