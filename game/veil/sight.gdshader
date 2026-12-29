shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform float amount;
uniform float power;
uniform int detail;
uniform float motion;
float luma(vec3 x){return dot(x,vec3(.255,.65,.095));}
void fragment(){
 vec2 uv=SCREEN_UV;
 vec3 c=texture(screen,uv).rgb;
 float l=luma(c);
 vec3 mist=mix(vec3(.055,.056,.152),vec3(.38,.28,.59),smoothstep(.0,.48,l));
 mist=mix(mist,vec3(.64,.94,.87),smoothstep(.33,.9,l));
 float gold=smoothstep(.04,.31,c.r-c.b);
 vec3 tint=mix(mist,vec3(1.,.73,.27)*(.26+1.15*l),gold);
 tint=mix(tint,c*.78+vec3(.11,.18,.23),smoothstep(.035,.31,c.b-c.r));
 float edge=0.;
 if(detail>0){
   vec2 px=SCREEN_PIXEL_SIZE*1.35;
   float x=luma(texture(screen,uv+vec2(px.x,0.)).rgb);
   float y=luma(texture(screen,uv+vec2(0.,px.y)).rgb);
   edge=length(vec2(x,y)-l);
   if(detail>1){
     edge=.65*edge+.35*length(vec2(luma(texture(screen,uv-vec2(px.x,0.)).rgb),luma(texture(screen,uv-vec2(0.,px.y)).rgb))-l);
   }
 }
 if(detail>2){
   vec3 bloom=texture(screen,uv+vec2(3.,3.)*SCREEN_PIXEL_SIZE).rgb;
   bloom+=texture(screen,uv-vec2(3.,3.)*SCREEN_PIXEL_SIZE).rgb;
   tint+=max(bloom-vec3(1.39),vec3(0.))*.15*power;
 }
 float ring=length((uv-.5)*vec2(1.6,1.));
 float wave=sin(12.*ring-1.6*TIME*motion+sin(uv.x*9.));
 tint+=power*(smoothstep(.06,.32,edge)*vec3(.10,.34,.28)+vec3(.012,.036,.035)*wave+vec3(.12,.15,.13)*exp(-9.*ring));
 COLOR=vec4(mix(c,tint,amount*.82),1.);
}
