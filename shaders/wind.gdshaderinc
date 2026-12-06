




























































































uniform float wind_amount : hint_range(0.0, 1.0) = 0.0;




uniform vec2 wind_dir = vec2(0.82, -0.57);


uniform float wind_speed : hint_range(0.0, 40.0) = 8.5;




uniform vec3 wind_tint : source_color = vec3(0.98, 0.93, 0.84);














uniform float wind_opacity : hint_range(0.0, 1.0) = 0.85;


















uniform float wind_along : hint_range(0.002, 0.40) = 0.060;
uniform float wind_across : hint_range(0.02, 6.0) = 1.40;


















uniform float wind_meander : hint_range(0.0, 12.0) = 1.3;


uniform float wind_meander_scale : hint_range(0.001, 0.2) = 0.048;




uniform float wind_fine : hint_range(1.0, 8.0) = 3.4;
uniform float wind_fine_rate : hint_range(1.0, 3.0) = 1.45;



uniform float wind_fine_mix : hint_range(0.0, 1.0) = 0.85;




uniform float wind_cover_calm : hint_range(0.0, 1.0) = 0.82;
uniform float wind_cover_gust : hint_range(0.0, 1.0) = 0.18;




uniform float wind_edge : hint_range(0.02, 0.60) = 0.38;

















uniform float wind_gust_scale : hint_range(0.001, 0.08) = 0.020;



uniform float wind_gust_speed : hint_range(0.0, 20.0) = 4.2;



uniform float wind_gust_bite : hint_range(0.0, 1.0) = 0.62;




uniform float wind_surge : hint_range(0.0, 1.0) = 0.28;





uniform float wind_bare : hint_range(0.0, 1.0) = 0.32;


uniform float wind_rough : hint_range(-0.5, 0.5) = 0.06;








uniform float wind_ripple : hint_range(0.0, 6.0) = 0.9;









uniform float wind_comb : hint_range(0.0, 4.0) = 0.30;

uniform float wind_creep : hint_range(0.0, 3.0) = 0.35;




uniform float wind_skew : hint_range(0.0, 0.6) = 0.28;




uniform float wind_veil : hint_range(0.0, 1.0) = 0.30;


uniform vec3 wind_veil_tint : source_color = vec3(1.0, 0.95, 0.88);
uniform float wind_veil_scale : hint_range(0.001, 0.05) = 0.0045;



uniform vec2 wind_veil_offset = vec2(9.0, -6.0);
uniform float wind_veil_bite : hint_range(0.0, 1.0) = 0.55;



uniform float wind_veil_rate : hint_range(1.0, 4.0) = 1.8;







float wind_fbm(vec2 p) {
	const mat2 R = mat2(vec2(0.86, 0.51), vec2(-0.51, 0.86));
	float s = vnoise(p) * 0.65;
	s += vnoise(R * p * 2.03) * 0.35;
	return clamp(s, 0.0, 1.0);
}


vec2 wind_axis() {
	float l = length(wind_dir);
	return l > 0.0001 ? wind_dir / l : vec2(1.0, 0.0);
}








float wind_gust_at(vec2 p, float t) {
	vec2 w = wind_axis();
	float g = wind_fbm((p - w * (wind_gust_speed * t)) * wind_gust_scale);

	g = pow(g, mix(1.0, 3.6, wind_gust_bite));


	float surge = 1.0 - wind_surge * 0.5
			* (1.0 - sin(t * 0.37) * sin(t * 0.113 + 1.7));
	return clamp(g * surge, 0.0, 1.0);
}










void wind_blow(inout vec3 alb, inout vec2 grad, inout float rough,
		float loose, vec2 world_xz, vec2 pw, float t) {
	if (wind_amount <= 0.0) {
		return;
	}
	vec2 w = wind_axis();


	float along = dot(world_xz, w);
	float across = dot(world_xz, vec2(-w.y, w.x));

	float gust = wind_gust_at(world_xz, t);









	float drift = along - wind_speed * t;
	across += (vnoise(vec2(drift * wind_meander_scale, 3.7)) - 0.5)
			* wind_meander * 2.0;

	vec2 q = vec2(drift * wind_along, across * wind_across);
	float r = vnoise(q);



	float cover = mix(wind_cover_calm, wind_cover_gust, gust);




	float soft = wind_edge + fwidth(r) * 2.0;
	float streak = smoothstep(cover, min(cover + soft, 1.0), r);






















	float fine_drift = along - wind_speed * wind_fine_rate * t;
	float wisp = vnoise(vec2(fine_drift * wind_along * wind_fine,
			across * wind_across * 0.30) + vec2(11.3, 4.7));
	streak *= mix(1.0, smoothstep(0.16, 0.74, wisp), wind_fine_mix);




	float avail = mix(wind_bare, 1.0, loose);
	float amt = streak * wind_amount * avail;






	float ph = (along - wind_creep * t) * wind_ripple * 6.2831853;













	float d_ripple = (cos(ph) + wind_skew * 2.0 * cos(ph * 2.0))
			/ (1.0 + wind_skew * 2.0);

	vec2 axis_pw = vec2(w.x, -w.y);
	grad += axis_pw * d_ripple * wind_comb * 0.10 * amt * (0.35 + gust * 0.65);






	alb = mix(alb, wind_tint, amt * wind_opacity);
	rough = clamp(rough + wind_rough * amt, 0.04, 1.0);






	if (wind_veil > 0.0) {
		vec2 vp = world_xz + wind_veil_offset
				- w * (wind_gust_speed * wind_veil_rate * t);
		float veil = wind_fbm(vp * wind_veil_scale);
		veil = pow(veil, mix(1.0, 3.2, wind_veil_bite));



		alb = mix(alb, wind_veil_tint, veil * wind_veil * wind_amount);
	}
}
