





uniform sampler2D destr_page : hint_default_black, filter_nearest, repeat_disable;
uniform sampler2DArray destr_cells : hint_default_black, filter_nearest, repeat_disable;
uniform float destr_paged = 0.0;
uniform float destr_tile = 32.0;
uniform float destr_grid = 1.0;
uniform float destr_cells_n = 64.0;


float destr_cell_m() {
	if (destr_paged > 0.5) {
		return destr_tile / destr_cells_n;
	}
	return destr_half * 2.0 / float(textureSize(destr_map, 0).x);
}



vec4 destr_read(vec2 uv) {
	if (destr_paged < 0.5) {
		return textureLod(destr_map, uv, 0.0);
	}
	vec2 w = uv * (destr_half * 2.0);
	vec2 tc = floor(w / destr_tile);
	if (tc.x < 0.0 || tc.y < 0.0 || tc.x >= destr_grid || tc.y >= destr_grid) {
		return vec4(0.0);
	}
	vec2 pg = texelFetch(destr_page, ivec2(tc), 0).rg;
	float l = floor(pg.r * 255.0 + 0.5) + floor(pg.g * 255.0 + 0.5) * 256.0 - 1.0;
	if (l < 0.0) {
		return vec4(0.0);
	}
	int n = int(destr_cells_n);
	ivec2 ci = clamp(ivec2(floor((w - tc * destr_tile) / destr_tile * destr_cells_n)), ivec2(0), ivec2(n - 1));
	return texelFetch(destr_cells, ivec3(ci, int(l)), 0);
}
