shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
#include "res://art/weather.gdshaderinc"
uniform sampler2D shore_scene:hint_screen_texture,repeat_disable,filter_linear;
uniform vec2 bearing;
uniform float water_scale;
uniform bool reflections=true;

void vertex(){
	ws=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	VERTEX.y+=0.015*sin(seconds*2.0+ws.z*7.)+0.011*sin(seconds*4.+ws.x*6.);
}

// Linearize the shore in the direction of the eye for a short reflection.
// A distance fade suppresses discontinuities round bends, beyond the bank
// and when the camera looks straight down the channel.
float coast(vec2 q){
	vec2 d=q-vec2(29.5,19.5);
	if(season<1.) return abs(d.x-2.4*sin(d.y*.25))-2.1;
	return (length(d/vec2(11.,10.))-1.)*10.-.4*sin(q.x+q.y);
}

void fragment(){
	vec2 p=ws.xz;
	float drift=seconds*(season<1.?.14:.041);
	vec2 wind=vec2(drift*.36,-drift);
	float broad=grit(p*.043+wind*.041);
	float a=grit(p*vec2(.069,.25)+wind*.24+broad*.065);
	float b=grit(p*vec2(.084,.46)-wind*.20+a*.062);
	float ripple=grit(vec2(dot(p,vec2(bearing.y,-bearing.x))*.147,dot(p,bearing)*.75)+wind*.43+.03*a);
	float crest=sin(p.y*13.1+p.x*2.3+a*23.+seconds*1.4);
	float dist=coast(p);
	float bank=COLOR.r;
	float sky=clamp(broad*.56+a*.36+b*.31,.0,1.);
	vec3 deep=vec3(.039,.309,.384);
	vec3 pale=vec3(.243,.57,.632);
	vec3 c=mix(deep,pale,smoothstep(.0,1.21,sky));
	c=mix(c,vec3(.29,.785,.715),bank*.72);
	if(reflections){
		float shore=max(.0,-dist)/max(.024,coast(p-bearing)-dist);
		float fade=(1.-smoothstep(.4,3.83,shore))*smoothstep(.0,.068,water_scale);
		vec2 off=vec2((ripple-.5)*.034,-shore*water_scale*2.+(a+b-1.)*.031);
		float in_frame=smoothstep(.0,.06,SCREEN_UV.y+off.y);
		vec2 clip=clamp(SCREEN_UV+off,vec2(.002),vec2(.998));
		vec3 tree=textureLod(shore_scene,clip,0.).rgb;
		c=mix(c,tree*vec3(.75,.92,1.02),fade*in_frame*.48);
	}
	float foam=sin(dist*25.+3.6*seconds+3.*b);
	float chop=smoothstep(.57,.96,foam)*smoothstep(.36,.615,ripple);
	c+=vec3(.289,.33,.304)*chop*bank;
	float glare=smoothstep(.604,.689,ripple*.53+a*.36+.11*b+.034*crest);
	float glint=glare*1.13+smoothstep(.707,.831,b+.03*crest)*.58;
	ALBEDO=finish_color(c,p);
	EMISSION=sight(p)*vec3(.76,.89,1.)*glint;
	NORMAL=normalize(NORMAL+vec3((a-.5)*.33,(b-.5)*.41,.0));
	ROUGHNESS=.34;
	SPECULAR=.48;
	ALPHA=.943-bank*.267;
}
