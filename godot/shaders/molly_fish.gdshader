shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float uSwimPhase = 0.0;
uniform float uSwimAmp = 0.5;
uniform float uLen = 1.0;
uniform float uStress = 0.0;

void vertex() {
	// COLOR.rgb carries baked fin weights (R=tail, G=dorsal, B=anal/pelvic)
	vec3 v = VERTEX;
	vec4 fin = COLOR;
	float along = clamp(v.z / uLen, -0.55, 0.55);
	float bodyW = (1.0 - smoothstep(-0.35, 0.42, along)) * 0.60;
	float tailW = smoothstep(0.06, 0.50, -along) * 0.75;
	float swimW = bodyW + tailW;
	// body wave travels head -> tail (tail lags the head)
	float ph = uSwimPhase + along * 5.2;
	v.x += sin(ph) * 0.070 * uSwimAmp * swimW;
	v.y += cos(ph * 0.8 + 0.4) * 0.012 * uSwimAmp * swimW;
	v.x += sin(ph * 0.5 + 0.8) * 0.016 * uSwimAmp * smoothstep(-0.05, 0.45, -along);

	float ft = fin.r;
	float fd = fin.g;
	float fa = fin.b;

	// caudal fin: swings around a vertical hinge at the peduncle; tips lag & foreshorten
	float tailLag = uSwimPhase - 2.0 - ft * 1.7;
	float tailAng = clamp(sin(tailLag) * 0.90 * uSwimAmp * ft, -0.85, 0.85);
	float tRoot = -0.24;
	float dz = v.z - tRoot;
	float ox = v.x;
	float ct = cos(tailAng);
	float st = sin(tailAng);
	v.x = ox * ct + dz * st;
	v.z = tRoot + dz * ct - ox * st;
	v.y += sin(tailLag - 0.5 + ft * 0.9) * 0.018 * uSwimAmp * ft;

	// dorsal sail stays flared, lags and quivers across its span
	float dph = uSwimPhase + 0.5 - fd * 2.2;
	v.x += sin(dph) * 0.050 * uSwimAmp * fd;
	v.y += cos(dph) * 0.028 * uSwimAmp * fd;
	v.z += sin(dph * 0.5 + 0.7) * 0.024 * uSwimAmp * fd;
	v.x += sin(uSwimPhase * 2.0 - fd * 3.0) * 0.012 * uSwimAmp * fd;

	// anal and pelvic fins trail more softly
	float aph = uSwimPhase + 1.0 - fa * 2.0;
	v.x += sin(aph) * 0.048 * uSwimAmp * fa;
	v.y += cos(aph) * 0.022 * uSwimAmp * fa;
	v.z += sin(aph * 0.5 + 0.3) * 0.020 * uSwimAmp * fa;

	VERTEX = v;
}

void fragment() {
	vec4 c = texture(albedo_tex, UV);
	ALBEDO = mix(c.rgb, c.rgb * vec3(0.68, 0.80, 0.76), uStress);
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	ROUGHNESS = 0.46;
	SPECULAR = 0.5;
	CLEARCOAT = 0.18;
	CLEARCOAT_ROUGHNESS = 0.12;
}
