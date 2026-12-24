shader_type spatial;
uniform float wet=0.;
#include "res://art/weather.gdshaderinc"
uniform sampler2D wear: repeat_disable,filter_linear;
void vertex() {
	ws=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	normal_ws=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	// Only raised cliffs can block a soldier. Leave roads and low ground intact.
	if(ws.y>.6 && obscures(ws)) discard;
	vec2 p=ws.xz;
	float coarse=grit(p*0.008);
	float patch=grit(p*0.050);
	float grass=grit(p*0.37);
	float fleck=grit(p*1.72);
	float rough=grass*0.54+patch*0.25+fleck*0.21;
	vec3 shade=vec3(0.18,0.34,0.19);
	vec3 sun=vec3(0.57,0.655,0.29);
	if (season==1.0) { shade=vec3(0.113,0.242,0.227); sun=vec3(0.511,0.579,0.447); }
	if (season==2.0) { shade=vec3(0.245,0.36,0.20); sun=vec3(0.78,0.695,0.30); }
	if (season==3.0) { shade=vec3(0.36,0.36,0.17); sun=vec3(0.88,0.71,0.305); }
	float hue=0.62*coarse+0.20*patch+0.18*grass;
	vec3 meadow=mix(shade,sun,smoothstep(0.14,0.85,hue));
	meadow=mix(meadow,vec3(0.79,0.71,0.38),smoothstep(0.62,0.77,patch+0.23*(grass-0.5))*0.24);
	float rocky=smoothstep(0.07,0.39,1.-normal_ws.y+0.22*(patch-0.46)+0.045*ws.y);
	vec3 stone=mix(vec3(0.29,0.255,0.224),vec3(0.69,0.634,0.55),grass);
	if(season==1.0) stone=mix(stone,vec3(0.83,0.88,0.91),smoothstep(1.5,2.5,ws.y+rough)*normal_ws.y);
	meadow=mix(meadow,stone,rocky);
	float edge=COLOR.r+0.56*(rough-0.5)+0.15*(coarse-0.5);
	vec3 soil=mix(vec3(0.475,0.31,0.19),vec3(0.846,0.694,0.465),0.78*rough+0.22*patch);
	soil*=1.-0.11*smoothstep(0.66,0.73,edge)*(1.-smoothstep(0.8,0.91,edge));
	float path=smoothstep(.16,.65,edge);
	if(season==1.0){
		float drift=.28*coarse+.43*patch+.20*grass+.09*fleck;
		float ridge=1.-smoothstep(2.,11.,abs(p.x-29.5));
		float cold=smoothstep(.433,.567,drift+.062*ridge+.11*ws.y);
		vec3 ice=vec3(.67,.781,.859)*(.77+.35*rough+.056*fleck);
		meadow=mix(meadow,ice,cold);
		soil=mix(soil,vec3(.47,.451,.42),.61);
		soil=mix(soil,ice,smoothstep(.49,.7,drift)*.58);
	}
	float rut=1.-smoothstep(.013,.125,abs(COLOR.r-.70+(rough-.5)*.15));
	soil*=1.-.13*rut;
	vec3 c=mix(meadow,soil,path);
	c=mix(c,vec3(0.66,0.556,0.374)*(.58+.84*grass),smoothstep(0.40,0.91,COLOR.g+rough*0.24));
	c=mix(c,vec3(0.23,0.36,0.30),1.-smoothstep(-0.68,-0.16,ws.y));
	c*=clamp(0.70+rough*0.34+fleck*0.26,0.55,1.38);
	NORMAL=normalize(NORMAL+vec3(0.1*(fleck-0.5),0.11*(grass-0.5),0.0));
	vec3 tread=texture(wear,(p+0.5)/vec2(60.,40.)).rgb;
	c=mix(c,soil*(0.65+0.4*rough),smoothstep(0.05,0.50,tread.g+0.37*(rough-0.5)));
	c*=1.-0.61*tread.r;
	float puddle=smoothstep(.657,.795,.58*patch+.31*grass+.283*coarse+.114*path);
	float pool=wet*puddle*smoothstep(.902,.987,normal_ws.y)*(.511+.489*path);
	c*=1.-wet*(.05+.16*path);
	float reflection=grit(p*vec2(.264,.444)+.003*seconds);
	c=mix(c,vec3(.255,.352,.392)+vec3(.175,.205,.228)*reflection,pool*.771);
	ALBEDO=finish_color(c,p);
	ROUGHNESS=1.-pool*.784;
	SPECULAR=pool*.84;
}
