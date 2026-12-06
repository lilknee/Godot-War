shader_type spatial;
render_mode cull_back;






uniform vec3 team_color : source_color = vec3(0.06, 0.29, 0.85);
uniform float commissioning : hint_range(0.0, 1.0) = 1.0;
varying vec3 surface_pos;

float hash3(vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}
float noise3(vec3 p) {
    vec3 i = floor(p), f = fract(p);
    f = f*f*(3.0-2.0*f);
    return mix(mix(mix(hash3(i), hash3(i+vec3(1,0,0)), f.x),
                   mix(hash3(i+vec3(0,1,0)), hash3(i+vec3(1,1,0)), f.x), f.y),
               mix(mix(hash3(i+vec3(0,0,1)), hash3(i+vec3(1,0,1)), f.x),
                   mix(hash3(i+vec3(0,1,1)), hash3(i+vec3(1,1,1)), f.x), f.y), f.z);
}
void vertex() { surface_pos = VERTEX; }
void fragment() {
    vec3 col = COLOR.rgb;
    float blue = step(col.r * 2.0 + 0.04, col.b) * step(col.g, col.b * 0.65);
    float lamp = step(0.3, col.g) * step(col.r * 4.0, col.b) * step(0.7, col.b);
    col = mix(pow(col,vec3(1.45)), team_color * (0.8 + col.b * 0.2), blue * (1.0-lamp));
    float grain = noise3(surface_pos * 12.0);
    float mottle = noise3(surface_pos * 2.2);
    float streak = noise3(surface_pos * vec3(8.0,0.28,8.0));
    float weather = 0.77 + grain * 0.1 + mottle * 0.16;
    col *= weather * mix(0.76,1.0,smoothstep(0.22,0.62,streak));
    ALBEDO = col;
    ROUGHNESS = mix(0.68,0.92,grain);
    METALLIC = 0.13;
    EMISSION = mix(team_color,vec3(0.08,0.65,1.0),0.55) * lamp * commissioning * 3.0;
}
