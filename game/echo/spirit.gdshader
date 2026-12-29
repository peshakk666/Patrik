shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
uniform vec3 fabric : source_color;
uniform vec3 aura : source_color;
uniform float phase;
global uniform float vi_breath;
varying float h;
void vertex(){
	h=VERTEX.y;
	float t=TIME*1.52+phase;
	VERTEX.xz+=vec2(sin(t+VERTEX.z*5.),cos(t+VERTEX.x*6.))*(1.-smoothstep(.0,1.1,h))*.054;
}
void fragment(){
	vec3 n=FRONT_FACING?NORMAL:-NORMAL;
	float rim=pow(1.-abs(dot(n,VIEW)),2.65);
	float hem=(1.-smoothstep(.05,.69,h));
	float edge=COLOR.r;
	ALBEDO=fabric*(.7+COLOR.g*.45);
	EMISSION=aura*(rim*.49+hem*.48+edge*1.3+.059);
	EMISSION+=aura*(.17+rim*1.46)*vi_breath*(.86+.14*cos(h*12.+phase));
	ALPHA=mix(.25,.91,smoothstep(.03,.46,h))+.08*rim;
	ROUGHNESS=.66;
	NORMAL=n;
}
