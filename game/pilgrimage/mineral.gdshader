shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform vec3 mineral : source_color;
varying vec3 coord;
void vertex(){coord=VERTEX;}
void fragment(){
 vec3 n=normalize(NORMAL);
 float rim=pow(1.-abs(dot(n,VIEW)),2.8);
 float tip=COLOR.g;
 float band=sin(dot(coord,vec3(3.21,6.4,1.3))+2.*cos(coord.x*3.)+TIME*.48);
 float seam=pow(max(0.,band),24.);
 float glint=pow(abs(dot(n,normalize(vec3(.48,.72,.44)))),10.);
 vec3 tint=mix(mineral*vec3(.39,.48,.65),mineral*1.22,COLOR.r);
 vec3 core=mix(tint,vec3(.92,.99,1.),.26*tip+seam*.21+rim*.36);
 ALBEDO=core;
 METALLIC=.19;
 ROUGHNESS=.18;
 EMISSION=core*(.29+COLOR.r*.47+tip*.33+.14*sin(TIME*1.1+coord.y*1.3))+vec3(.84,.94,1.)*(glint*.68+rim*.39);
}
