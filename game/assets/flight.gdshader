shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform bool bird=false;
varying vec3 tint;
void vertex(){
    vec3 anchor=MODEL_MATRIX[3].xyz;
    float wave=sin(TIME*(bird?8.0:21.0)+anchor.x*.31+anchor.z*.28);
    VERTEX.y+=abs(VERTEX.x)*wave*(bird?.65:1.0);
    VERTEX.x*=1.0-abs(wave)*.27;
    tint=COLOR.rgb;
}
void fragment(){ ALBEDO=tint; ROUGHNESS=.85; }
