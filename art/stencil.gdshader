shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,fog_disabled;
uniform sampler2D elevation:repeat_disable,filter_nearest;
uniform vec2 origin;
uniform float resolution;
varying vec4 ink;
varying vec4 style;
float ground(vec2 world) {
	vec2 pos=(world-origin)*resolution;
	ivec2 q=clamp(ivec2(floor(pos)),ivec2(0),textureSize(elevation,0)-ivec2(2));
	vec2 a=fract(pos);
	float left=mix(texelFetch(elevation,q,0).r,texelFetch(elevation,q+ivec2(0,1),0).r,a.y);
	float right=mix(texelFetch(elevation,q+ivec2(1,0),0).r,texelFetch(elevation,q+ivec2(1,1),0).r,a.y);
	return mix(left,right,a.x);
}
void vertex(){
	ink=COLOR;
	style=INSTANCE_CUSTOM;
	// X stores a signed distance across the stroke. Y is normalized arc length.
	VERTEX.xz*=1.0+UV.x*INSTANCE_CUSTOM.x;
	vec2 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
	VERTEX.y=ground(w)+.041+INSTANCE_CUSTOM.z;
}
void fragment(){
	float edge=abs(UV.x);
	float dither=1.-smoothstep(.76,1.,edge);
	float core=1.-smoothstep(.33,.56,edge);
	float dash=step(.39,fract(UV.y*42.));
	ALBEDO=mix(vec3(.065,.117,.135),ink.rgb,max(core,style.y*.92));
	ALPHA=ink.a*dither*mix(1.,dash,style.y);
}
