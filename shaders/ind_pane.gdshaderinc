









const float PANE_WIN_X[4] = float[4](0.108, 0.428, 0.760, 0.994);
const float PANE_WIN_Y[4] = float[4](0.040, 0.352, 0.680, 0.992);

const float PANE_TALL_X[5] = float[5](0.010, 0.245, 0.497, 0.749, 0.990);
const float PANE_TALL_Y[6] = float[6](0.010, 0.085, 0.205, 0.735, 0.862, 0.992);

const vec2 PANE_BAR_WIN = vec2(0.012, 0.010);
const vec2 PANE_BAR_TALL = vec2(0.013, 0.009);






vec4 pane_at(vec2 uv, bool tall, vec2 px, out float inside) {
	vec2 lo = vec2(9.0);
	vec2 hi = vec2(9.0);
	vec2 cell = vec2(0.0);
	if (tall) {
		for (int i = 0; i < 4; i++) {
			if (uv.x >= PANE_TALL_X[i] && uv.x < PANE_TALL_X[i + 1]) {
				lo.x = PANE_TALL_X[i];
				hi.x = PANE_TALL_X[i + 1];
				cell.x = float(i);
			}
		}
		for (int i = 0; i < 5; i++) {
			if (uv.y >= PANE_TALL_Y[i] && uv.y < PANE_TALL_Y[i + 1]) {
				lo.y = PANE_TALL_Y[i];
				hi.y = PANE_TALL_Y[i + 1];
				cell.y = float(i);
			}
		}
	} else {
		for (int i = 0; i < 3; i++) {
			if (uv.x >= PANE_WIN_X[i] && uv.x < PANE_WIN_X[i + 1]) {
				lo.x = PANE_WIN_X[i];
				hi.x = PANE_WIN_X[i + 1];
				cell.x = float(i);
			}
			if (uv.y >= PANE_WIN_Y[i] && uv.y < PANE_WIN_Y[i + 1]) {
				lo.y = PANE_WIN_Y[i];
				hi.y = PANE_WIN_Y[i + 1];
				cell.y = float(i);
			}
		}
	}
	vec2 bar = max(tall ? PANE_BAR_TALL : PANE_BAR_WIN, px * 0.65);
	vec2 d = min(uv - lo, hi - uv) - bar;
	inside = min(d.x, d.y);
	return vec4(cell, clamp((uv - lo) / max(hi - lo, vec2(0.001)), 0.0, 1.0));
}
