shader_type spatial;
render_mode diffuse_burley;
uniform vec4 dye : source_color = vec4(0.3,0.5,0.4,1.0);
uniform int pattern = 0;
varying vec3 local_pos;
void vertex(){ local_pos=VERTEX; }
void fragment(){
	vec2 p=local_pos.xy*vec2(11.,12.);
	vec2 footprint=max(fwidth(p),vec2(.005));
	vec2 stripe=(1.-smoothstep(vec2(.08)-min(footprint,vec2(.075)),vec2(.16)+footprint,abs(fract(p)-.5))) * (1.-smoothstep(vec2(.15),vec2(.7),footprint));
	float ink=pattern==2 ? .18*stripe.x+.18*stripe.y : (pattern==1 ? .3*stripe.y : .0);
	ALBEDO=dye.rgb*(1.-ink);
	ROUGHNESS=.94;
}
