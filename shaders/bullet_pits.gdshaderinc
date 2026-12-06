























uniform float pit_amount : hint_range(0.0, 1.0) = 1.0;


uniform float pit_detail : hint_range(0.0, 1.0) = 1.0;





uniform float pit_radius : hint_range(0.01, 0.045) = 0.034;


uniform float pit_fill : hint_range(0.05, 1.0) = 0.55;


uniform float pit_depth : hint_range(0.0, 1.5) = 0.75;
uniform float pit_lip : hint_range(0.0, 0.6) = 0.24;
uniform float pit_relief : hint_range(0.0, 8.0) = 3.2;




uniform float pit_tint_amt : hint_range(0.0, 1.0) = 1.0;
uniform float pit_dark : hint_range(0.0, 1.0) = 0.40;
uniform float pit_ao : hint_range(0.0, 1.0) = 0.60;



uniform float pit_spray : hint_range(0.0, 1.0) = 0.55;
uniform float pit_wobble : hint_range(0.0, 0.5) = 0.22;



uniform float pit_churn : hint_range(0.0, 1.0) = 0.45;
uniform float pit_far : hint_range(0.0, 2.0) = 1.0;
uniform float pit_sweeps : hint_range(0.0, 1.0) = 0.85;


float pit_r0(float texel) {
	return min(pit_radius, 0.24 * texel);
}






float pit_resolve(float texel, float px) {
	return smoothstep(1.2, 2.4, pit_r0(texel) / max(px, 1e-5)) * pit_detail;
}






void pit_sites(vec2 f, vec2 gbase, vec4 v, float texel, float px,
		inout vec2 slope, inout float bowl, inout float sink, inout float spray) {
	float res = pit_resolve(texel, px);
	if (res <= 0.001) {
		return;
	}
	float r0 = pit_r0(texel) / texel;
	for (int k = 0; k < 4; k++) {
		float val = k == 0 ? v.x : (k == 1 ? v.y : (k == 2 ? v.z : v.w));
		if (val < 0.12) {
			continue;
		}
		vec2 o = vec2(float(k % 2), float(k / 2));
		vec2 key = gbase + o;



		vec3 h3 = _hash33(vec3(key, 3.7));
		vec2 site = o + 0.5 + (h3.xy - 0.5) * 0.70;
		float hs = h3.z;

		float grow = smoothstep(0.12, 0.6, val) * (0.88 + 0.24 * smoothstep(0.6, 1.0, val));
		float r = r0 * (0.75 + 0.5 * hs) * grow;
		vec2 d = f - site;


		float reach = r * (1.0 + pit_wobble * 0.99) * 1.6;
		float dist2 = dot(d, d);
		if (dist2 > reach * reach) {
			continue;
		}
		float dist = sqrt(dist2);
		vec2 dir = d / max(dist, 1e-5);

		vec2 lean = fract(h3.yx * 17.13 + hs) * 2.0 - 1.0;
		float q = dist / max(r, 1e-4) / (1.0 + pit_wobble * 0.7 * dot(dir, lean));
		if (q > 1.6) {
			continue;
		}



		float in_b = 1.0 - smoothstep(0.86, 1.0, q);
		float dh = 2.0 * pit_depth * min(q, 1.0) * in_b;
		float e = (q - 1.0) / 0.3;
		dh += -2.0 * e / 0.3 * pit_lip * exp(-e * e);



		float deep = 0.45 + 0.55 * fract(hs * 5.13 + h3.x);


		slope += -dh * deep * vec2(dir.x, -dir.y) * res;
		bowl = max(bowl, in_b * deep * res);
		sink = max(sink, clamp(1.0 - q * q, 0.0, 1.0) * deep * res);


		float ring = smoothstep(0.95, 1.12, q) * (1.0 - smoothstep(1.3, 1.6, q));
		float clods = 0.5 + 0.5 * sin(dot(dir, vec2(3.1, 2.3) + lean * 2.0) * 3.0 + hs * 6.28);
		spray = max(spray, ring * clods * grow * res);
	}
}





float pit_cut(inout vec3 alb, inout vec2 grad, inout vec3 orm, float p,
		float texel, float px, vec2 slope, float bowl, float sink, float spray) {
	if (pit_amount <= 0.0 || p < 0.004) {
		return 0.0;
	}
	float cover = smoothstep(0.0, pit_fill, p) * pit_amount;
	float far = 1.0 - pit_resolve(texel, px);



	float churn = cover * pit_churn;
	alb = mix(alb, alb * crater_ejecta_tint, churn);
	spray *= pit_amount * pit_spray;
	alb = mix(alb, alb * crater_ejecta_tint, spray);
	vec3 floor_tint = mix(vec3(1.0), crater_tint, pit_tint_amt) * (1.0 - pit_dark);


	float r0 = pit_r0(texel) / texel;
	float area = cover * min(3.14159 * r0 * r0 * pit_far, 1.0);
	alb = mix(alb, alb * floor_tint, area * far);
	orm.g = mix(orm.g, 0.97, churn);

	bowl *= pit_amount;
	sink *= pit_amount;
	alb = mix(alb, alb * floor_tint, bowl);
	grad += slope * pit_relief * pit_amount;
	orm.g = mix(orm.g, 0.97, bowl);
	orm.r = mix(orm.r, orm.r * (1.0 - pit_ao), sink);
	return clamp((churn * 0.6 + area * far + bowl + spray * 0.8) * pit_sweeps, 0.0, 1.0);
}
