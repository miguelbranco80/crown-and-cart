shader_type spatial;
render_mode specular_disabled;
#include "res://art/weather.gdshaderinc"
uniform sampler2D wear: repeat_disable,filter_linear;
void vertex() {
	ws=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	normal_ws=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	if(obscures(ws)) discard;
	vec2 p=ws.xz;
	float coarse=grit(p*0.008);
	float patch=grit(p*0.050);
	float grass=grit(p*0.37);
	float fleck=grit(p*1.72);
	float rough=grass*0.54+patch*0.25+fleck*0.21;
	vec3 shade=vec3(0.18,0.34,0.19);
	vec3 sun=vec3(0.57,0.655,0.29);
	if (season==1.0) { shade=vec3(0.16,0.316,0.24); sun=vec3(0.49,0.635,0.32); }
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
	vec3 c=mix(meadow,soil,smoothstep(0.16,0.65,edge));
	c=mix(c,vec3(0.66,0.556,0.374)*(.58+.84*grass),smoothstep(0.40,0.91,COLOR.g+rough*0.24));
	c=mix(c,vec3(0.23,0.36,0.30),1.-smoothstep(-0.68,-0.16,ws.y));
	c*=clamp(0.70+rough*0.34+fleck*0.26,0.55,1.38);
	NORMAL=normalize(NORMAL+vec3(0.1*(fleck-0.5),0.11*(grass-0.5),0.0));
	vec3 tread=texture(wear,(p+0.5)/vec2(60.,40.)).rgb;
	c=mix(c,soil*(0.65+0.4*rough),smoothstep(0.05,0.50,tread.g+0.37*(rough-0.5)));
	c*=1.-0.61*tread.r;
	ALBEDO=finish_color(c,p);
	ROUGHNESS=1.;
}
