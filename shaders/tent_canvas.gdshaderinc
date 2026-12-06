


































#include "res://shaders/desert_noise.gdshaderinc"

uniform vec3 albedo : source_color = vec3(0.40, 0.42, 0.34);
uniform vec3 albedo_2 : source_color = vec3(0.34, 0.36, 0.29);
uniform float rough : hint_range(0.0, 1.0) = 0.92;


uniform bool pin_door = false;
uniform float doorway_center_x = 0.0;



uniform float door_z = 4.6;
uniform float wind_amp = 0.055;
uniform float wind_speed = 1.9;
uniform float wind_metres = 1.35;
uniform vec2 wind_dir = vec2(0.82, 0.57);


uniform float gust = 0.55;
uniform float gust_period = 7.3;






uniform float panel_metres = 0.92;
uniform float seam : hint_range(0.0, 1.0) = 0.35;
uniform float weave : hint_range(0.0, 1.0) = 0.16;
uniform float weave_metres = 0.035;



uniform float hem_height = 0.55;
uniform float hem_dirt : hint_range(0.0, 1.0) = 0.45;
uniform vec3 hem_tint : source_color = vec3(0.32, 0.28, 0.21);


uniform float bleach : hint_range(0.0, 1.0) = 0.28;
uniform float stain : hint_range(0.0, 1.0) = 0.22;

uniform float translucency : hint_range(0.0, 1.0) = 0.34;













uniform bool medic_cross = false;


uniform vec2 cross_uv = vec2(3.22, 3.55);


uniform float cross_end_z = 0.0;
uniform vec2 cross_end_at = vec2(0.0, 1.55);
uniform float cross_field = 1.0;
uniform float cross_arm = 0.21;
uniform float cross_len = 0.78;
uniform vec3 cross_green : source_color = vec3(0.035, 0.42, 0.22);
uniform vec3 cross_white : source_color = vec3(0.78, 0.77, 0.72);










uniform bool camo = false;
uniform vec3 camo_base : source_color = vec3(0.36, 0.35, 0.22);
uniform vec3 camo_blotch : source_color = vec3(0.19, 0.25, 0.14);
uniform vec3 camo_dark : source_color = vec3(0.13, 0.11, 0.08);
uniform vec3 camo_light : source_color = vec3(0.50, 0.45, 0.29);
uniform float camo_metres : hint_range(0.2, 4.0) = 1.3;
uniform float camo_warp : hint_range(0.0, 1.0) = 0.45;


const vec3 CANVAS_CAMO_COVER = vec3(0.34, 0.18, 0.09);







uniform float snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_tint : source_color = vec3(0.86, 0.89, 0.95);



uniform float ghost : hint_range(0.0, 1.0) = 1.0;









uniform float net_metres : hint_range(0.05, 1.0) = 0.24;
uniform float net_open : hint_range(0.0, 0.8) = 0.47;

#ifdef CANVAS_NET








uniform sampler2D garnish_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool garnish_on = false;
uniform float garnish_metres : hint_range(0.5, 6.0) = 2.0;
uniform float garnish_turn : hint_range(-3.14, 3.14) = 0.41;



uniform float hole_metres : hint_range(0.01, 0.3) = 0.06;

uniform float relief : hint_range(0.0, 2.0) = 0.85;

uniform float leaf_vary : hint_range(0.0, 0.5) = 0.17;

uniform float scrim_share : hint_range(0.0, 1.0) = 0.55;
uniform vec3 scrim_col : source_color = vec3(0.36, 0.31, 0.21);

uniform vec3 cord_col : source_color = vec3(0.085, 0.095, 0.07);




uniform bool net_parts = false;
uniform vec3 pole_col : source_color = vec3(0.17, 0.18, 0.13);
uniform vec3 cap_col : source_color = vec3(0.06, 0.065, 0.05);
uniform vec3 peg_col : source_color = vec3(0.24, 0.24, 0.23);

uniform float men_see : hint_range(0.0, 1.0) = 0.8;
































uniform float billow : hint_range(0.0, 1.5) = 0.8;

const float NET_RIPPLE_C = 7.5;
const float NET_RIPPLE_L = 2.3;

const float NET_HZ = 1.35;
const float NET_DAMP = 2.3;


const float NET_LIFE = 4.2;

const float NET_MAX = 0.9;















