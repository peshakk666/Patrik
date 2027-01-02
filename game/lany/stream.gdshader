shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
uniform float flow=1.;
uniform float detail=1.;
global uniform float v4_dark;
global uniform float v4_wet;
varying vec3 world;
void vertex(){world=VERTEX;}
void fragment(){
    float t=TIME*flow;
    float rapid=UV2.x;
    float depth=1.-abs(UV.x);
    float d=UV.y-t*(1.15+rapid*1.35);
    float ribbon=sin(UV.x*18.+1.2*sin(d*2.+UV.x*5.));
    float shear=UV.x*11.+1.5*sin(d*1.72+3.*UV.x)+sin(d*3.-UV.x*4.);
    float waves=sin(d*4.+shear+ribbon)+.53*sin(d*11.+3.*shear-t);
    // Average ripples before they become thinner than a pixel.
    float fine=1.-smoothstep(.85,3.2,fwidth(5.*shear+13.*d));
    float fleck=sin(2.4*shear-d*6.)*cos(5.*shear+13.*d)*fine;
    waves+=fleck*.7;
    float eddy=sin(9.*UV.x-1.6*t+sin(6.*world.x+world.z))*cos(4.*world.z+.7*t);
    float breakage=clamp(rapid*.92+smoothstep(.72,1.,abs(UV.x))*.36+max(0.,eddy-.48)*.68+UV2.y,0.,1.);
    float foam=breakage*smoothstep(-.84,1.33,waves+ribbon*.8+eddy+fleck);
    float sky=clamp(.25+.12*waves+.12*eddy+.2*sin(world.x*.65+world.z*.41),0.,1.);
    vec3 clear=mix(vec3(.07,.32,.26),vec3(.022,.24,.31),smoothstep(.05,.81,depth));
    vec3 water=mix(clear,vec3(.32,.68,.77),sky*.64);
    float glancing=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
    vec3 reflection=mix(vec3(.74,.82,.87),vec3(.29,.42,.67),v4_dark);
    water=mix(water,reflection,glancing*(.36+.32*sky));
    vec3 white=vec3(.8,.96,1.);
    if(detail>.1){
        vec3 ripple=mat3(VIEW_MATRIX)*vec3(.044*waves,0.,.07*eddy);
        NORMAL=normalize(NORMAL+ripple*fine);
        water+=.105*pow(max(0.,ribbon),7.)*sky*fine+.04*v4_wet*eddy;
    }
    ALBEDO=mix(water,white,foam);
    EMISSION=ALBEDO*(.22+.22*v4_dark)+vec3(.22,.38,.43)*UV2.y;
    ROUGHNESS=.26+.5*foam;
    SPECULAR=.56;
    ALPHA=clamp(.58+.21*depth+.4*foam+.32*rapid,.0,.98);
}
