shader_type spatial;
render_mode cull_disabled, diffuse_burley;
global uniform float v4_season;
global uniform float v4_wind;
varying vec3 tint;
void vertex(){
    vec3 pos=MODEL_MATRIX[3].xyz;
    float sway=sin(TIME*1.8+pos.x*.42+pos.z*.29);
    VERTEX.x+=sway*VERTEX.y*VERTEX.y*.65*v4_wind;
    VERTEX.z+=cos(TIME*1.5+pos.z*.22)*VERTEX.y*.08*v4_wind;
    tint=COLOR.rgb;
}
void fragment(){vec3 c=tint;if(v4_season>1.5 && v4_season<2.5){c*=vec3(1.55,.88,.48);}if(v4_season>2.5){c=mix(c,vec3(.77,.85,.85),.8);}ALBEDO=c; ROUGHNESS=1.;}
