shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
global uniform float v4_season;
global uniform float v4_wet;
global uniform float v4_wind;
global uniform float v4_dark;
uniform vec3 patrik;
uniform sampler2D dapples: filter_linear_mipmap,repeat_enable;
uniform float wind_gain=1.;
varying vec3 world;
varying float col;
varying float height;
varying float sunward;
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    height=VERTEX.y;
    sunward=clamp(dot(normalize(MODEL_NORMAL_MATRIX*NORMAL),vec3(-.44,.68,.57)),0.,1.);
    col=fract(dot(MODEL_MATRIX[3].xz,vec2(.227,.312)));
    float roll=sin(world.x*.36+world.z*.19-TIME*1.72)+.32*sin(world.z*1.7-TIME*2.7);
    VERTEX.xz+=vec2(.045,.018)*v4_wind*wind_gain*roll*smoothstep(1.1,3.8,VERTEX.y);
}
void fragment(){
    vec3 ray=world-patrik;
    vec3 look=INV_VIEW_MATRIX[2].xyz;
    float t=dot(ray,look);
    float keep=smoothstep(.57,1.58,length(ray-look*t));
    if(t>0. && t<55. && fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00583))))>keep) discard;
    vec3 c=COLOR.rgb;
    bool crown=c.g>c.r*1.04 && c.g>c.b;
    if(c.r>.7 && c.r>c.g*1.19)c*=vec3(1.29,1.04,.94);
    if(crown){
        vec2 surface=world.xz+world.y*vec2(.55,.34);
        vec3 tex=texture(dapples,surface*.63).rgb;
        float twig=tex.r*.71+tex.b*.29;
        float shade=smoothstep(.24,.76,twig);
        c*=mix(vec3(.39,.61,.57),vec3(.99+.17*col,1.19,.86),shade);
        // Anchor crown shading to the orchard, not the camera.
        float tips=smoothstep(1.68,3.54,height+.24*twig);
        c*=.64+.32*tips+.18*sunward;
        if(v4_season>1.5 && v4_season<2.5){
            vec3 leaf=mix(vec3(.26,.087,.052),vec3(.90,.44,.066),smoothstep(.11,.88,col+.35*(shade-.5)));
            c=mix(c,leaf*(.61+.28*tips+.21*sunward),.75);
        }
        if(v4_season>2.5)c=mix(c*vec3(.41,.37,.45),vec3(.76,.85,.98),.36+.56*shade);
        if(v4_season<.5) c=mix(c,vec3(1.,.765+.11*col,.81),smoothstep(.52,.67,twig)*.92);
    }else if(v4_season<.5 && c.r>.57){
        c=vec3(1.,.78+.12*col,.86);
    }
    if(v4_season>2.5 && c.r>c.g*1.35 && c.r>.57)discard;
    ALBEDO=c*(1.-.17*v4_wet);
    ROUGHNESS=(crown?.76:.6)-v4_wet*.29;
    EMISSION=c*(.049+.103*v4_dark);
}
