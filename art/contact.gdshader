shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,fog_disabled;
uniform sampler2D elevation:repeat_disable,filter_nearest;
uniform vec2 origin;
uniform float resolution;
varying float strength;
varying float angular;
#include "res://art/ground.gdshaderinc"
void vertex(){
	strength=COLOR.a;
	angular=INSTANCE_CUSTOM.x;
	vec2 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(at.x,ground(at)+.021,at.y,1.);
}
void fragment(){
	vec2 p=abs(UV*2.-1.);
	float d=mix(length(p),pow(pow(p.x,6.)+pow(p.y,6.),1./6.),angular);
	float edge=1.-smoothstep(.054+.542*angular,1.,d);
	ALBEDO=vec3(.032,.039,.068);
	ALPHA=strength*edge*edge;
}