const float NET_FIRE_AMP = 0.15;
const float NET_FIRE_REACH = 2.2;
const float NET_FIRE_HEAVY = 1.4;

const float NET_FIRE_HZ = 11.0;
const float NET_FIRE_SETTLE = 4.0;
const float NET_FIRE_TAIL = 0.9;

uniform vec4 ghost_tint = vec4(0.0);







uniform float under_cover : hint_range(0.0, 1.0) = 0.7;
uniform float under_shade : hint_range(0.0, 1.0) = 0.58;



uniform float hole_keep : hint_range(0.0, 1.0) = 1.0;

#include "res://shaders/men_through_leaves.gdshaderinc"





float net_men_share(vec2 suv, float depth) {
	if (men_mask_on <= 0.0) {
		return 0.0;
	}
	vec2 t = texture(men_mask, suv).rg;
	if (t.g < 0.02 || t.r < depth - men_mask_ref + MEN_LEAF_MARGIN) {
		return 0.0;
	}
	return t.g * men_mask_on;
}
global uniform float veh_clock;
global uniform mat4 tree_blast0;
global uniform mat4 tree_blast1;
global uniform mat4 tree_blast2;
global uniform float tree_blast_n;

global uniform mat4 tree_blast_c;
global uniform float tree_blast_live;
global uniform vec4 tree_blast_box;
global uniform mat4 net_fire;
global uniform float net_fire_live;

varying float v_part;
varying float v_lot;
varying float v_scorch;
#endif

varying vec3 w_pos;
varying vec3 w_nrm;
varying float v_slack;
varying vec3 v_obj;
varying vec3 v_onrm;



float wind_hash(vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}
vec4 pressure(vec3 p) {
    vec3 cell = floor(p), f = fract(p);
    vec3 u = f*f*f*(f*(f*6.0-15.0)+10.0);
    vec3 du = 30.0*f*f*(f*(f-2.0)+1.0);
    vec4 result = vec4(0.0);
    for (int z=0; z<2; z++) {
        for (int y=0; y<2; y++) {
            for (int x=0; x<2; x++) {
                vec3 corner = vec3(float(x),float(y),float(z));
                vec3 sign_c = corner*2.0-1.0;
                vec3 w = mix(vec3(1.0)-u,u,corner);
                float h = wind_hash(cell+corner)*2.0-1.0;
                result += h*vec4(w.x*w.y*w.z,
                    sign_c.x*du.x*w.y*w.z,
                    sign_c.y*du.y*w.x*w.z,
                    sign_c.z*du.z*w.x*w.y);
            }
        }
    }
    return result;
}




float canvas_edge(float v, float t) {
	float w = fwidth(v) * 0.85 + 0.006;
	return smoothstep(t - w, t + w, v);
}




vec3 canvas_camo(vec2 uv) {
	vec2 p = uv / max(camo_metres, 0.05);
	vec2 warp = vec2(fbm2(p * 0.9 + 11.3), fbm2(p * 0.9 + 47.9)) * 0.5;
	p += warp * camo_warp * 2.0;

	float n1 = fbm2(p) * 0.5 + 0.5;
	float n2 = fbm2(p * 2.1 + 31.7) * 0.5 + 0.5;
	float n3 = fbm2(p * 3.7 + 7.13) * 0.5 + 0.5;
	vec3 c = camo_base;
	c = mix(c, camo_blotch, canvas_edge(n1, 0.56));
	c = mix(c, camo_dark, canvas_edge(n2, 0.68));
	c = mix(c, camo_light, canvas_edge(n3, 0.76));
	float px = fwidth(p.x) + fwidth(p.y);
	vec3 flat_c = mix(camo_base, camo_blotch, CANVAS_CAMO_COVER.x);
	flat_c = mix(flat_c, camo_dark, CANVAS_CAMO_COVER.y);
	flat_c = mix(flat_c, camo_light, CANVAS_CAMO_COVER.z);
	return mix(c, flat_c, clamp(px * 0.55 - 0.35, 0.0, 1.0));
}

