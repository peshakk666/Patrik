shader_type spatial;
render_mode cull_disabled;
global uniform float v4_dark;
uniform sampler2D day_tex:source_color,filter_linear_mipmap;
uniform sampler2D night_tex:source_color,filter_linear_mipmap;
varying float lamp;
void vertex(){
	// Stable differences between panes even when they share one MultiMesh.
	vec2 cell=floor(MODEL_MATRIX[3].xz/3.0);
	lamp=fract(sin(dot(cell,vec2(12.9898,78.233)))*43758.5453);
}
void fragment(){
	float lit=smoothstep(.18+.43*lamp,.65+.33*lamp,v4_dark)*mix(.38,1.,lamp);
	vec3 day=texture(day_tex,UV).rgb;
	vec3 night=texture(night_tex,UV).rgb;
	ALBEDO=mix(day,night,lit);
	EMISSION=night*lit*(lamp<.42?vec3(.42,1.53,1.9):vec3(1.75,1.01,.44));
	ROUGHNESS=.75;
}
