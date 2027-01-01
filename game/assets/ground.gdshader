shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
global uniform float v4_season;
global uniform float v4_wet;
uniform sampler2D orchards : filter_linear,repeat_disable;
uniform sampler2D crop_mask : filter_nearest, repeat_disable;
uniform sampler2D land : filter_linear, repeat_disable;
uniform sampler2D water : filter_linear, repeat_disable;
uniform sampler2D roads : filter_linear, repeat_disable;
uniform sampler2D trails : filter_linear, repeat_disable;
uniform sampler2D shoulder : filter_linear, repeat_disable;
uniform sampler2D grass_detail : source_color, filter_linear_mipmap,repeat_enable;
uniform sampler2D grit : source_color, filter_linear_mipmap,repeat_enable;
uniform sampler2D forest_floor : source_color, filter_linear_mipmap,repeat_enable;
uniform sampler2D asphalt : source_color, filter_linear_mipmap,repeat_enable;
uniform sampler2D dirt : source_color, filter_linear_mipmap,repeat_enable;
uniform sampler2D cobbles : source_color, filter_linear_mipmap,repeat_enable;
uniform sampler2D rock : source_color, filter_linear_mipmap,repeat_enable;
uniform bool show_roads=true;
uniform bool show_water=true;
uniform sampler2D lichen:filter_linear_mipmap,repeat_enable;
varying vec3 world_pos;
uniform vec2 sky_drift;
varying float slope;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;slope=1.0-clamp(NORMAL.y,0.0,1.0);}
void fragment(){
    vec2 g=world_pos.xz;
    vec3 base=texture(land,UV).rgb;
    float fields=smoothstep(.04,.085,base.r-base.g);
    float forest=1.0-smoothstep(.455,.56,base.g);
    float patch=noise(g/9.0)*.65+noise(g/2.1)*.35;
    vec3 meadow=texture(grass_detail,g/4.5).rgb;
    vec3 floor_c=texture(forest_floor,g/4.0).rgb;
    // Muted meadow and woodland tones keep pale plaster distinct from the hillside.
    meadow = mix(meadow,vec3(dot(meadow,vec3(.24,.62,.14))),.22)*vec3(.71,.79,.80);
    vec3 c=mix(meadow,floor_c,forest);
    vec3 tuft = texture(grass_detail,g/1.76+vec2(.1*patch)).rgb;
    float shade = noise(g/23.0+.28*noise(g/3.3));
    c=mix(c,tuft,.25*(1.-forest));
    c*=mix(vec3(.71,1.09,.92),vec3(1.47,1.18,.74),smoothstep(.2,.8,shade*.68+patch*.32));
    c*=.81+.42*patch;
    c=mix(c,texture(dirt,g/5.0).rgb*vec3(1.16,1.1,.75),fields*.88);
    float crop_code=texture(crop_mask,UV).r;
    if(crop_code>.2 && v4_season<2.5){
        float row=smoothstep(.15,.43,abs(fract(g.x/2.2)-.5));
        vec3 crop_color=crop_code>.6?vec3(.30,.46,.13):vec3(.68,.53,.22);
        c=mix(crop_color*(.80+.20*patch),c,row*.62);
    }
    float rocky=smoothstep(.14,.43,slope)*(.65+.35*patch);
    c=mix(c,texture(rock,g/6.0+vec2(0,world_pos.y*.08)).rgb,rocky);
    if(v4_season>1.5 && v4_season<2.5){c=mix(c,c*vec3(1.36,.84,.52),1.0-rocky*.6);}
    if(v4_season>2.5){c=mix(c,vec3(.84,.9,.91),(.68+.3*patch)*(1.0-rocky*.45));}
    if(v4_season<.5){c*=vec3(.98,1.05,1.0);}
    vec4 w=texture(water,UV);vec4 r=texture(roads,UV);
    w.a*=1.-UV2.x;
    float trail=texture(trails,UV).r;
    float path_alpha=max(r.a,trail);
    float rural=max(trail,smoothstep(.015,.07,r.r-r.g));
    float shore=texture(shoulder,UV).r;
    vec3 gravel=texture(grit,g/3.0).rgb;
    // Keep mip selection stable across road edges. Skip rut noise and road
    // textures entirely on fragments for which the road blend has zero weight.
    vec2 gx=dFdx(g);
    vec2 gy=dFdy(g);
    vec3 path=vec3(0.);
    if(show_roads && path_alpha>0.){
        path=mix(textureGrad(asphalt,g/3.4,gx/3.4,gy/3.4).rgb,textureGrad(dirt,g/3.7,gx/3.7,gy/3.7).rgb,rural);
        path=mix(path,gravel,noise(g*.65)*.22);
        // Pebbled tracks, weathered wheel ruts and overgrown edges in world-space.
        float tracks=smoothstep(.35,.76,noise(g*.8+vec2(noise(g*.17)*2.0,0.0)));
        path=mix(path,textureGrad(cobbles,g/2.5,gx/2.5,gy/2.5).rgb,tracks*rural*.35);
        float verge=smoothstep(.12,.58,shore)*(1.0-smoothstep(.35,.95,path_alpha));
        path=mix(path,meadow*.78,verge*rural*.43);
        if(v4_season>2.5){path=mix(path,vec3(.70,.77,.78),.22);}
    }
    float cover=show_water?w.a*(1.0-path_alpha):0.0;
    if(cover>.001){
        float depth=clamp(w.r/max(w.a,.001),0.0,1.0);
        vec2 q=g+vec2(TIME*.21,-TIME*.13);
        float wave_a=sin(q.x*2.7+q.y*1.35+sin(q.y*.86)*1.6);
        float wave_b=sin(q.y*4.3-q.x*1.4+TIME*.5);
        float wave_c=sin(q.x*1.4-q.y*2.3+sin(q.x*.62+TIME*.4));
        float cells=abs(wave_a+wave_b*.6);
        float caustic=(1.0-smoothstep(.035,.22,cells))* (1.0-depth);
        float ribbons=smoothstep(.76,.97,wave_c)*smoothstep(.03,.85,noise(q*.7));
        vec3 shallows=mix(vec3(.15,.32,.28),vec3(.12,.36,.33),noise(g*.54));
        vec3 deep=mix(vec3(.025,.17,.22),vec3(.035,.32,.38),noise(q*.18));
        vec3 blue=mix(shallows,deep,smoothstep(.06,.80,depth));
        // Painted bottom stones, shifting light bands and thin irregular shoreline foam.
        blue=mix(blue,texture(cobbles,g/2.8).rgb*.66,(1.0-depth)*.28);
        blue+=vec3(.044,.075,.061)*caustic;
        blue+=vec3(.045,.065,.060)*ribbons;
        float foam=(1.0-smoothstep(.07,.22,depth))*smoothstep(.02,.58,noise(q*1.6)+wave_a*.18);
        blue=mix(blue,vec3(.76,.88,.80),foam*.18);
        vec3 wn=normalize(vec3(wave_a*.10+wave_b*.045,1.0,wave_c*.11-wave_b*.04));
        vec3 view_n=normalize(mat3(VIEW_MATRIX)*wn);
        float fresnel=pow(1.0-clamp(dot(view_n,normalize(VIEW)),0.0,1.0),3.0);
        blue=mix(blue,vec3(.46,.69,.76),fresnel*.42);
        if(v4_season>2.5){blue=mix(blue,vec3(.67,.81,.83),.35*(1.0-depth));}
        NORMAL=normalize(mix(NORMAL,view_n,cover*.88));
        c=mix(c,blue,w.a);
    }
    if(show_roads){c=mix(c,gravel,shore*.5*(1.0-w.a));c=mix(c,path,path_alpha);}
    c*=1.0-v4_wet*.21*(1.0-w.a);
    c=mix(c,c*vec3(.44,.77,.73)+vec3(.018,.012,.05),1.0-cover);
    if(show_roads)c=mix(c,c*vec3(.92,.8,1.25)+vec3(.063,.033,.1),path_alpha);
    vec2 bank=world_pos.xz;
    vec3 vein=texture(lichen,bank*.19).rgb;
    float growth=texture(lichen,bank*.029+vein.g*.022).r;
    float moss=smoothstep(.35,.76,growth*.7+vein.r*.3);
    c*=mix(vec3(1.11,.88,1.08),vec3(.82,1.21,.84),moss)*(.79+.24*vein.g+.16*vein.b);
    c+=vec3(.041,.045,.013)*moss*smoothstep(.43,.88,vein.g)*(1.-cover)*(1.-path_alpha);
    vec4 garden=texture(orchards,UV);
    float lane=smoothstep(.07,.31,garden.a);
    float canopy=1.-garden.b;
    vec3 wheel=mix(c*vec3(1.42,1.05,.82),gravel*vec3(1.07,.89,.53),.14*patch);
    c=mix(c,mix(wheel,meadow*vec3(.51,.68,.50),canopy*.75),lane*(1.-path_alpha));
    c*=1.-lane*canopy*.46;
    // The orchard mask above paints back the local meadow even when snow covers the ground.
    float grass_lane=lane*(1.-path_alpha)*(1.-cover);
    if(v4_season>2.5)c=mix(c,vec3(.69,.78,.84)*(.87+.16*shade),grass_lane*(.58+.35*patch));
    else if(v4_season>1.5)c=mix(c,c*vec3(1.46,.86,.54),grass_lane*.83);
    float shelf=smoothstep(.02,.85,UV2.y)*(1.-path_alpha);
    if(shelf>0.){
        vec3 shingles=mix(gravel*.83,textureGrad(cobbles,g*1.1,gx*1.1,gy*1.1).rgb,noise(g*1.7));
        c=mix(c,shingles*vec3(.62,.72,.69),shelf);
    }
    float veil=texture(lichen,g*.006+sky_drift).r;
    float cloud_shadow=1.-.145*smoothstep(.33,.69,veil)*(1.-cover);
    c*=cloud_shadow;
    ALBEDO=c*mix(vec3(0.92,0.98,0.97),vec3(0.79,0.89,1.0),v4_wet);
    ROUGHNESS=mix(.94-v4_wet*.32-.21*shelf,.16+v4_wet*.12,cover);
    SPECULAR=mix(.22,.46,cover);
}