void vertex() {
    v_slack = COLOR.r;
    v_obj = VERTEX;
    v_onrm = NORMAL;
    if (pin_door) {
        float doorway = (1.0-smoothstep(0.78,1.02,abs(VERTEX.x-doorway_center_x)))
            * (1.0-smoothstep(2.20,2.48,VERTEX.y)) * smoothstep(door_z-0.05,door_z+0.05,VERTEX.z);
        v_slack *= 1.0-doorway;
    }
    vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    vec2 dir = normalize(wind_dir);
    float t = TIME * wind_speed;
    float k = 1.0 / max(wind_metres,0.2);


    vec3 travel = vec3(dir.x,0.13,dir.y);
    vec4 broad = pressure(wp*k - travel*t*0.38);
    vec4 small = pressure(wp*k*2.7 + vec3(-dir.y,0.31,dir.x)*t*0.49 + vec3(17.2,8.6,31.4));
    vec4 flutter = pressure(wp*k*5.1 - vec3(0.21,0.43,0.36)*t + vec3(41.3,3.9,11.7));
    vec4 weather = pressure(wp*0.19 + vec3(TIME/max(gust_period,0.5),0.0,-TIME*0.043));
    float envelope = 0.22 + gust*(weather.x+1.0)*0.75;
    float value = broad.x*0.95 + small.x*0.32 + flutter.x*0.07;
    vec3 gradient = broad.yzw*k*0.95 + small.yzw*k*2.7*0.32 + flutter.yzw*k*5.1*0.07;
    gradient = gradient*envelope + value*weather.yzw*0.19*gust*0.75;
    float amp = wind_amp*v_slack;
    VERTEX += NORMAL * value * envelope * amp;

    vec3 local_gradient = transpose(mat3(MODEL_MATRIX))*gradient*amp;
    NORMAL = normalize(NORMAL - (local_gradient-NORMAL*dot(local_gradient,NORMAL)));
#ifdef CANVAS_NET
    v_part = COLOR.g;
    v_lot = COLOR.b;
    v_scorch = COLOR.a;



    bool blast_on = billow > 0.0 && veh_clock < tree_blast_live
            && wp.x > tree_blast_box.x && wp.z > tree_blast_box.y
            && wp.x < tree_blast_box.z && wp.z < tree_blast_box.w;
    bool fire_on = veh_clock < net_fire_live;
    if (blast_on || fire_on) {

        float give = 0.06 + 0.94 * v_slack;
        float flail = 0.0;
        if (net_parts) {
            if (v_part > 0.9) {
                give = 0.0;
            } else if (v_part > 0.7) {
                give = 0.05 + 0.55 * v_slack;
            } else if (v_part > 0.3) {
                give = 0.045;
            } else if (v_part > 0.1) {
                give = 0.55 + 0.6 * v_slack;
                flail = 0.55 + 0.9 * v_scorch;
            }
        }
        vec3 push = vec3(0.0);
        vec2 tilt = vec2(0.0);
        float ph = dot(wp, vec3(2.31, 1.73, 1.97));
        int nb = blast_on ? min(int(tree_blast_n + 0.5), 12) : 0;
        for (int i = 0; i < nb; i++) {
            vec4 sl = i < 4 ? tree_blast0[i] : (i < 8 ? tree_blast1[i - 4] : tree_blast2[i - 8]);
            vec2 bd = wp.xz - sl.xy;
            float dist = length(bd);
            if (dist >= sl.w) {
                continue;
            }
            float slow = tree_blast_c[i / 4][i - (i / 4) * 4];
            float ta = veh_clock - sl.z - dist * (slow > 0.0 ? slow : 1.0 / 340.0);
            if (ta <= 0.0 || ta >= NET_LIFE) {
                continue;
            }
            float q = 1.0 - dist / sl.w;
            float amp = pow(q, 1.3) * clamp(sqrt(sl.w * (1.0 / 11.0)), 1.0, 1.9)
                    * (1.0 - smoothstep(NET_LIFE - 1.4, NET_LIFE, ta));
            vec2 u = dist > 0.05 ? bd / dist : vec2(0.0);


            float w = TAU * NET_HZ * (0.92 + 0.16 * fract(sl.z * 3.17));
            float env = exp(-NET_DAMP * ta);
            float d = env * sin(w * ta) * 1.47;

            float front = clamp((NET_RIPPLE_C * ta - dist) * 1.4 + 0.5, 0.0, 1.0);
            float kr = TAU / NET_RIPPLE_L;
            float rp = kr * (dist - NET_RIPPLE_C * ta);
            float re = 0.5 * exp(-1.25 * ta) * front;

            float fl = 0.16 * exp(-2.4 * ta) * sin(ta * 31.0 + ph);
            push += vec3(u.x * 0.75 * d, d + re * sin(rp) + fl, u.y * 0.75 * d) * amp;
            tilt += u * (amp * re * kr * cos(rp));
            if (flail > 0.0) {
                push += vec3(sin(ta * 21.0 + ph), 0.6 * sin(ta * 16.0 + ph * 1.3),
                        sin(ta * 18.5 + ph * 0.7 + 1.9)) * (amp * flail * exp(-1.6 * ta));
            }
        }
        push *= billow;
        tilt *= billow;



        if (fire_on) {
            for (int i = 0; i < 4; i++) {
                vec4 g = net_fire[i];
                float since = veh_clock - g.w;
                if (since >= NET_FIRE_TAIL) {
                    continue;
                }
                bool heavy = g.z < 0.0;
                float reach = heavy ? NET_FIRE_REACH * NET_FIRE_HEAVY : NET_FIRE_REACH;
                vec2 bd = wp.xz - g.xy;
                float d2 = dot(bd, bd);
                if (d2 >= reach * reach) {
                    continue;
                }
                float dist = sqrt(d2);
                float ta = veh_clock - abs(g.z);
                float q = 1.0 - dist / reach;
                float env = since <= 0.0 ? 1.0
                        : exp(-NET_FIRE_SETTLE * since) * (1.0 - since / NET_FIRE_TAIL);
                float amp = q * q * env * NET_FIRE_AMP * (heavy ? NET_FIRE_HEAVY : 1.0);
                float kick = 0.5 + 0.5 * sin(ta * (TAU * NET_FIRE_HZ) + ph * 0.6);
                float shiv = sin(ta * (TAU * NET_FIRE_HZ * 2.3) + ph * 1.9);
                vec2 u = dist > 0.05 ? bd / dist : vec2(0.0);
                push += vec3(u.x * 0.45 * kick, 0.7 * kick + 0.3 * shiv, u.y * 0.45 * kick) * amp;
                tilt += u * (amp * 3.5 * shiv);
                if (flail > 0.0) {
                    push += vec3(sin(ta * 23.0 + ph), 0.5 * sin(ta * 19.0 + ph * 1.3),
                            sin(ta * 21.0 + ph * 0.7)) * (amp * flail * 0.6);
                }
            }
        }
        vec3 off = push * give;
        float ol = length(off);
        if (ol > NET_MAX) {
            off *= NET_MAX / ol;
        }
        mat3 to_local = inverse(mat3(MODEL_MATRIX));
        VERTEX += to_local * off;
        NORMAL = normalize(NORMAL - to_local * (vec3(tilt.x, 0.0, tilt.y) * give));
    }
#endif
    w_pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
    w_nrm = normalize(MODEL_NORMAL_MATRIX*NORMAL);
}

