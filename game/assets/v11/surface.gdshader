shader_type spatial;
render_mode cull_disabled, diffuse_burley;
global uniform float v4_season;
global uniform float v4_wet;
uniform sampler2D skin : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform bool roof = false;
uniform bool sheet_metal = false;
varying float upward;
void vertex() {
	upward = clamp(normalize(MODEL_NORMAL_MATRIX * NORMAL).y, 0.0, 1.0);
}
void fragment() {
	vec3 base = texture(skin,UV).rgb * tint.rgb;
	float luma=dot(base,vec3(.30,.58,.12));
	base=mix(base,vec3(luma),.54)*(roof?vec3(.51,.48,.78):vec3(.79,.82,.96));
	base+=vec3(.029,.013,.046);
	float snow = roof && v4_season > 2.5 ? smoothstep(.3,.84,upward) * .85 : .0;
	ALBEDO = mix(base * (1.-.13*v4_wet),vec3(.87,.91,.92),snow);
	NORMAL_MAP = texture(relief,UV).rgb;
	NORMAL_MAP_DEPTH = mix(.74,.18,snow);
	ROUGHNESS = mix(sheet_metal ? .61 : .93,.50,v4_wet);
	METALLIC = sheet_metal ? .38*(1.-snow) : .0;
}
