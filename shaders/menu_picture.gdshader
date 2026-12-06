shader_type canvas_item;








uniform float zoom = 1.0;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {


	COLOR = texture(TEXTURE, (UV - 0.5) / zoom + 0.5) * tint;
}
