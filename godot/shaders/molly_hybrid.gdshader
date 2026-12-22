shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;

// TankSim B1.5 hybrid molly shader.
// The approved photo-based body/fin meshes bring: photographic scale, gill and
// fin-ray detail (uDetailTex, neutral grayscale) + alpha cutout. This shader
// keeps the B1 recipe-driven pigment system and layers it over that photo
// detail, so colour/pattern remain randomisable without per-fish textures.

uniform sampler2D uDetailTex : source_color, filter_linear_mipmap, repeat_disable;
uniform float uMeshMode = 0.0; // 0 body, 1 fins
uniform float uSwimPhase = 0.0;
uniform float uSwimAmp = 0.0;
uniform float uFinRole = 0.0; // 0 body, 1 tail, 2 dorsal, 3 anal, 4 pelvic, 5 pectoral
uniform vec3 uFinRoot = vec3(0.0, 0.0, -0.25); // root-local fin attachment
uniform float uFinFlex = 1.0; // per-fin-type secondary motion / lag multiplier
uniform float uPectoralKind = 0.0; // 0 normal, 1 longfin, 2 butterfly
uniform float uPectoralScale = 1.0;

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
	// Reference: dalmatian / golden-tiger balloon mollies have irregular
	// black spots in mixed sizes, not a regular dot grid. Warp the cell field
	// and vary each spot's radius; a second finer layer gives small speckles.
	vec3 off = vec3(uSeed * 0.37, uSeed * 0.21, uSeed * 0.53);
	vec3 warp = vec3(
		vnoise(p * 6.1 + vec3(2.0, 0.0, uSeed * 0.2)),
		vnoise(p * 5.7 + vec3(0.0, 4.0, uSeed * 0.3)),
		vnoise(p * 6.5 + vec3(7.0, 1.0, uSeed * 0.1))
	) - 0.5;
	vec3 q = p * 10.5 + off + warp * 0.62;
	vec3 cell = floor(q);
	vec3 f = fract(q);
	vec3 h = hash33(cell + 1.7);
	vec3 center = 0.5 + (h - 0.5) * 0.64;
	vec3 dv = f - center;
	dv.z *= 0.88;
	float rad = clamp(0.13 + 0.34 * cover, 0.14, 0.52) * (0.50 + 0.72 * h.z);
	float wobble = 0.045 * vnoise(p * 34.0 + cell * 2.3);
	float spot = 1.0 - smoothstep(rad - 0.045, rad + 0.045, length(dv) + wobble);
	float density = clamp(cover * 1.55 + 0.08, 0.0, 0.90);
	float coarse = spot * step(1.0 - density, h.x);

	// fine speckles on body and fins (dalmatian / leopard / tiger)
	vec3 q2 = p * 23.0 + off * 1.7 + warp * 0.3;
	vec3 c2 = floor(q2); vec3 f2 = fract(q2);
	vec3 h2 = hash33(c2 + 3.1);
	float srad = (0.16 + 0.18 * cover) * (0.55 + 0.55 * h2.y);
	float speck = 1.0 - smoothstep(srad - 0.05, srad + 0.05, length(f2 - (0.5 + (h2 - 0.5) * 0.55)));
	float fine = speck * step(1.0 - clamp(cover * 0.85, 0.0, 0.42), h2.x);
	return max(coarse, fine * 0.69);
}

