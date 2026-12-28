shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform vec3 tint : source_color;
varying float strength;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	strength=.92+.08*sin(TIME*3.+dot(p.xz,vec2(.21,.62)));
	MODELVIEW_MATRIX=mat4(vec4(1.,0.,0.,0.),vec4(0.,1.,0.,0.),vec4(0.,0.,1.,0.),VIEW_MATRIX*vec4(p,1.));
}
void fragment(){
	vec2 d=UV-.5;
	float r=length(d)*2.;
	ALBEDO=tint;
	ALPHA=strength*(.22*exp(-5.*r*r)+.49*exp(-13.*r))*(1.-smoothstep(.72,1.,r));
}