void fragment() {



	float cell = UV.y / max(panel_metres, 0.05);
	float edge = abs(fract(cell) - 0.5);



	float stitch = smoothstep(0.44, 0.495, edge);
	float lap = smoothstep(0.28, 0.46, edge) * (1.0 - stitch);

	float wv = fbm2(UV / max(weave_metres, 0.004) * vec2(1.0, 0.35));
	float blot = fbm2(UV * 0.55) * 0.5 + 0.5;



	vec3 base = mix(albedo, albedo_2, step(0.5, fract(cell * 0.5)) * 0.6 + blot * 0.25);
	if (camo) {


		base = canvas_camo(UV) * (1.0 - 0.07 * step(0.5, fract(cell * 0.5)));
	}
	if (medic_cross) {

		bool gable = abs(v_onrm.z) > 0.7;
		bool here = !gable || (cross_end_z != 0.0 && abs(v_obj.z - cross_end_z) < 0.12);
		if (here) {
			vec2 q = gable ? v_obj.xy - cross_end_at : UV - cross_uv;
			vec2 aq = abs(q);
			float aa = max(fwidth(q.x), fwidth(q.y)) + 0.008;
			float field = 1.0 - smoothstep(cross_field - aa, cross_field + aa, max(aq.x, aq.y));
			float along = (1.0 - smoothstep(cross_arm - aa, cross_arm + aa, aq.y))
				* (1.0 - smoothstep(cross_len - aa, cross_len + aa, aq.x));
			float across = (1.0 - smoothstep(cross_arm - aa, cross_arm + aa, aq.x))
				* (1.0 - smoothstep(cross_len - aa, cross_len + aa, aq.y));
			base = mix(base, cross_white, field);
			base = mix(base, cross_green, max(along, across) * field);
		}
	}
	vec3 col = base * (1.0 + wv * weave);
	col *= 1.0 - seam * stitch * 0.55;
	col *= 1.0 + seam * lap * 0.16;


	col = mix(col, base * 0.62, stain * smoothstep(0.62, 0.15, blot));





	float up = clamp(abs(w_nrm.y), 0.0, 1.0);
	col = mix(col, col * 1.30 + vec3(0.05), bleach * smoothstep(0.25, 0.9, up));

	float hem = 1.0 - smoothstep(0.0, max(hem_height, 0.02), w_pos.y);
	col = mix(col, hem_tint, hem_dirt * hem * (0.5 + 0.7 * blot));
#ifdef CANVAS_NET




	vec4 gar = vec4(1.0, 0.25, 0.0, 1.0);
	vec4 gar2 = vec4(0.0);
	float under = 0.0;
	float under_a = 0.0;
	float hpx = (fwidth(UV.x) + fwidth(UV.y)) / max(hole_metres, 0.005);
	float gclose = clamp((hpx - 0.55) / 1.3, 0.0, 1.0);
	bool strip_part = net_parts && v_part > 0.1 && v_part < 0.3;
	float burn = 0.0;
	if (garnish_on) {
		float ca = cos(garnish_turn);
		float sa = sin(garnish_turn);
		vec2 guv = vec2(ca * UV.x - sa * UV.y, sa * UV.x + ca * UV.y) / max(garnish_metres, 0.1);
		gar = texture(garnish_tex, guv);
		vec3 print_col = col;
		float burlap = step(0.5, gar.g) * (1.0 - gclose * 0.5);
		float jit = fract(gar.g * 2.0 * 7.13) - 0.5;
		col *= 1.0 + jit * 2.0 * leaf_vary * (1.0 - gclose * 0.6);
		vec3 sack = scrim_col * (0.82 + 0.36 * fract(gar.g * 13.7));
		col = mix(col, sack * (1.0 + wv * 0.35), max(burlap, strip_part ? 0.55 : 0.0) * scrim_share);
		col *= mix(1.0 - relief * 0.42 * (1.0 - gclose * 0.7), 1.0, gar.r);
		col = mix(col, cord_col, gar.b * (1.0 - gclose));




		if (under_cover > 0.0 && !strip_part) {
			float cb = cos(garnish_turn + 1.93);
			float sb = sin(garnish_turn + 1.93);
			vec2 guv2 = vec2(cb * UV.x - sb * UV.y, sb * UV.x + cb * UV.y)
				/ max(garnish_metres * 0.87, 0.1) + vec2(0.37, 0.61);
			gar2 = texture(garnish_tex, guv2);
			float there = step(fract(gar2.g * 31.7 + 0.13), under_cover);
			under_a = gar2.a * there;
			under = (1.0 - gar.a) * under_a;
			vec3 low = print_col * under_shade
				* (1.0 + (fract(gar2.g * 14.26) - 0.5) * 2.0 * leaf_vary);
			low = mix(low, scrim_col * under_shade, step(0.5, gar2.g) * scrim_share * 0.6);
			col = mix(col, low, under);
		}
	}
	if (net_parts) {
		col *= 0.93 + 0.14 * v_lot;

		if (strip_part && v_scorch > 0.0) {
			burn = smoothstep(0.25, 0.75, v_scorch * (0.55 + 0.75 * blot));
			col = mix(col, vec3(0.045, 0.04, 0.035), burn);
		}
	}
#endif







	float sky = FRONT_FACING ? w_nrm.y : -w_nrm.y;
	float drift = blot * 0.7 + v_slack * 0.45;
	float lie = snow * smoothstep(0.30, 0.85, sky) * smoothstep(0.42, 0.92, drift)
		* (1.0 - lap * 0.5) * (1.0 - stitch);
#ifdef CANVAS_NET

	if (garnish_on) {
		lie = clamp(lie * (0.45 + 0.9 * gar.r) + snow * 0.18 * smoothstep(0.5, 0.9, sky)
			* smoothstep(0.55, 0.85, gar.r) * v_slack, 0.0, 1.0);
	}

	lie *= 1.0 - burn;
#endif
	col = mix(col, snow_tint, lie);

	ALBEDO = col;
	ROUGHNESS = mix(clamp(rough - lap * 0.06, 0.0, 1.0), 0.62, lie);
	SPECULAR = 0.28;



	BACKLIGHT = col * translucency * (1.0 - stitch * 0.7) * (1.0 - lap * 0.35) * (1.0 - lie);
	RIM = 0.35;
	RIM_TINT = 0.6;
#ifdef CANVAS_NET
	float cloth = 1.0;
	if (net_parts && v_part > 0.3) {


		vec3 pc = v_part > 0.9 ? peg_col : (v_part > 0.7 ? cord_col
			: (v_part > 0.5 ? cap_col : pole_col));
		pc *= 0.86 + 0.28 * v_lot;
		float sl = snow * smoothstep(0.55, 0.9, sky) * 0.8;
		ALBEDO = mix(pc, snow_tint, sl);
		ROUGHNESS = mix(v_part > 0.5 && v_part < 0.7 ? 0.55 : 0.78, 0.6, sl);
		SPECULAR = 0.3;
		BACKLIGHT = vec3(0.0);
		RIM = 0.0;
	} else if (garnish_on) {



		float cov = gar.a;
		if (strip_part) {


			cov = max(cov, 0.78 - 0.55 * v_scorch * (0.6 + 0.8 * blot));
		}

		cov = max(cov, under_a);
		if (hole_keep < 0.999 && !strip_part) {
			float hf = fbm2(UV * 1.7 + vec2(5.3, 1.7)) * 0.5 + 0.5;
			cov = max(cov, step(hole_keep * 0.4 + 0.3, hf));
		}
		cov = max(cov, lie * 0.7);
		cloth = canvas_edge(cov, 0.5 * (1.0 - gclose));


		if (relief > 0.0) {
			float hgt = gar.r * 0.016 * relief * (1.0 - gclose);
			vec3 dpdx = dFdx(VERTEX);
			vec3 dpdy = dFdy(VERTEX);
			vec3 r1 = cross(dpdy, NORMAL);
			vec3 r2 = cross(NORMAL, dpdx);
			float det = dot(dpdx, r1);
			vec3 grad = sign(det) * (dFdx(hgt) * r1 + dFdy(hgt) * r2);
			NORMAL = normalize(abs(det) * NORMAL - grad);
		}
	} else {







		vec2 nq = UV / max(net_metres, 0.02);



		float leaf = fbm2(nq * vec2(0.55, 1.1) + 3.1) * 0.5 + 0.5;
		float fine = fbm2(nq * vec2(1.7, 3.1) + 17.0) * 0.5 + 0.5;
		float garnish = leaf * 0.62 + fine * 0.38;
		float npx = fwidth(nq.x) + fwidth(nq.y);
		float close = clamp((npx - 0.5) / 0.9, 0.0, 1.0);
		cloth = canvas_edge(garnish, net_open * (1.0 - close));
	}







	if (!IN_SHADOW_PASS && men_see > 0.01 && !(net_parts && v_part > 0.3)) {
		float share = net_men_share(SCREEN_UV, -VERTEX.z) * men_see;
		if (share > 0.0) {


			share *= smoothstep(0.38, 0.62, fbm2(UV * 2.6 + vec2(9.1, 3.3)) * 0.5 + 0.5);
			float ign = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
			float leaf_f = fract(gar.g * 23.17 + gar2.g * 7.3 + 0.21);
			float f = garnish_on ? mix(leaf_f, ign, gclose) : ign;
			if (f < share) {
				discard;
			}
		}
	}
	#ifdef CANVAS_GHOST
	ALBEDO = mix(ALBEDO, ghost_tint.rgb, ghost_tint.a);
	EMISSION = ghost_tint.rgb * ghost_tint.a * 0.35;
	ALPHA = ghost * cloth;
	#else
	ALPHA = cloth;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	#endif
#else
	#ifdef CANVAS_GHOST
	ALPHA = ghost;
	#endif
#endif
}
