shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
#include "res://art/weather.gdshaderinc"
uniform sampler2D shore_scene:hint_screen_texture,repeat_disable,filter_linear;
uniform vec2 bearing;
uniform float water_scale;
uniform bool reflections=true;
uniform float rain=0.;

void vertex(){
	ws=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	VERTEX.y+=wave_height(ws.xz);
}

// Linearize the shore in the direction of the eye for a short reflection.
// A distance fade suppresses discontinuities round bends, beyond the bank
// and when the camera looks straight down the channel.
float coast(vec2 q){
	vec2 d=q-vec2(29.5,19.5);
	if(season<1.) return abs(d.x-2.4*sin(d.y*.25))-2.1;
	return (length(d/vec2(11.,10.))-1.)*10.-.4*sin(q.x+q.y);
}

// Ripples expand from staggered points, breaking the reflections and
// catching light on the forward lip. No particle cost off the water.
vec2 rings(vec2 p,float rate) {
	vec2 cell=floor(p);
	float seed=fract(sin(dot(cell,vec2(12.14,74.83)))*569.31);
	float t=fract(seconds*rate+seed*13.7)*2.53;
	vec2 off=fract(p)-vec2(.347+seed*.293,.5+.144*cos(seed*14.));
	float wave=length(off)-(.221+.11*seed)*t;
	float weight=smoothstep(.0,.12,t)*(1.-smoothstep(.32,.93,t));
	float rip=sin(wave*147.)*(1.-smoothstep(.009,.072,abs(wave)))*weight*.36;
	return vec2(rip*(.55+off.y),max(.0,rip));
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
	vec2 ring=rings(p*.298+vec2(.41,0.)+.009*vec2(a,b),.124);
	if(rain>.002) {
		vec2 drop=rings(p*1.84+vec2(.75,.09),.527);
		vec2 fleck=rings(p*1.37+vec2(.124,1.59),.594);
		ring+=rain*(drop+fleck)*1.38;
	}
	vec2 cross_chop=vec2(p.x+.28*sin(p.y*.29),p.y-drift*1.42);
	float current=grit(cross_chop*vec2(.27,.035)+b*.056+.02*ring.x);
	float sky=clamp(broad*.77+a*.21+b*.128+.136*current,.0,1.);
	vec3 deep=vec3(.024,.244,.296);
	vec3 pale=vec3(.229,.664,.622);
	vec3 c=mix(deep,pale,smoothstep(.0,1.21,sky));
	if(season<1.){
		c=mix(c,vec3(.323,.756,.86),.21+.46*smoothstep(.59,.81,current));
	} else {
		c=mix(c,vec3(.052,.287,.352),.24);
	}
	c=mix(c,vec3(.36,.744,.649),bank*.75);
	c+=ring.x*vec3(.39,.43,.53);
	if(reflections){
		float shore=max(.0,-dist)/max(.024,coast(p-bearing)-dist);
		float fade=(1.-smoothstep(.4,3.83,shore))*smoothstep(.0,.068,water_scale);
		vec2 off=vec2((ripple-.5)*.025+ring.x*.016,-shore*water_scale*2.+(a+b-1.)*.031);
		float in_frame=smoothstep(.0,.06,SCREEN_UV.y+off.y);
		vec2 clip=clamp(SCREEN_UV+off,vec2(.002),vec2(.998));
		vec3 tree=textureLod(shore_scene,clip,0.).rgb;
		c=mix(c,tree*vec3(.75,.92,1.02),fade*in_frame*.48);
	}
	float foam=sin(dist*25.+3.6*seconds+3.*b);
	float chop=smoothstep(.57,.96,foam)*smoothstep(.36,.615,ripple);
	c+=vec3(.289,.33,.304)*chop*bank;
	float strand=sin(dot(p,bearing)*33.+3.46*a+5.2*seconds+7.*b);
	float glare=smoothstep(.615,.724,ripple*.57+a*.29+.14*b+.049*strand+.037*crest);
	float glint=glare*.94+smoothstep(.747,.86,b+.061*crest)*.46+ring.y*.35;
	ALBEDO=finish_color(c,p);
	EMISSION=sight(p)*vec3(.76,.89,1.)*glint;
	NORMAL=normalize(NORMAL+vec3((a-.5)*.33,(b-.5)*.41,.0));
	ROUGHNESS=.34;
	SPECULAR=.48;
	ALPHA=.943-bank*.267;
}
