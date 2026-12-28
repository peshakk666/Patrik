shader_type spatial;
render_mode cull_disabled, diffuse_burley;
global uniform float v4_season;
global uniform float v4_wind;
uniform bool evergreen=false;
uniform bool flowering=false;
uniform bool rigid=false;
uniform bool tree_crown=false;
uniform bool cloth=false;
uniform int crop_kind=0;
varying vec3 tint;
void vertex(){
    vec3 origin=MODEL_MATRIX[3].xyz;
    if(crop_kind>0){VERTEX.y*=v4_season>2.5?.09:(v4_season<.5?.52:1.0); }
    float sway=sin(TIME*1.65+origin.x*.13+origin.z*.17)+.35*sin(TIME*2.7+origin.z*.2);
    float bend=tree_crown?clamp((VERTEX.y+2.0)*.20,0.,1.0):clamp(VERTEX.y*VERTEX.y,0.,2.0);
    if(!rigid){VERTEX.x+=sway*v4_wind*.14*bend;
    VERTEX.z+=cos(TIME*1.3+origin.x*.1)*v4_wind*.10*bend;}
    if(cloth && abs(VERTEX.x)<.60 && VERTEX.y>1.0 && VERTEX.y<1.47){
        float hanging=clamp((1.47-VERTEX.y)/.44,0.,1.);
        VERTEX.z+=sin(TIME*3.0+VERTEX.x*10.0+origin.x*.1)*v4_wind*.13*hanging;
    }
    tint=COLOR.rgb;
}
void fragment(){
    vec3 c=tint;
    if(tree_crown){c=mix(c,vec3(dot(c,vec3(.25,.62,.13))),.17)*vec3(.76,.83,.80);}
    if(v4_season<.5){c*=vec3(1.02,1.10,.88);}
    if(!rigid && !flowering && !evergreen && v4_season>1.5 && v4_season<2.5){c=mix(c,c*vec3(2.2,.83,.30),.84);}
    if(v4_season>2.5 && !rigid){c=mix(c,vec3(.73,.82,.83),flowering?.70:.54);}
    if(crop_kind>0 && v4_season>1.5 && v4_season<2.5){c=mix(c,vec3(.69,.49,.21),.47);}
    ALBEDO=c*vec3(.54,.84,.91)+vec3(.019,.011,.036);ROUGHNESS=.95;
}
