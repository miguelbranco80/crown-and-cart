shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,fog_disabled;
uniform sampler2D elevation:repeat_disable,filter_nearest;
uniform vec2 origin;
uniform float resolution;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
varying vec4 tint;
varying vec4 mark;
varying vec2 at;
#include "res://art/ground.gdshaderinc"

void vertex(){
	tint=COLOR;
	mark=INSTANCE_CUSTOM;
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(at.x,ground(at)+.018,at.y,1.);
}
void fragment(){
	vec2 p=UV*2.-1.;
	float noise=texture(grain,at*2.25).r-.5;
	float d=length(p*vec2(1.,.921));
	float weight=1.-smoothstep(.55,1.,d+noise*.43);
	if(mark.x>.5){
		// Two narrow wheel grooves and a little loose earth at the edges.
		float ds=abs(abs(p.x)-.675);
		weight=(1.-smoothstep(.029,.117,ds+noise*.04))*(1.-smoothstep(.62,1.,abs(p.y)));
	} else if(mark.y>.5){
		// The hollow of a horseshoe is open on its trailing edge.
		float hollow=length(vec2(p.x,p.y-.391));
		weight*=.24+.76*smoothstep(.286,.613,hollow);
	}
	ALBEDO=tint.rgb;
	ALPHA=weight*tint.a*(.88+noise*.36);
}
