shader_type spatial;
render_mode cull_disabled,unshaded,fog_disabled;
uniform bool crown=false;
varying vec3 world;
varying vec3 facing;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facing=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec2 p=world.xz*.023;
	float patch=sin(1.71*p.x+cos(p.y*3.67))*cos(p.y*2.7+.61*sin(p.x*3.));
	float mist=clamp(.24+length(world.xz)*.0011+.094*sin(p.x+p.y)+.08*patch,.03,.87);
	float detail=sin(world.z*.31+cos(world.x*.21))*cos(world.x*.24+world.z*.079);
	vec3 field=vec3(.07,.105,.095)+COLOR.rgb*(.25+patch*.22+.09*detail);
	field=mix(field,vec3(.105,.103,.119)+vec3(.025*detail),1.-smoothstep(34.,107.,length(world.xz)));
	if(crown)field=vec3(.031,.084,.072)*(.89+.41*facing.x+detail*.24);
	mist*=.61+.35*smoothstep(82.,450.,length(world.xz));
	ALBEDO=mix(field,vec3(.24,.23,.31),mist);
}
