shader_type canvas_item;
uniform float edge=0.;
void fragment(){
 vec2 uv=UV;
 vec3 src=texture(TEXTURE,uv).rgb;
 float night=smoothstep(.57,1.,uv.y);
 float left=1.-smoothstep(.15,.55,uv.x);
 float glow=0.;
 for(int i=1;i<=3;i++){
  float f=float(i);
  vec2 q=uv*vec2(16.,10.)*f+vec2(.09*sin(TIME*.32+f+uv.y*5.),TIME*.1);
  vec2 id=floor(q);
  vec2 seed=fract(sin(vec2(dot(id,vec2(53.3,25.9)),dot(id,vec2(4.3,91.2))))*2341.21);
  float d=distance(fract(q),seed*.8+.1);
  glow+=exp(-1500.*d*d)*smoothstep(.76,1.,seed.x)*(.55+.4*sin(TIME*1.6+seed.y*42.));
 }
 vec3 ink=vec3(.023,.037,.087);
 float shade=mix(.82*left+.62*night,.49+.47*night,edge);
 COLOR=vec4(mix(src,ink,clamp(shade,0.,.935))+glow*vec3(1.,.79,.44),1.);
}
