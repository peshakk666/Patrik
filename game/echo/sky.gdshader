shader_type sky;
uniform vec3 horizon : source_color = vec3(.73,.49,.59);
uniform vec3 zenith : source_color = vec3(.09,.08,.23);
uniform vec3 lunar = vec3(.86,.53,-.075);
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
 c=mix(c,c*.38+zenith*.3,smoothstep(.4,.8,clouds)*.76);
 vec2 s=p*110.;
 c+=vec3(.97,.79,.64)*night*step(.986,hash(floor(s)))*smoothstep(.13,0.,length(fract(s)-.5))*smoothstep(.07,.28,h);
 float aurora=exp(-abs(h-.59-.078*sin(p.y*4.+TIME*.18))*14.);
 c+=vec3(.014,.093,.074)*aurora*night*noise(p*vec2(5.,40.)+TIME*.07);
 float moon=length(d-normalize(lunar));
 c+=vec3(.76,.83,1.)*(.024/(moon+.03)+smoothstep(.064,.061,moon)*(.55+noise(p*45.)*.68))*night;
 COLOR=mix(zenith*.46,c,smoothstep(-.19,.014,d.y));
}
