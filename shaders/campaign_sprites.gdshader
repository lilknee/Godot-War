shader_type canvas_item;
render_mode blend_mix, unshaded;







uniform vec2 grid = vec2(2.0, 2.0);




uniform float grow_far = 0.0;
global uniform float campaign_zoom;
global uniform float campaign_night;
uniform vec2 lamp = vec2(6720.0, 4480.0);
uniform float lamp_r = 9000.0;
uniform float lamp_k = 0.22;


instance uniform vec2 origin = vec2(0.0);

varying vec2 fp;

void vertex() {
	UV = (UV + INSTANCE_CUSTOM.xy) / grid;
	VERTEX *= 1.0 + grow_far * clamp((campaign_zoom - 1800.0) / 5600.0, 0.0, 1.0);

	fp = origin + VERTEX;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 col = c.rgb * COLOR.rgb;
	float ld = length(fp - lamp) / lamp_r;
	col *= 1.0 - lamp_k * smoothstep(0.25, 1.0, ld);
	col = mix(col, col * vec3(0.30, 0.36, 0.52), campaign_night * campaign_night);
	COLOR = vec4(col, c.a * COLOR.a);
}
