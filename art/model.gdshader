shader_type spatial;
render_mode cull_disabled;
#include "res://art/weather.gdshaderinc"
uniform bool clear_view=false;
uniform float wet=0.;
uniform float build_to=128.;
varying vec2 threads;
void vertex(){
	threads=vec2(0.);
	local=VERTEX;
	ws=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(UV.x>7.5 && UV.x<8.5){
		VERTEX.z+=.036*UV.y*UV.y*sin(6.4*seconds+ws.x+local.x*18.-UV.y*4.);
		VERTEX.x+=.027*UV.y*sin(4.3*seconds+ws.z*1.63-UV.y*3.);
	} else if(UV.x>8.5 && UV.x<9.5) {
		VERTEX.y+=wave_height(ws.xz);
	} else if(UV.x>5.5 && UV.x<6.5) {
		VERTEX.x+=UV.y*(sin(seconds*1.83+ws.x+ws.z)*0.055+0.019*sin(seconds*3.83+ws.y*2.));
	} else if(UV.x>6.5 && UV.x<7.5) {
		float fold=seconds*5.-UV.y*8.+ws.y*1.5;
		float curl=seconds*9.-UV.y*13.-ws.z*.74;
		VERTEX.z+=UV.y*(sin(fold)*.106+sin(curl)*.026);
		VERTEX.y+=UV.y*(.045*sin(seconds*3.-UV.y*7.4));
		NORMAL=normalize(NORMAL+vec3((cos(fold)*.68+cos(curl)*.32)*UV.y,.0,.0));
		threads=vec2(UV.y,sin(fold));
	}
	normal_ws=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	if(local.y>build_to || obscures(ws)) discard;
	vec3 c=COLOR.rgb;
	vec3 n=abs(normalize(normal_ws));
	// Follow the horizontal tangent on round towers as well as flat walls.
	vec2 lateral=normalize(vec2(normal_ws.z,-normal_ws.x)+vec2(.00001));
	vec2 p=vec2(dot(local.xz,lateral),local.y);
	if(n.y>.86 || (n.y>.68 && UV.x<2.5)) p=local.xz;
	float grit1=grit(p*2.1);
	float grit2=grit(p*0.59);
	float grain_mix=0.74*grit1+0.26*grit2;
	float spec=0.22;
	float rough=0.88;
	vec3 glow=vec3(0.);
	if(UV.x>0.5 && UV.x<1.5){
		// Timber grain
		float g=grit(p*vec2(1.2,0.18));
		c*=0.62+g*0.64+grit1*0.13;
	} else if(UV.x>1.5 && UV.x<2.5){
		// Cut limestone, broken courses and recessed mortar
		vec2 uv=p*vec2(3.65,6.9);
		uv.x+=mod(floor(uv.y),2.0)*0.5;
		vec2 brick=fract(uv);
		vec2 seam=min(brick,1.-brick);
		float mortar=smoothstep(0.006,0.075,min(seam.x*1.8,seam.y)+0.05*(grit1-.5));
		float v=grit(floor(uv)*0.074);
		c*=0.70+0.34*v+0.31*grain_mix;
		c*=mix(0.72,1.,mortar);
		c+=0.051*smoothstep(0.86,1.,brick.y);
		float lichen=(1.-smoothstep(.09,.69,local.y+.26*(grit2-.5)))*smoothstep(.36,.61,grain_mix);
		c=mix(c,c*vec3(.51,.66,.48),lichen*.68);
		float edge=(1.-smoothstep(.0,.05,brick.y))*mortar;
		c*=1.-edge*.147;
	} else if(UV.x>2.5 && UV.x<3.5){
		// Overlapping roof shingles
		vec2 uv=vec2(dot(local.xz,lateral)*6.5,local.y*10.0);
		uv.x+=mod(floor(uv.y),2.0)*0.5;
		float v=grit(floor(uv)*0.053);
		c*=0.59+0.54*v+0.27*grit1;
		c*=0.86+0.25*fract(uv.y);
		c*=0.78+0.22*smoothstep(0.,0.075,fract(uv.x));
		rough=0.69;
	} else if(UV.x>3.5 && UV.x<4.5){
		spec=0.82;
		rough=0.34;
		c+=vec3(0.07,0.082,0.09)*pow(1.-max(dot(NORMAL,VIEW),0.),3.);
	} else if(UV.x>4.5 && UV.x<5.5){
		glow=c*(0.58+0.11*sin(seconds*6.+ws.z*16.));
	} else if(UV.x>9.5 && UV.x<10.5){
		vec2 face=vec2(dot(ws.xz,lateral),ws.y);
		float stone=grit(face*.41);
		float fault=fract((ws.y+sin(ws.z+ws.x*1.3)*.166+.087*stone)*6.);
		c*=.55+.52*stone+.166*grit1+.196*grit2;
		c*=.78+.22*smoothstep(.0,.23,fault);
		c=mix(c,vec3(.95,.67,.216),.72*smoothstep(.699,.79,stone+.081*grit1)*smoothstep(.64,1.01,local.y));
		if(season==1.) c=mix(c,vec3(.716,.819,.943),smoothstep(.662,.94,normal_ws.y+grit1*.19)*.82);
	} else if (UV.x>6.5 && UV.x<7.5){
		c*=.95+.14*threads.x*threads.y+.16*(grit1-.5);
		glow=c*.15;
		rough=.59;
	} else {
		c*=0.84+0.32*grain_mix;
	}
	if(season==1. && UV.x>1.5 && UV.x<3.5 && normal_ws.y>.1){
		// Snow clings to the lee of pitched roofs and gathers on ledges.
		vec2 plane=vec2(dot(ws.xz,lateral),ws.y);
		float fine=grit(plane*2.29+ws.y*.16);
		float drift=grit(plane*.071)+.18*grit(plane*.38);
		float ledge=1.-smoothstep(.06,.28,fract(local.y*10.));
		float amount=normal_ws.y*.62+drift*.55+.038*fine+.074*ledge+.041*normal_ws.z;
		float depth=smoothstep(.673,.877,amount);
		vec3 snow=mix(vec3(.61,.714,.773),vec3(.84,.92,.96),.42*fine+.43*drift);
		c=mix(c,snow,depth*(UV.x>2.5?.92:.81));
	}
	if(wet>.001 && UV.x<4.5){
		float damp=wet*(.37+.63*abs(normal_ws.y));
		rough*=1.-.47*damp;
		spec+=.153*damp;
		c*=1.-damp*.106;
	}
	ALBEDO=clear_view ? c : finish_color(c,ws.xz);
	SPECULAR=spec;
	ROUGHNESS=rough;
	EMISSION=glow*(clear_view ? 1.0 : sight(ws.xz));
}
