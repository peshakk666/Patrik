shader_type spatial;
render_mode cull_disabled;
uniform sampler2D face : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D chips : hint_normal, repeat_enable, filter_linear_mipmap;
uniform vec3 observer=vec3(5000.);
uniform vec3 tint:source_color;
uniform float span;
varying vec3 world;
varying vec3 up;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec3 ray=INV_VIEW_MATRIX[2].xyz;
	vec3 d=world-observer;
	float grain=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00583))));
	float hole=length(cross(d,ray));
	if(length(observer)<5.) hole=min(hole,length(cross(world-vec3(.3,1.,1.),ray))*.48);
	if(dot(d,ray)>.42 && dot(d,ray)<35. && grain>smoothstep(1.34,2.77,hole))discard;
	vec3 n=normalize(up);
	vec3 w=pow(abs(n),vec3(4.));
	w/=max(dot(w,vec3(1.)),.001);
	vec3 p=world*span;
	vec2 uv=vec2(dot(p.xz,vec2(.76,.71)),p.y);
	vec3 brick=texture(face,p.xy).rgb*w.z+texture(face,p.zy).rgb*w.x+texture(face,p.xz).rgb*w.y;
	float runoff=smoothstep(.68,.92,sin(uv.x*13.+.22*sin(uv.y*3.))*.6+.29*sin(uv.x*29.)+.22*cos(uv.y*3.));
	ALBEDO=brick*tint*mix(vec3(1.),vec3(.48,.62,.48),runoff);
	float foot=1.-smoothstep(.08,1.42,world.y+.16*sin(uv.x*3.1));
	ALBEDO*=mix(vec3(1.),vec3(.65,.78,.67),foot*(.59+.4*runoff));
	ROUGHNESS=.86-.32*runoff;
	vec3 grain_n=texture(chips,uv).rgb*2.-1.;
	vec3 t=normalize(cross(n,abs(n.y)>.94?vec3(1.,0.,0.):vec3(0.,1.,0.)));
	NORMAL=normalize((VIEW_MATRIX*vec4(n+.46*(t*grain_n.x+cross(n,t)*grain_n.y),0.)).xyz);
}
