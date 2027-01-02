shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D face : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D chips : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D grit : filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color;
uniform float damp = 0.0;
varying vec3 world;
varying vec2 tile;
varying float top;
varying float wear;
#include "res://echo/footprint.gdshaderinc"
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	// BoxMesh spans one local unit, including on the curved parts of the path.
	tile = VERTEX.xz;
	top = NORMAL.y;
	wear = fract(dot(MODEL_MATRIX[3].xz, vec2(.732, .813)));
}
void fragment() {
	vec2 uv = world.xz * .65 + vec2(.32, .94) * world.y;
	vec3 sand = texture(face, uv).rgb;
	vec2 pore = texture(chips, uv).rg * 2. - 1.;
	float grain = texture(grit, uv).r;
	vec2 inset = .5 - abs(tile) + .015 * pore;
	float edge = min(inset.x, inset.y);
	float joint = 1. - smoothstep(.002, .055, edge);
	float bevel = smoothstep(.44, .49, .5 - edge);
	vec2 lip = sign(tile) * smoothstep(vec2(.435), vec2(.508), .5 - inset);
	vec3 raised = mat3(VIEW_MATRIX) * vec3(pore.x, 0., pore.y);
	vec3 tilt = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * vec3(lip.x, 0., lip.y);
	NORMAL = normalize(NORMAL + max(0.,top) * (.36 * raised + 1.36 * tilt));
	float soot = 1. - smoothstep(1.35, 2.38, length(world.xz));
	float patina = smoothstep(.48, .85, grain + .18 * wear);
	vec3 stone = sand * tint * (.86 + .27 * wear);
	stone *= mix(vec3(1.), vec3(.63,.82,.59), patina * joint);
	stone *= (1. - .33 * joint - .23 * soot) * (.72 + .28 * max(0.,top));
	ALBEDO = stone * (1. - .25 * damp);
	ROUGHNESS = clamp(.43 + .46 * grain - .14 * bevel - .32 * damp, .24, .96);
	SPECULAR = .28 + .24 * damp;
    ALBEDO*=contact_shade(world);
}
