shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;















#include "res://shaders/desert_noise.gdshaderinc"

uniform vec3 reflector_col : source_color = vec3(0.66, 0.67, 0.65);
uniform vec3 back_col : source_color = vec3(0.34, 0.36, 0.35);
uniform vec3 weather_col : source_color = vec3(0.36, 0.33, 0.28);
uniform vec3 dust_col : source_color = vec3(0.76, 0.66, 0.48);
uniform vec3 team_col : source_color = vec3(0.24, 0.62, 1.0);



uniform float dish_radius : hint_range(0.1, 8.0) = 2.8;
uniform float rough : hint_range(0.0, 1.0) = 0.48;
uniform float metal : hint_range(0.0, 1.0) = 0.42;



uniform float grain : hint_range(0.0, 1.0) = 0.07;
uniform float weather : hint_range(0.0, 1.0) = 0.18;
uniform float dust_amount : hint_range(0.0, 1.0) = 0.16;



uniform float panel_count : hint_range(3.0, 32.0) = 12.0;
uniform float ring_count : hint_range(1.0, 10.0) = 4.0;
uniform float rib_strength : hint_range(0.0, 1.0) = 0.30;




uniform float scan_speed : hint_range(-0.5, 0.5) = 0.045;
uniform float scan_width : hint_range(0.005, 0.25) = 0.072;
uniform float scan_emission : hint_range(0.0, 3.0) = 1.25;
uniform float rim_emission : hint_range(0.0, 1.0) = 0.22;



uniform float snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_tint : source_color = vec3(0.80, 0.83, 0.88);
uniform float snow_rough : hint_range(0.0, 1.0) = 0.62;

varying vec3 v_local;
varying vec3 v_world_normal;
varying float v_front;





float repeat_line(float cell, float width) {
	float d = abs(fract(cell + 0.5) - 0.5);
	float aa = max(fwidth(cell) * 1.35, 0.002);
	return 1.0 - smoothstep(width, width + aa, d);
}


void vertex() {
	v_local = VERTEX;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);


	v_front = step(0.0, NORMAL.z);
}


void fragment() {
	float radius = max(dish_radius, 0.001);
	float rho = clamp(UV.y / radius, 0.0, 1.0);
	float turn = fract(UV.x / (radius * TAU));




	float spokes = repeat_line(turn * panel_count, 0.035)
		* smoothstep(0.10, 0.24, rho);
	float rings = repeat_line(rho * ring_count, 0.040)
		* smoothstep(0.12, 0.22, rho);
	float ribs = max(spokes, rings * 0.72);
	float shoulder = repeat_line(turn * panel_count + 0.085, 0.018)
		* smoothstep(0.12, 0.25, rho);



	float fine = fbm2(v_local.xy * 2.25);
	float broad = fbm2(v_local.xy * 0.38 + vec2(7.3, -3.1)) * 0.5 + 0.5;
	vec3 col = mix(back_col, reflector_col, v_front);
	col *= 1.0 + fine * grain;
	col = mix(col, weather_col, weather * smoothstep(0.43, 0.92, broad)
		* mix(1.0, 0.55, v_front));
	col *= 1.0 - ribs * rib_strength;
	col += reflector_col * shoulder * rib_strength * 0.10;



	float up = clamp(v_world_normal.y, 0.0, 1.0);
	float drift = fbm2(v_local.xy * 0.52 + vec2(-5.1, 9.4)) * 0.5 + 0.5;
	float dust = dust_amount * smoothstep(0.42, 0.88, up)
		* (0.55 + 0.45 * drift);
	col = mix(col, dust_col, dust);
	float lying = snow * smoothstep(0.56, 0.80, up)
		* (0.58 + 0.42 * drift);
	col = mix(col, snow_tint, lying);






	float sweep_phase = fract(turn - TIME * scan_speed);
	float sweep_distance = min(sweep_phase, 1.0 - sweep_phase);
	float sweep_aa = max(fwidth(turn) * 1.5, 0.0015);
	float sweep = (1.0 - smoothstep(scan_width, scan_width + sweep_aa,
		sweep_distance)) * smoothstep(0.10, 0.30, rho)
		* (1.0 - smoothstep(0.91, 1.0, rho)) * mix(0.32, 1.0, v_front);

	float view_rim = pow(clamp(1.0 - dot(normalize(NORMAL), normalize(VIEW)),
		0.0, 1.0), 3.0) * v_front;
	col = mix(col, team_col, sweep * 0.28);
	ALBEDO = col;
	ROUGHNESS = mix(clamp(rough + ribs * 0.16 + weather * broad * 0.10,
		0.0, 1.0), snow_rough, lying);
	METALLIC = metal * (1.0 - weather * broad * 0.55) * (1.0 - lying);
	SPECULAR = 0.48;
	AO = 1.0 - ribs * 0.20;
	AO_LIGHT_AFFECT = 0.35;
	EMISSION = team_col * (sweep * scan_emission + view_rim * rim_emission);
	RIM = 0.18 + view_rim * 0.32;
	RIM_TINT = 0.42;
}
