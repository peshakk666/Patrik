shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
float hash(vec2 p){return fract(sin(dot(p,vec2(57.28,93.49)))*3721.57);}
float field(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void fragment(){
 vec2 uv=vec2(UV.x*2.-1.,1.-UV.y);
 vec2 p=uv*vec2(5.,4.)-vec2(0.,TIME*2.9);
 float noise=.55*field(p)+.28*field(p*2.1)+.17*field(p*4.3);
 float x=abs(uv.x+.14*sin(uv.y*8.-TIME*3.)*uv.y+(noise-.5)*.49);
 float d=(.79-x-.77*uv.y)+.94*(noise-.58);
 float a=smoothstep(-.05,.065,d)*smoothstep(0.,.075,uv.y)*(1.-smoothstep(.76,1.,uv.y));
 ALBEDO=mix(vec3(1.,.108,.008),vec3(1.,.88,.22),smoothstep(.08,.6,d))*1.65;
 ALPHA=a*.79;
}
