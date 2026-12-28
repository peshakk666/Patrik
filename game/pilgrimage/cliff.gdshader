shader_type spatial;
render_mode cull_disabled;
uniform sampler2D rock : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D moss : source_color,filter_linear_mipmap,repeat_enable;
varying vec3 p;
varying vec3 n;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec3 w=pow(abs(n),vec3(4.));
 w/=dot(w,vec3(1.));
 vec3 q=p*.24;
 vec3 stone=texture(rock,q.zy).rgb*w.x+texture(rock,q.xz).rgb*w.y+texture(rock,q.xy).rgb*w.z;
 float scar=p.y*.86+.09*sin(p.x*1.2)+.18*cos(p.z*.71)+stone.r*.2;
 float stratum=.89+.14*sin(scar*3.1)-.19*pow(abs(sin(scar*6.2)),17.);
 vec3 lichen=texture(moss,q.xz*.61+q.y*.37).rgb;
 float growth=smoothstep(.27,.88,n.y*.76+lichen.g*.32+sin(scar)*.09);
 vec3 ochre=mix(vec3(.72,.72,.91),vec3(1.36,1.02,.72),.52+.44*sin(scar*.81+stone.g*1.9));
 ALBEDO=mix(stone*ochre*stratum,lichen*vec3(.43,.59,.32),growth);
 ROUGHNESS=.91;
}
