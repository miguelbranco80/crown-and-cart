// Bilinear samples include the bridge decks above the riverbed.
float ground(vec2 world) {
	vec2 pos=(world-origin)*resolution;
	ivec2 q=clamp(ivec2(floor(pos)),ivec2(0),textureSize(elevation,0)-ivec2(2));
	vec2 a=fract(pos);
	float left=mix(texelFetch(elevation,q,0).r,texelFetch(elevation,q+ivec2(0,1),0).r,a.y);
	float right=mix(texelFetch(elevation,q+ivec2(1,0),0).r,texelFetch(elevation,q+ivec2(1,1),0).r,a.y);
	return mix(left,right,a.x);
}
