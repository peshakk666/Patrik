shader_type spatial;
render_mode cull_disabled;
uniform float rain;
uniform vec2 resonance_center;
uniform vec2 sky_drift;
uniform int calendar=1;
uniform bool lookout=false;
uniform int detail;
uniform sampler2D cover : filter_linear,repeat_disable;
uniform sampler2D leaf : source_color,filter_linear_mipmap;
uniform sampler2D normal_leaf : hint_normal,filter_linear_mipmap;
uniform sampler2D rock : source_color,filter_linear_mipmap;
uniform sampler2D normal_rock : hint_normal,filter_linear_mipmap;
uniform sampler2D rough_leaf : filter_linear_mipmap;
uniform sampler2D rough_rock : filter_linear_mipmap;
uniform sampler2D lichen:filter_linear_mipmap,repeat_enable;
varying vec3 world;
varying float incline;
#include "res://echo/footprint.gdshaderinc"
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 incline=1.-NORMAL.y;
 TANGENT=normalize(cross(NORMAL,vec3(0,0,1)));
 BINORMAL=normalize(cross(TANGENT,NORMAL));
}
void fragment(){
 vec2 p=world.xz;
 // In panorama mode blend to the DMR mesh underneath before the first
 // possible stream boundary. Screen-door coverage avoids a transparent pass.
 if (lookout) {
    float fade=smoothstep(46.,91.,length(p-CAMERA_POSITION_WORLD.xz));
    float pixel=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
    if (pixel<fade) discard;
 }
 vec3 mask=texture(cover,(p+vec2(1056.,6048.)+.75)/vec2(5184.,7104.)).rgb;
 float damp=clamp(.45-world.y*.002+.25*sin(p.x*.047)*cos(p.y*.079),0.,1.);
 // Bend long texture repeats in map space. The sector boundary never resets UVs.
 vec2 veil_warp=texture(lichen,p*.027).rg-.5;
 vec2 uv=p*.213+world.y*.08+.18*veil_warp;
 vec3 base=texture(leaf,uv).rgb;
 float patch=texture(leaf,p*.016).g;
 base=mix(base,texture(leaf,vec2(-uv.y,uv.x)*.66).rgb,smoothstep(.03,.24,patch)*.65);
 float steep=smoothstep(.095,.38,incline);
 vec3 vein=texture(lichen,p*.19).rgb;
 float edge=vein.r;
 float lane=mask.r+.12*(edge-.48);
 float path=smoothstep(.075,.52,lane);
 vec3 dirt=mix(vec3(.74,.87,.61),vec3(.47,.91,.66),mask.g);
 dirt=mix(dirt,vec3(1.47,1.18,.65),smoothstep(.15,.31,mask.b));
 vec3 stone=texture(rock,uv*.62).rgb;
 vec3 soil=mix(base*dirt*(1.21-damp*.41),stone,steep);
 vec3 road=mix(vec3(.92,.74,.66),vec3(.59,.62,.68),smoothstep(.6,.95,mask.r));
 float wheels=smoothstep(.24,.39,lane)*(1.-smoothstep(.51,.68,lane));
 vec3 dust=mix(base*vec3(1.55,1.18,.74),stone*road,smoothstep(.16,.76,lane));
 soil=mix(soil,dust*(1.-.25*wheels),path);
 // Foot-worn lime and gravel below the ramparts.
 float court=(1.-smoothstep(20.,27.,abs(p.x)))*(1.-smoothstep(11.,16.,abs(p.y+5.)+edge*2.));
 vec3 scree=texture(rock,vec2(uv.y,-uv.x)*1.46).rgb;
 float worn=smoothstep(.22,.80,edge+.34*veil_warp.y);
 float grit=dot(scree,vec3(.3,.56,.14));
 vec3 marl=mix(stone,scree,.27+.31*worn)*vec3(1.17,1.09,.92);
 // Fire bed and worn track. Leave unpaved edges cool, away from direct firelight.
 float pit=1.-smoothstep(1.03,1.65,length(p)+.12*edge);
 float paving=1.-smoothstep(2.85,4.52,length(p)+.52*veil_warp.x);
 soil=mix(soil,mix(base*vec3(.79,1.04,.89),marl,.27+.37*worn),court*.82);
 soil=mix(soil,marl*.52,paving);
 soil*=1.-.55*pit;
 soil=mix(soil,marl*(.82+.24*worn),path*(1.-steep)*.22);
 float wilds=(1.-smoothstep(160.,225.,abs(p.x+230.)))*(1.-smoothstep(107.,159.,abs(p.y+199.)));
 // Stress seams of stone and moss along the northern forest, preserving road masks.
 vec3 wild_tint=mix(vec3(.30,.58,.47),vec3(.86,.81,.56),smoothstep(.19,.62,texture(lichen,p*.067).r));
 soil=mix(soil,base*wild_tint,(1.-path)*(1.-steep)*wilds*.81);
 // The nine real standing stones form a five-metre circle at Martin's shrine.
 vec2 shrine=p-resonance_center;
 float radius=length(shrine);
 if(radius<8.){
    float angle=(floor(atan(shrine.y,shrine.x+.00001)*9./TAU)+.5)*TAU/9.;
    float foot=length(shrine-5.*vec2(cos(angle),sin(angle)));
    float basin=1.-smoothstep(4.,6.,radius+edge*.55);
    soil=mix(soil,marl*vec3(.83,.74,.66),basin*(.39+.31*grit));
    soil*=1.-.59*(1.-smoothstep(.38,1.21,foot));
 }
 float water=smoothstep(.7,.82,mask.b);
 vec2 bank=world.xz;
    float growth=texture(lichen,bank*.029+vein.g*.022).r;
    float moss=smoothstep(.35,.76,growth*.7+vein.r*.3);
    soil*=mix(vec3(1.04,.90,.96),vec3(.86,1.14,.91),moss)*(.79+.24*vein.g+.16*vein.b);
    soil+=vec3(.041,.045,.013)*moss*smoothstep(.43,.88,vein.g)*(1.-water)*(1.-path);
    float wet=rain*smoothstep(.15,.83,vein.g*.4+growth*.8);
    // Fine seams of lichen soften the tracks. Leave their centres readable.
    float rim=4.*path*(1.-path);
    soil=mix(soil,base*vec3(.74,1.07,.69),rim*.45*moss);
    soil*=1.-.12*court*(1.-smoothstep(.19,.62,vein.r));
    vec3 surface=soil*(.97-.29*wet);
    if(water>0.){
        float rip=sin(TIME+p.x*4.+sin(p.y))*cos(p.y*6.-TIME*.72);
        if(detail>0)rip+=.38*sin(p.x*23.+TIME*2.7+sin(p.y*12.));
        vec3 stream=mix(vec3(.028,.136,.19),vec3(.22,.41,.42),.52+rip*.32);
        float shelf=smoothstep(.57,.74,mask.b)*(1.-smoothstep(.74,.93,mask.b));
        stream=mix(stream,vec3(.27,.44,.32),shelf*.64);
        stream+=vec3(.44,.53,.51)*smoothstep(.84,1.2,rip)*edge;
        surface=mix(surface,stream,water);
    }
    float veil=texture(lichen,p*.006+sky_drift).r;
    float ground=(1.-water)*(1.-steep)*(1.-court*.8);
    if(calendar==3) surface=mix(surface,vec3(.69,.78,.85),(.47+.44*moss)*ground*(1.-path*.64));
    if(calendar==2) surface*=mix(vec3(1.),vec3(1.37,.87,.61),ground*(1.-path));
    if(calendar==0) surface*=mix(vec3(1.),vec3(1.04,1.15,.88),ground*(1.-path));
    ALBEDO=surface*(1.-.145*smoothstep(.33,.69,veil)*(1.-water));
 float w=max(max(steep,path),court*.74);
 NORMAL_MAP=mix(texture(normal_leaf,uv).rgb,texture(normal_rock,uv*.62).rgb,w);
 NORMAL_MAP_DEPTH=mix(.73,.28,water);
 ROUGHNESS=mix(mix(texture(rough_leaf,uv).r,texture(rough_rock,uv*.62).r,w)*(1.-wet*.67),.14,water);
    ALBEDO*=contact_shade(world);
}