// Blue-electric base fish are platinum first; the cyan electric trait adds
// cyan sheen over that base, plus fine brown-black melanin flecks (not a blue
// body). This is a small, sparse speckle field at a much finer scale.
float electric_speckle(vec3 p, float density) {
	vec3 off = vec3(uSeed * 0.17, uSeed * 0.31, uSeed * 0.23);
	vec3 warp = vec3(
		vnoise(p * 13.1 + vec3(1.0, 3.0, 0.0)),
		vnoise(p * 11.7 + vec3(4.0, 0.0, 2.0)),
		vnoise(p * 12.3 + vec3(0.0, 5.0, uSeed * 0.4))
	) - 0.5;
	vec3 q = p * 31.0 + off + warp * 0.45;
	vec3 c = floor(q); vec3 f = fract(q);
	vec3 h = hash33(c + 4.7);
	vec3 center = 0.5 + (h - 0.5) * 0.60;
	float rad = 0.16 + 0.14 * h.z;
	float speck = 1.0 - smoothstep(rad - 0.045, rad + 0.045, length(f - center));
	float keep = step(1.0 - clamp(density, 0.0, 0.65), h.x);
	return speck * keep;
}

float bar_pattern(vec3 p, float cover) {
	float warp = vnoise(p * vec3(2.6, 2.6, 2.6) + vec3(uSeed * 0.3, 1.9, uSeed * 0.7)) * 5.2;
	warp += vnoise(p * 7.5 + vec3(1.0, 4.0, uSeed)) * 0.8;
	float s = sin(p.z * 19.0 + warp + p.y * 1.8);
	float th = mix(0.85, -0.45, clamp(cover, 0.0, 1.0));
	float bar = smoothstep(th, th + 0.16, s);
	float ragged = 0.72 + 0.28 * smoothstep(0.12, 0.72, vnoise(p * 8.0 + vec3(2.0, uSeed, 4.0)));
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
		// Calico has many black dots. When the recipe is a patchy
		// xantho+piebald fish with only moderate melanin, densify the spots
		// without enabling the large high-cover "blot" layer.
		float calico_like = smoothstep(0.15, 0.24, cover) * (1.0 - smoothstep(0.36, 0.44, cover))
			* smoothstep(0.20, 0.36, uPiebaldCover) * smoothstep(0.45, 0.62, uXanthoPatchy);
		float spot_cover = clamp(cover + 0.25 * calico_like, 0.0, 1.0);
		float spots = spot_pattern(p, spot_cover);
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
	float th = 0.83 - 0.66 * clamp(cover, 0.0, 1.0);
	return smoothstep(th - 0.05, th + 0.05, n);
}

