shader_type spatial;
render_mode blend_mix,unshaded,cull_disabled,depth_draw_never,fog_disabled;
uniform sampler2D elevation:repeat_disable,filter_nearest;
uniform sampler2D vision:repeat_disable,filter_linear;
uniform vec2 origin;
uniform vec2 center;
uniform float resolution;
uniform float seconds;
uniform float intensity;
uniform float dusk;
uniform float pixels;
varying float opacity;
varying float splash;
#include "res://art/ground.gdshaderinc"

// Seed each streak at the point where it will land. Wrap the entire cloud
// round the camera to retain lateral parallax while panning and turning.
void vertex(){
	vec4 seed=INSTANCE_CUSTOM;
	float phase=seconds*(1.83+.52*seed.y)+seed.w;
	float age=fract(phase);
	float fall=1.-min(1.,age/.849);
	vec2 patch=vec2(seed.x,seed.z)*34.;
	patch+=vec2(.742,1.51)*floor(phase);
	vec2 site=center+mod(patch-center+17.,34.)-17.;
	float h=ground(site);
	float visible=1.-textureLod(vision,(site+.5)/vec2(60.,40.),0.).a;
	opacity=(.24+.33*seed.y)*intensity*smoothstep(.1,.96,visible);
	splash=step(.849,age);
	vec3 p=vec3(site.x,h+.048,site.y);
	if(splash>.5){
		float t=(age-.849)/.151;
		float size=.027+.246*t;
		p.xz+=vec2(VERTEX.x,VERTEX.y)*size;
		p.y+=.063*sin(t*3.142);
		opacity*=1.-t;
		if(h<-.21) opacity=0.;
	} else {
		float slope=.36+.111*seed.x;
		vec3 dir=vec3(-slope,1.,.121);
		float speed=fall*7.12+VERTEX.y*(.239+.331*seed.w);
		p+=dir*speed;
		p+=INV_VIEW_MATRIX[0].xyz*VERTEX.x*clamp(1.44/pixels,.01,.032);
		opacity*=smoothstep(.0,.107,age)*smoothstep(.0,.07,fall);
	}
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
	vec2 r=UV*2.-1.;
	float weight;
	if(splash>.5) weight=1.-smoothstep(.046,.332,abs(length(r)-.69));
	else weight=(1.-smoothstep(.043,1.,abs(r.x)))*(1.-smoothstep(.28,1.,abs(r.y)));
	ALBEDO=mix(vec3(.799,.882,.92),vec3(.427,.63,.782),dusk);
	ALPHA=opacity*weight;
}
