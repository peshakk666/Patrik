shader_type spatial;
render_mode cull_disabled,unshaded,fog_disabled;
varying vec3 world;
void vertex(){
	world=VERTEX;
}
void fragment(){
	vec2 p=world.xz*.023;
	float patch=sin(1.71*p.x+cos(p.y*3.67))*cos(p.y*2.7+.61*sin(p.x*3.));
	float mist=clamp(.24+length(world.xz)*.0011+.094*sin(p.x+p.y)+.08*patch,.03,.87);
	vec3 field=vec3(.108,.177,.169)+COLOR.rgb*(.28+patch*.22);
	ALBEDO=mix(field,vec3(.278,.298,.408),mist);
}
