shader_type sky;
uniform vec3 horizon : source_color = vec3(.73,.49,.59);
uniform vec3 zenith : source_color = vec3(.09,.08,.23);
uniform vec3 lunar = vec3(.86,.53,-.075);
uniform float moon_age;
uniform float clouds_bias;
uniform float reveal;
uniform bool quiet;
uniform float night = .8;
float hash(vec2 p){return fract(sin(dot(mod(p,1024.),vec2(41.123,71.17)))*41258.54);}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void sky(){
 vec3 d=EYEDIR;
 float h=max(.0,d.y);
 vec3 c=mix(horizon,zenith,smoothstep(0.,.86,pow(h,.69)));
 vec2 p=d.xz/(h+.15);
 float clouds=noise(p*vec2(2.,3.)+TIME*.004)*.54+.28*noise(p*6.-TIME*.007)+.18*noise(p*18.);
 c=mix(c,c*.38+zenith*.3,smoothstep(.4,.8,clouds+clouds_bias)*.76);
 vec2 s=p*110.;
 c+=vec3(.97,.79,.64)*night*step(.986,hash(floor(s)))*smoothstep(.13,0.,length(fract(s)-.5))*smoothstep(.07,.28,h);
 float aurora=exp(-abs(h-.59-.078*sin(p.y*4.+TIME*.18))*14.);
 c+=vec3(.014,.093,.074)*aurora*night*noise(p*vec2(5.,40.)+TIME*.07);
 float band=abs(d.y-.48+.43*d.x-.19*d.z);
 float nebula=exp(-band*band*35.)*noise(p*5.2)*noise(p*18.);
 c+=mix(vec3(.10,.19,.21),vec3(.23,.14,.29),noise(p*3.1))*nebula*night;
 if(!quiet){
   float fly=fract(TIME/41.);
   vec2 path=vec2(d.x+1.12-fly*29.,d.y-.78+fly*12.);
   c+=vec3(.72,.86,1.)*night*exp(-abs(path.y+.414*path.x)*611.-abs(path.x)*17.)*step(.0,d.z);
   c+=vec3(.6,.9,1.)*smoothstep(.034,0.,length(fract(s*1.52)-.5))*step(.985,hash(floor(s*1.52)))*(.5+.43*sin(TIME*1.7+s.x))*night;
 }
 c+=vec3(.05,.13,.084)*reveal*aurora;
 float moon=length(d-normalize(lunar));
 c+=vec3(.76,.83,1.)*(.024/(moon+.03)+smoothstep(.064,.061,moon)*(.55+noise(p*45.)*.68)*smoothstep(.058,.063,length(d-normalize(lunar+vec3(.01,.012,.09+.041*cos(moon_age))))))*night;
 // Distant, layered ridges. Clouds fade into the horizon rather than stretching below it.
 vec2 az=normalize(d.xz+vec2(.0001));
 vec3 haze=mix(horizon,vec3(.23,.32,.49),.43);
 c=mix(haze,c,smoothstep(-.01,.115,d.y));
 for(int i=0;i<5;i++){
   float k=float(i);
   vec2 xy=az*(4.+k*1.6)+k*5.;
   float ridge=.073-.061*k+.091*(noise(xy)-.5)+.043*(noise(xy*3.1)-.5);
   ridge+=.018*noise(xy*11.)+.011*noise(xy*49.);
   vec3 tint=mix(haze,vec3(.064,.103,.155),.28+k*.154);
   tint+=.042*(noise(az*29.+d.y*4.)-.5);
   c=mix(c,tint*(.93+.07*cos((ridge-d.y)*31.)),1.-smoothstep(ridge-.002,ridge+.001,d.y));
 }
 COLOR=c;
}