float xantho_patch(vec3 p) {
	if (uXanthoPatchy <= 0.001) {
		return 1.0;
	}
	float n = fbm3(p * 3.1 + vec3(7.0, 3.0, uSeed * 0.2));
	float m = smoothstep(0.39, 0.56, n);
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
	// The photo body is two half shells with split normals along the dorsal
	// midline. Those lateral half-normals make a hard lighting crease exactly on
	// top of the back (visible as a bright stripe from above/front). Feather the
	// lateral normal component toward vertical across the top ridge only.
	if (uMeshMode < 0.5) {
		float top_ridge = smoothstep(0.020, 0.060, v_fish_pos.y)
			* (1.0 - smoothstep(0.002, 0.020, abs(v_fish_pos.x)));
		if (top_ridge > 0.0) {
			vec3 ridge_n = normalize(mix(normalize(NORMAL), vec3(0.0, 1.0, 0.0), 0.95 * top_ridge));
			NORMAL = ridge_n;
		}
	}
	// Stage-1 articulated swim: quiet head, progressive spine wave, growing
	// toward the tail. Body + every fin module share this same field, so the
	// attached roots stay continuous. (tail = -Z in Godot)
	float z = v_fish_pos.z;
	float spine = 1.0 - smoothstep(-0.46, 0.22, z);
	float fan = 1.0 - smoothstep(-0.62, -0.24, z);
	float envelope = spine + 0.44 * fan * spine;
	float phase = uSwimPhase - z * 6.0;
	float lateral = sin(phase) * 0.060 * uSwimAmp * envelope;
	float slope = -cos(phase) * 6.0 * 0.060 * uSwimAmp * envelope;
	float secondary_y = 0.0;
	float secondary_z = 0.0;

	// Root-anchored secondary motion for each modular fin role. Every offset
	// is zero at the fin's root and grows toward the free edge (t²), so no
	// visible crack opens at the attachment while long fins trail and flutter.
	if (uFinRole > 0.5) {
		// Phase of the body's travelling wave where this fin is attached.
		// Secondary motion starts in step with that and accumulates extra
		// lag toward the free edge (no phase jump at the root).
		float root_phase = uSwimPhase - uFinRoot.z * 6.0;
		if (uFinRole < 1.5) {
			// Tail fan: extra tip lag/flex beyond the peduncle wave.
			float flex = max(0.35, uFinFlex);
			float back = max(uFinRoot.z - z, 0.0);
			float t = clamp(back / 0.36, 0.0, 1.0);
			float lag = root_phase - 0.20 - t * 1.80 * flex;
			lateral += sin(lag) * 0.043 * uSwimAmp * t * t * flex;
			secondary_y += cos(root_phase - 0.25 - t * 1.25 * flex) * 0.009 * uSwimAmp * t * t * flex;
			secondary_z += sin(root_phase - 0.15 - t * 1.15 * flex) * 0.005 * uSwimAmp * t * t * flex;
			// Per-ray membrane ripple across the fan width (zero at root).
			secondary_z += sin(root_phase - t * 1.05 * flex + v_fish_pos.x * 30.0) * 0.006 * uSwimAmp * t * t * flex;
		} else if (uFinRole < 2.5) {
			// Dorsal: small lateral flag + fore/aft trail, lagging the body.
			float flex = max(0.35, uFinFlex);
			float up = max(v_fish_pos.y - uFinRoot.y, 0.0);
			float t = clamp(up / 0.24, 0.0, 1.0);
			float lag = root_phase - 0.35 - t * 1.10 * flex;
			lateral += sin(lag) * 0.025 * uSwimAmp * t * t * flex;
			secondary_z += cos(lag) * 0.008 * uSwimAmp * t * t * flex;
			secondary_y += sin(lag + 0.4) * 0.004 * uSwimAmp * t * t * flex;
			lateral += sin(lag + v_fish_pos.x * 26.0) * 0.006 * uSwimAmp * t * t * flex;
		} else if (uFinRole < 3.5) {
			// Anal fin / male gonopodium: short trailing flutter.
			float flex = max(0.35, uFinFlex);
			float down = max(uFinRoot.y - v_fish_pos.y, 0.0);
			float t = clamp(down / 0.17, 0.0, 1.0);
			float lag = root_phase - 0.20 - t * 0.90 * flex;
			lateral += sin(lag) * 0.020 * uSwimAmp * t * t * flex;
			secondary_z += cos(lag) * 0.005 * uSwimAmp * t * t * flex;
			secondary_y -= sin(lag + 0.5) * 0.005 * uSwimAmp * t * t * flex;
			lateral += sin(lag + v_fish_pos.x * 32.0) * 0.005 * uSwimAmp * t * t * flex;
		} else if (uFinRole < 4.5) {
			// Pelvic pair: gentlest sculling trail.
			float flex = max(0.35, uFinFlex);
			float down = max(uFinRoot.y - v_fish_pos.y, 0.0);
			float t = clamp(down / 0.14, 0.0, 1.0);
			float lag = root_phase - 0.15 - t * 0.78 * flex;
			lateral += sin(lag) * 0.016 * uSwimAmp * t * t * flex;
			secondary_z -= cos(lag + 0.25) * 0.004 * uSwimAmp * t * t * flex;
			lateral += sin(lag - v_fish_pos.x * 32.0) * 0.004 * uSwimAmp * t * t * flex;
		} else {
			// Pectoral fin: a moving skin sheet over the inpainted flank. The
			// side sign selects the outward normal; sculling lifts the free
			// edge away from the body while the root stays put.
			float side = (v_fish_pos.x >= 0.0) ? 1.0 : -1.0;
			float kind = uPectoralKind;
			float flex = max(0.35, uFinFlex);
			float sy = 1.0;
			float sz = 1.0;
			if (kind > 0.5 && kind < 1.5) {
				// longfin: a longer, trailing paddle
				sy = 1.36;
				sz = 1.46;
			} else if (kind >= 1.5) {
				// butterfly: broad, rounded wing
				sy = 1.20;
				sz = 1.62;
			}
			sy *= uPectoralScale;
			sz *= uPectoralScale;
			float rel_y = v_fish_pos.y - uFinRoot.y;
			float rel_z = v_fish_pos.z - uFinRoot.z;
			float reach = length(vec2(rel_y * 0.9, rel_z * 0.75));
			float t = clamp(reach / 0.29, 0.0, 1.0);
			// Anchor the scull to the travelling body phase under the shoulder;
			// left/right paddles stay in opposing phase (small side offset).
			float scull = sin(root_phase + side * 0.55 + t * 1.25 * flex);
			// 1.2 mm rest offset stops z-fighting with the flank. The flap term
			// only exists while swimming; static previews remain the photo pose.
			lateral += side * (0.0012 + (0.034 + 0.011 * kind) * uSwimAmp * t * t * flex * (0.55 + 0.45 * scull));
			secondary_y += rel_y * (sy - 1.0);
			secondary_z += rel_z * (sz - 1.0);
			secondary_z -= 0.016 * uSwimAmp * t * t * flex * (0.55 + 0.45 * cos(root_phase + side * 0.55 + t * 0.90 * flex));
			secondary_y += 0.016 * uSwimAmp * t * t * flex * cos(root_phase + side * 0.55 + 0.55 * flex);
			secondary_z += sin(root_phase + side * 0.55 + t * 1.60 * flex + rel_y * 20.0) * 0.004 * uSwimAmp * t * t * flex;
		}
	}

	VERTEX.x += lateral;
	VERTEX.y += secondary_y;
	VERTEX.z += secondary_z;
	// Approximate bend-aware normals for the main lateral S-wave. Without this
	// the scales kept lighting as if the body were still straight.
	float nc = inversesqrt(1.0 + slope * slope);
	NORMAL = normalize(vec3(
		NORMAL.x * nc + NORMAL.z * slope * nc,
		NORMAL.y,
		NORMAL.z * nc - NORMAL.x * slope * nc
	));
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	vec4 texel = texture(uDetailTex, UV);
	float detail = dot(texel.rgb, vec3(0.299, 0.587, 0.114));
	// The detail atlas is imported without mipmaps (generate=false). Sampling
	// an explicit LOD 1 is undefined on Android GLES and produced holes in the
	// fish body; use the base-level alpha that exists on every renderer.
	float soft_alpha = texture(uDetailTex, UV).a;
	vec3 p = v_fish_pos;
	bool is_core = uMeshMode > 1.5;
	bool is_body = uMeshMode < 0.5 || is_core;
	if (is_core) {
		// TripoSR safety core: no UV/detail atlas; neutral midtone keeps its
		// recipe-coloured skin close to the photo body when it shows in a seam.
		detail = 0.50;
	} else {
		// Defringe: photo cut-out borders carry bright RGB from the white
		// backdrop even where alpha is only partial. Pull those edge pixels
		// toward the neutral scale midtone so the silhouette does not get a
		// white/cream halo on the dark tank background.
		float edge_soft = 1.0 - smoothstep(0.35, 0.82, soft_alpha);
		detail = mix(detail, 0.52, edge_soft * 0.65);
	}
	// Dorsal-midline highlight: the baked photo ridge plus the split-normal
	// crease is a narrow bright/yellow stripe on dark-backed and xanthic fish
	// seen from above. Feather a slightly wider strip (halo included) more
	// strongly, while keeping the flank scales, pigment pattern and PBR intact.
	float ridge_seam = 0.0;
	if (is_body) {
		ridge_seam = smoothstep(0.020, 0.060, p.y)
			* (1.0 - smoothstep(0.003, 0.018, abs(p.x)));
		// Cap the brightest photo-ridge contrast but keep some scale texture: a
		// full flatten reveals the warm dermis colour and looks like a tan stripe.
		detail = mix(detail, min(detail, 0.40), ridge_seam);
	}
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
	// Reference-led palette: slate wild-type -> pearl silver/platinum;
	// cobalt->electric-cyan iridescence for blue strains.
	float silver_k = smoothstep(0.0, 0.90, clamp(uSilver, 0.0, 1.0) * 1.12);
	vec3 base = mix(vec3(0.30, 0.33, 0.36), vec3(0.96, 0.95, 0.91), silver_k);
	float irid = vnoise(p * 8.5 + vec3(uSeed * 0.4, 1.0, 3.0));
	// Platinum pearls have a faint lavender/cool sheen, not flat white.
	vec3 pearl_tone = mix(vec3(0.97, 0.96, 0.92), vec3(0.83, 0.86, 0.98), 0.35 + 0.25 * irid);
	base = mix(base, pearl_tone, smoothstep(0.35, 0.90, silver_k) * 0.35);
	// Blue electric is platinum-based: uBlue no longer replaces the body.
	// Cyan is layered as a metallic sheen + flecks later in this shader.
	base = mix(base, vec3(0.76, 0.92, 0.98), uBlue * 0.10);
	if (is_body) {
		base *= 1.0 - 0.22 * back;
		base = mix(base, base * 1.13 + 0.03, belly * 0.62);
	}

	// ---- xanthophores (yellow / gold / orange / red) --------------------------
	// lemon -> 24K gold -> sunkist/tangerine -> red/pink from real colour morphs.
	vec3 xcol = mix(vec3(1.0, 0.79, 0.035), vec3(1.0, 0.42, 0.010), smoothstep(0.0, 0.55, uXanthoHue));
	xcol = mix(xcol, vec3(0.95, 0.15, 0.035), smoothstep(0.55, 1.0, uXanthoHue));
	vec3 head_xcol = mix(vec3(1.0, 0.42, 0.010), vec3(0.95, 0.13, 0.025), uHeadHue);
	float head_hue_mix = clamp(head * max(0.0, uHeadBoost - 1.0), 0.0, 1.0);
	xcol = mix(xcol, head_xcol, head_hue_mix);
	float xpatch = xantho_patch(p);
	float xboost = 1.0 + 0.78 * max(0.0, uHeadBoost - 1.0) * head;
	float xm = clamp(uXantho * xpatch * xboost * mix(0.25, 1.0, maturity), 0.0, 1.0);
	base = mix(base, xcol, xm);

	// ---- melanin pattern ------------------------------------------------------
	float gate = smoothstep(0.02, 0.20, maturity);
	float melanin = uMelaninOn * gate * melanin_pattern(p, uMelaninCover);
	base = mix(base, vec3(0.020, 0.023, 0.028), clamp(melanin, 0.0, 1.0));

	// ---- piebald / white leucophore patches (after melanin) -------------------
	float white = piebald_pattern(p, uPiebaldCover) * gate;
	base = mix(base, vec3(0.94, 0.94, 0.91), white * 0.96);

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
	float shade = mix(0.66, 1.20, clamp(detail, 0.0, 1.0));
	if (!is_body) {
		shade = mix(0.70, 1.20, clamp(detail, 0.0, 1.0));
	}
	base *= shade;
	// Iridescent scale glints: cool pearl on silver/platinum, warm gold on
	// xanthic fish, electric cyan on blue strains. Kept subtle on melanic fish.
	float glint = smoothstep(0.52, 0.96, clamp(detail, 0.0, 1.0));
	glint *= 1.0 - 0.95 * ridge_seam;
	float warm = clamp(uXantho + max(0.0, uHeadBoost - 1.0) * 0.35, 0.0, 1.0);
	vec3 glint_tint = mix(vec3(0.68, 0.67, 1.0), vec3(1.0, 0.72, 0.10), warm);
	glint_tint = mix(glint_tint, vec3(0.035, 0.86, 1.0), clamp(uBlue * 1.10, 0.0, 1.0));
	float glint_gain = (0.085 + 0.06 * uSilver) * (1.0 + 0.55 * uBlue);
	base += glint_tint * glint * glint_gain * (1.0 - 0.82 * clamp(uMelaninCover, 0.0, 1.0));
	// Black mollies are not dead-flat black: velvet-dark scales with a faint
	// blue/teal sheen, as in the reference photos.
	float dark = smoothstep(0.72, 0.93, uMelaninCover) * uMelaninOn * gate;
	vec3 dark_sheen = mix(vec3(0.022, 0.034, 0.048), vec3(0.042, 0.078, 0.105), vnoise(p * 5.2 + vec3(1.0, uSeed * 0.2, 4.0)));
	base += dark_sheen * dark * (0.48 + 0.62 * clamp(detail, 0.0, 1.0));
	// Cyan-electric trait: a noticeable metallic cyan sheen over a still-
	// platinum body, with sparse fine brown-black melanin flecks. This follows
	// the tank-builder's domain correction; the blue is not a full-body blue.
	if (uBlue > 0.001) {
		float cyan_field = smoothstep(0.28, 0.70, irid);
		cyan_field *= 0.68 + 0.32 * smoothstep(0.18, 0.78, clamp(detail, 0.0, 1.0));
		base = mix(base, vec3(0.045, 0.58, 0.82), clamp(uBlue * cyan_field * 0.95, 0.0, 0.80));
		base += vec3(0.030, 0.23, 0.32) * uBlue * glint * 1.25;
		float electric_flecks = electric_speckle(p, uBlue * 0.30) * gate;
		base = mix(base, vec3(0.052, 0.031, 0.018), electric_flecks * 0.82);
	}

	if (is_body) {
		// Diffuse highlight on the dorsal ridge: attenuate the ridge albedo a
		// little so the white photographic highlight blends with the scales
		// instead of clipping to a bright stripe under tank lighting.
		base *= mix(1.0, 0.62, ridge_seam);
	}
	if (is_core) {
		// The closed safety core is seen only through thin outer seams. Its
		// pigment should read as neutral shaded skin, not as a bright warm rim:
		// pull it toward grey and slightly down from the recipe's body base.
		float core_lum = dot(base, vec3(0.299, 0.587, 0.114));
		base = mix(vec3(core_lum), base, 0.68) * 0.86;
	}
	ALBEDO = base;
	ALPHA = is_core ? 1.0 : smoothstep(0.18, 0.64, soft_alpha);
	if (!is_core && uFinRole > 2.5 && uFinRole < 4.5) {
		// Anal / pelvic root base: the fin-overlap band must stay opaque across
		// the belly midline, otherwise its atlas UV seam shows background dots.
		float root_alpha = 1.0 - smoothstep(0.035, 0.090, abs(v_fish_pos.y - uFinRoot.y));
		ALPHA = max(ALPHA, root_alpha);
	}
	ROUGHNESS = mix(0.48, 0.86, ridge_seam);
	SPECULAR = mix(0.34, 0.06, ridge_seam);
	METALLIC = clamp(0.03 + 0.15 * uSilver + 0.16 * uBlue, 0.0, 0.50) * (1.0 - 0.50 * ridge_seam);
	CLEARCOAT = 0.10 * (1.0 - 0.80 * ridge_seam);
	CLEARCOAT_ROUGHNESS = 0.22;
	if (is_core) {
		ROUGHNESS = 0.78;
		SPECULAR = 0.10;
		METALLIC *= 0.35;
		CLEARCOAT = 0.0;
	}
}
