shader_type spatial;
render_mode cull_disabled;
uniform sampler2D stone : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D grain : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D pores : repeat_enable, filter_linear_mipmap;
uniform vec3 observer = vec3(5000.);
uniform bool close_up = true;
varying vec3 world;
varying vec3 slope;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	slope=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec3 ray=INV_VIEW_MATRIX[2].xyz;
	vec3 d=world-observer;
	float dist=length(cross(ray,d));
	float rim=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00583))));
	float dt=dot(ray,d);
	if(dt>.34 && dt<38. && rim>smoothstep(1.02,3.8,dist-.042*dt)) discard;
	vec3 n=normalize(slope);
	vec3 w=pow(abs(n),vec3(4.));
	w/=max(dot(w,vec3(1.)),0.001);
	vec3 p=world*0.16;
	p.y+=0.049*sin(p.x*1.6+p.z)+0.01*sin(p.z*8.);
	vec3 tex=texture(stone,p.zy).rgb*w.x+texture(stone,p.xz).rgb*w.y+texture(stone,p.xy).rgb*w.z;
	float band=sin(14.*p.y+0.37*sin(33.*p.y)+0.5*sin(7.*p.x+p.z));
	float moss=smoothstep(.35,.91,n.y+.16*sin(p.z+3.*p.x)+.14*sin(7.*p.z+p.y));
	vec2 uv=vec2(p.x+p.z,p.y+p.z*w.y);
	vec3 arm=texture(pores,uv).rgb;
	float shell=close_up ? sin(p.y*58.+2.7*sin(p.z*3.+p.x)+tex.g*4.) : 0.;
	float reef=sin(3.41*p.y+.45*sin(p.x*3.)+arm.r);
	vec3 chalk=mix(vec3(1.55,1.22,.91),vec3(1.92,1.74,1.42),.52+.46*reef);
	chalk*=1.+.059*shell-.17*smoothstep(.88,1.,shell)*smoothstep(.36,.83,band);
	float seam=smoothstep(.72,.99,band)*smoothstep(.18,.61,arm.g);
	// Sandstone beds and damp pockets remain in world space across all facets.
	float sediment=smoothstep(.38,.94,arm.g+.13*band);
	float wash=smoothstep(.44,.84,tex.g+.33*reef+.17*arm.r);
	chalk*=mix(vec3(.86,.78,.70),vec3(1.09,1.05,1.02),sediment);
	chalk*=mix(vec3(1.),vec3(.81,.88,.84),wash);
	moss*=.62+.38*sediment;
	vec3 hue=mix(chalk,vec3(.39,.65,.38),clamp(moss+seam*.31,0.,1.));
	hue*=1.-.17*seam;
	ALBEDO=tex*hue*mix(.72,1.,arm.r)*(1.+.085*band-.16*smoothstep(.92,1.,band))*COLOR.rgb;
	EMISSION=vec3(.011,.013,.022)*(.56+.44*tex.r);
	ROUGHNESS=clamp(arm.g,.56,1.);
	AO=arm.r;
	if(close_up && length(d)<65.){
		vec3 b=texture(grain,uv*1.6).rgb*2.-1.;
		vec3 t=normalize(cross(n,abs(n.y)>.94?vec3(1.,0.,0.):vec3(0.,1.,0.)));
		NORMAL=normalize((VIEW_MATRIX*vec4(n+.37*(t*b.x+cross(n,t)*b.y),0.)).xyz);
	}
}
