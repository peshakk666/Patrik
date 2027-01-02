// Orthographic contact darkening is evaluated on actual surfaces. Bridges,
// stairs and jumping cannot project a dark spot onto the valley below.
global uniform vec4 ix_feet;
float contact_shade(vec3 p){
	vec3 delta=p-ix_feet.xyz;
	float height=1.-smoothstep(.07,.82,abs(delta.y));
	float r2=dot(delta.xz,delta.xz);
	float core=1.-smoothstep(.006,.085,r2);
	float penumbra=1.-smoothstep(.027,.27,r2);
	return 1.-ix_feet.w*height*(core*.36+penumbra*.30);
}
