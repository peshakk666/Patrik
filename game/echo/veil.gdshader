shader_type canvas_item;
uniform float title=1.;
void fragment(){
 float fade=1.-smoothstep(.15,.55,UV.x);
 float edge=pow(length((UV-.5)*vec2(1.19,1.38)),3.);
 COLOR=vec4(.023,.037,.095,clamp(fade*.816*title+edge*.72+smoothstep(.87,1.,UV.y)*.45,0.,.965));
}
