
















varying flat vec4 spark;





instance uniform float shower_t = 0.0;

void vertex() {
	spark = INSTANCE_CUSTOM;



	vec3 sx = vec3(length(MODEL_MATRIX[0].xyz),
			length(MODEL_MATRIX[1].xyz),
			length(MODEL_MATRIX[2].xyz));
	float life_inv = sx.z / max(sx.x, 1e-6);
	spark.x = clamp(shower_t * life_inv + spark.x, 0.0, 1.0);


	sx.z = sx.x;




	vec3 up = MODEL_MATRIX[1].xyz;
	float al = length(up);
	up = al > 1e-5 ? up / al : vec3(0.0, 1.0, 0.0);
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




	float world_per_px = (2.0 / max(PROJECTION_MATRIX[0][0], 1e-6))
			/ max(VIEWPORT_SIZE.x, 1.0);
	float want = min_px * world_per_px;
	float grow = clamp(want / max(sx.x, 1e-5), 1.0, min_px_max);
	sx.x *= grow;
	sx.z *= grow;

	mat4 basis = mat4(vec4(r, 0.0), vec4(up, 0.0), vec4(f, 0.0), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * basis * mat4(
		vec4(sx.x, 0.0, 0.0, 0.0),
		vec4(0.0, sx.y, 0.0, 0.0),
		vec4(0.0, 0.0, sx.z, 0.0),
		vec4(0.0, 0.0, 0.0, 1.0));
}
