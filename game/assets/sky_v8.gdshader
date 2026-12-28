shader_type sky;
uniform sampler2D cloud_noise : filter_linear_mipmap, repeat_enable;
uniform vec4 sky_top : source_color = vec4(.32,.61,.90,1.0);
uniform vec4 sky_horizon : source_color = vec4(.85,.94,.89,1.0);
uniform vec4 ground_color : source_color = vec4(.40,.54,.35,1.0);
uniform vec4 cloud_light : source_color = vec4(1.0,.96,.85,1.0);
uniform vec4 cloud_shadow : source_color = vec4(.60,.71,.79,1.0);
uniform float cloud_cover = .32;
uniform float cloud_offset = 0.0;
uniform float daylight = 1.0;
uniform float detail_level = 1.0;
uniform vec3 sun_direction = vec3(.2,.8,.4);
uniform vec3 moon_direction = vec3(-.2,.8,-.4);

float hash31(vec3 p) {
    p = fract(p*.1031);
    p += dot(p,p.yzx+33.33);
    return fract((p.x+p.y)*p.z);
}
void sky() {
    vec3 dir = normalize(EYEDIR);
    float horizon = smoothstep(0.0,.65,max(0.0,dir.y));
    vec3 color = mix(sky_horizon.rgb,sky_top.rgb,horizon);
    if (dir.y<0.0) {
        color = mix(sky_horizon.rgb,ground_color.rgb,smoothstep(0.0,.65,-dir.y));
    } else {
        float sun_dot = max(dot(dir,normalize(sun_direction)),0.0);
        float moon_dot = max(dot(dir,normalize(moon_direction)),0.0);
        color += vec3(1.0,.71,.32)*(pow(sun_dot,23.0)*.20+smoothstep(.99945,.99975,sun_dot)*1.5)*daylight;
        color += vec3(.63,.78,1.0)*(pow(moon_dot,65.0)*.10+smoothstep(.99965,.99987,moon_dot)*.9)*(1.0-daylight);
        if (daylight<.7 && !AT_CUBEMAP_PASS) {
            vec3 grid=dir*205.0;
            float star=hash31(floor(grid));
            float dot_shape=1.0-smoothstep(.04,.20,length(fract(grid)-.5));
            color += vec3(.76,.84,1.0)*step(.987,star)*dot_shape*(1.0-daylight)*(1.0-cloud_cover)*smoothstep(.0,.18,dir.y)*1.7;
        }
        // Two moving cloud decks. Horizon fade avoids a hard plane at eye level.
        vec2 p=dir.xz/(dir.y+.21)*.20+vec2(cloud_offset,cloud_offset*.41);
        float large=texture(cloud_noise,p).r;
        float small=texture(cloud_noise,p*2.35+vec2(.31,.17)).r;
        float density=large*.80+small*.20;
        float threshold=mix(.72,.25,cloud_cover);
        float clouds=smoothstep(threshold,threshold+.14,density)*smoothstep(.015,.16,dir.y);
        float rim=smoothstep(threshold+.03,threshold+.25,density);
        vec3 cloud_color=mix(cloud_light.rgb,cloud_shadow.rgb,rim*.68);
        if (detail_level>0.5 && !AT_CUBEMAP_PASS) {
            float wisps=texture(cloud_noise,p*.53+vec2(.43,-cloud_offset*.35)).r;
            float high=smoothstep(.62,.79,wisps)*smoothstep(.03,.25,dir.y)*.20;
            color=mix(color,cloud_light.rgb,high);
            float shade=texture(cloud_noise,p+vec2(.016,-.024)).r;
            cloud_color=mix(cloud_color,cloud_light.rgb,clamp((density-shade)*3.0,0.0,.35));
        }
        color=mix(color,cloud_color,clouds);
    }
    COLOR=color;
}
