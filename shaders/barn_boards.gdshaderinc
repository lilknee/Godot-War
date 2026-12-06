









uniform sampler2D boards_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D boards_nrm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float tile_m = 1.5;

uniform float joints[16];
uniform int joint_n = 1;

uniform float board_seed = 0.0;




void board_at(float u, float v, float salt, out vec2 uv, out float rnd, out float lf, out float bw) {
	float uu = u / tile_m;
	float ti = floor(uu);
	float f = uu - ti;
	int k = 0;
	for (int i = 1; i < 16; i++) {
		if (i < joint_n && f >= joints[i]) {
			k = i;
		}
	}
	float a = joints[k];
	float b = joints[k + 1];
	lf = clamp((f - a) / max(b - a, 1e-4), 0.0, 1.0);
	bw = (b - a) * tile_m;
	vec2 key = vec2(ti * 1.731 + float(k) * 0.371 + salt, board_seed + salt * 0.17);
	float h = hash12(key);
	int src = clamp(int(floor(h * float(joint_n))), 0, joint_n - 1);
	uv.x = mix(joints[src], joints[src + 1], lf);
	uv.y = -v / tile_m + hash12(key + vec2(13.7, 7.3));
	rnd = hash12(key + vec2(3.1, 29.9));
}




void board_read(float u, float v, float salt, out vec4 alb, out vec4 nrm, out float rnd, out float lf, out float bw) {
	vec2 uv;
	board_at(u, v, salt, uv, rnd, lf, bw);
	vec2 cu = vec2(u, -v) / tile_m;
	vec2 dx = dFdx(cu);
	vec2 dy = dFdy(cu);
	alb = textureGrad(boards_albedo, uv, dx, dy);
	nrm = textureGrad(boards_nrm, uv, dx, dy);
}
