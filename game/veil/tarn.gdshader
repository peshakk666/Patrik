shader_type spatial;
render_mode cull_disabled;
uniform float rain;
uniform float sight;
uniform int quality;
uniform vec3 foot;
uniform float step_time;
varying vec3 world;
varying vec2 point;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 point=VERTEX.xz*2.;
}
float rings(vec2 p,float t){
 float r=length(p);
 return sin(58.*(r-t))*(1.-smoothstep(.0,.21,abs(r-t)))*(1.-smoothstep(.55,1.1,t));
}
void fragment(){
 vec2 p=point;
 vec3 eye=INV_VIEW_MATRIX[2].xyz;
 float wave=.024*sin(7.*p.y+TIME)*sin(11.*p.x-TIME*.71);
 float ripples=rings(world.xz-foot.xz,step_time);
 if(quality>0){
   vec2 cells=world.xz*2.;
   float t=fract(TIME*1.1+fract(dot(floor(cells),vec2(.714,.393))));
   ripples+=rain*rings(fract(cells)-.5,t*.7)*(1.-t);
 }
 vec2 q=p+.023*ripples+wave;
 vec3 c=mix(vec3(.026,.11,.21),vec3(.09,.47,.47),smoothstep(.43,1.,length(q)));
 // Inverted silhouettes drawn in the surface plane. The lantern aligns only on one bank.
 q.x+=eye.x*.29;
 q.y+=eye.z*.24;
 for(int i=0;i<3;i++){
    float offset=float(i-1)*.39;
    float base=i==1 ? .33 : .56;
    float width=i==1 ? .073 : .112;
    float d=abs(q.x-offset);
    float tower=(1.-smoothstep(width,width+.016,d))*step(-base,q.y)*step(q.y,.43);
    c=mix(c,vec3(.021,.043,.115),tower*(i==1? smoothstep(.47,.95,eye.z)*.89 : .86));
    if(i==1) c+=vec3(.88,.55,.16)*exp(-23.*length(vec2(q.x,q.y+base)));
 }
 c+=vec3(.45,.85,.82)*(.024*abs(ripples)+sight*.28*exp(-47.*abs(length(q)-.71)));
 if(quality>1)c+=vec3(.25,.33,.41)*pow(abs(cos(q.y*32.+sin(q.x*28.)+TIME)),24.)*.25;
 if(quality>2)c+=vec3(.045,.054,.072)*sin(q.x*51.+sin(q.y*32.)+TIME*1.4);
 ALBEDO=c;
 EMISSION=c*(.37+sight*.47);
 NORMAL=normalize(NORMAL+vec3(wave,ripples*.074,.02));
 ROUGHNESS=.14;
}
