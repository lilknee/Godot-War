



















shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

const float SHOULDER = 0.031;
const float WRIST = 0.24;

const float HINGE_Y = 0.011;


uniform float underside : hint_range(0.3, 1.0) = 0.85;

vec2 bd_turn(vec2 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(p.x * c - p.y * s, p.x * s + p.y * c);
}

void vertex() {
	if (UV.x > 0.5) {
		float age = INSTANCE_CUSTOM.x - INSTANCE_CUSTOM.z;
		float hz = floor(INSTANCE_CUSTOM.y) * 0.1;
		float seed = fract(INSTANCE_CUSTOM.y);
		float drive = COLOR.a;
		float ph = TAU * hz * age + seed * TAU;
		float amp = mix(0.1, 0.95, drive);
		float held = mix(0.16, 0.04, drive);
		float arm = sin(ph) * amp + held;
		float hand = sin(ph - 0.75) * amp * 0.45;

		float fold = clamp(-cos(ph), 0.0, 1.0) * 0.28 * drive;
		float side = sign(VERTEX.x);
		float d = abs(VERTEX.x) - SHOULDER;
		vec2 p = vec2(d, VERTEX.y - HINGE_Y);
		vec2 n = vec2(NORMAL.x * side, NORMAL.y);
		float e = WRIST - SHOULDER;
		if (d > e) {
			vec2 o = vec2((p.x - e) * (1.0 - fold), p.y);
			o = bd_turn(o, hand - fold * 0.6);
			p = vec2(e, 0.0) + o;
			n = bd_turn(n, hand - fold * 0.6);
		}
		p = bd_turn(p, arm);
		n = bd_turn(n, arm);
		VERTEX.x = side * (SHOULDER + p.x);
		VERTEX.y = p.y + HINGE_Y;
		NORMAL.x = n.x * side;
		NORMAL.y = n.y;
	}
}

void fragment() {

	ALBEDO = COLOR.rgb * (FRONT_FACING ? 1.0 : underside);
	ROUGHNESS = 0.72;
	SPECULAR = 0.32;
}
