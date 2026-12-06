shader_type spatial;


























render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/explosion_sheet.gdshaderinc"

#include "res://shaders/style_regrade.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D data_tex : filter_linear;
uniform bool has_data = false;



uniform vec3 axis = vec3(0.0, 1.0, 0.0);




uniform float fire_energy : hint_range(0.0, 8.0) = 0.30;
uniform float fire_lo : hint_range(0.0, 1.0) = 0.14;
uniform float fire_hi : hint_range(0.0, 1.0) = 0.40;



uniform vec3 plume_tint = vec3(1.0, 1.0, 1.0);


uniform float plume_gain : hint_range(0.0, 6.0) = 2.4;



uniform float whiten : hint_range(0.0, 1.0) = 0.35;
uniform float density : hint_range(0.0, 3.0) = 1.0;
uniform float soft_dist : hint_range(0.0, 8.0) = 0.55;







uniform float pm_srgb : hint_range(0.0, 1.0) = 0.0;

vec3 pm_srgb_encode(vec3 c) {
	c = clamp(c, 0.0, 1.0);
	return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
}

vec3 pm_srgb_decode(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}


void vertex() {



	vec3 up = axis;
	float al = length(up);
	up = al > 1e-4 ? up / al : vec3(0.0, 1.0, 0.0);
	vec3 camz = INV_VIEW_MATRIX[2].xyz;
	vec3 r = cross(up, camz);
	if (length(r) < 1e-3) {
		r = cross(up, INV_VIEW_MATRIX[1].xyz);
	}
	if (length(r) < 1e-3) {
		r = cross(up, vec3(1.0, 0.0, 0.0));
	}
	r = normalize(r);
	vec3 f = normalize(cross(r, up));
	vec3 sx = vec3(length(MODEL_MATRIX[0].xyz),
			length(MODEL_MATRIX[1].xyz),
			length(MODEL_MATRIX[2].xyz));
	mat4 basis = mat4(vec4(r, 0.0), vec4(up, 0.0), vec4(f, 0.0), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * basis * mat4(
		vec4(sx.x, 0.0, 0.0, 0.0),
		vec4(0.0, sx.y, 0.0, 0.0),
		vec4(0.0, 0.0, sx.z, 0.0),
		vec4(0.0, 0.0, 0.0, 1.0));
}



global uniform float night_k;

void fragment() {
	vec2 uv = rolled(UV);
	vec2 uv0;
	vec2 uv1;
	float u;
	sheet_frames(uv, uv0, uv1, u);
	vec4 tex = SHEET_FRAME(sheet, uv0, uv1, u);
	if (pm_srgb > 0.0) {


		vec3 straight = pm_srgb_decode(clamp(pm_srgb_encode(tex.rgb) / max(tex.a, 1e-4), 0.0, 1.0));
		tex.rgb = mix(tex.rgb, straight * tex.a, pm_srgb);
	}

	float fire;
	if (has_data) {
		fire = SHEET_FRAME(data_tex, uv0, uv1, u).b;
	} else {
		float lum = max(max(tex.r, tex.g), tex.b);
		float mn = min(min(tex.r, tex.g), tex.b);
		float sat = (lum - mn) / max(lum, 1e-4);
		fire = smoothstep(fire_lo, fire_hi, sat * lum);
	}





	vec3 graded = style_regrade(tex.rgb, tex.a, regrade);
	float grey = dot(graded, vec3(0.299, 0.587, 0.114));
	vec3 smoke = mix(graded, vec3(grey), whiten) * plume_tint * plume_gain;
	smoke = min(smoke, vec3(tex.a));
	vec3 col = tex.rgb * fire * fire_energy + smoke * (1.0 - fire) * night_k;
	float a = tex.a * mix(density, 0.7, fire);

	float d = texture(depth_tex, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;

	float k = fade * proximity(-view.z, -VERTEX.z, soft_dist);
	ALBEDO = col * k;
	ALPHA = clamp(a, 0.0, 1.0) * k;
}
