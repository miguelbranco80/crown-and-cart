shader_type spatial;
render_mode cull_disabled,specular_disabled;
#include "res://art/weather.gdshaderinc"
uniform sampler2D sprig:filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D needles:filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D wear:repeat_disable,filter_linear;
uniform bool clear_view=false;
uniform vec3 lens_eye;
uniform vec3 lens_axis;
uniform float lens_distance=0.;
uniform sampler2D passage:repeat_disable,filter_linear;
uniform bool displace=false;
void vertex(){
	local=VERTEX;
	// Tree meshes are separate instances. Pull an entire crown out of the
	// shot if the photo lens passes inside it, including its shadow.
	if(lens_distance>.0){
		vec3 offset=MODEL_MATRIX[3].xyz+vec3(.0,1.56,.0)-lens_eye;
		float along=dot(offset,lens_axis);
		float side=length(offset-lens_axis*along);
		float d=mix(2.389,2.197,smoothstep(.3,2.7,length(lens_eye.xz-MODEL_MATRIX[3].xz)));
		if(along>-2.0 && along<lens_distance*.65 && side<d && (UV.x<3.5 || (UV.x>7.5 && UV.x<13.5) || (UV.x>5.5 && UV.x<6.5 && UV.y>=.3))){
			float amount=1.-smoothstep(.97,d,side);
			float sink=(1.-smoothstep(.27,.65,along/lens_distance))*amount;
			VERTEX.y-=sink*10.0;
		}
	}
	normal_ws=MODEL_NORMAL_MATRIX*NORMAL;
	ws=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(!clear_view){
		float trim=textureLod(wear,(MODEL_MATRIX[3].xz+0.5)/vec2(60.,40.),0.).g;
		VERTEX.y-=smoothstep(.36,.67,trim)*1.37;
	}
	if(UV.x>13.5 || (UV.x>5.5 && UV.x<6.5 && UV.y<.3)){
		float height=UV.x>13.5 ? UV.y : clamp(local.y*4.4,0.,1.);
		float breeze=sin(ws.z*1.68+ws.x*.649-seconds*3.);
		float front=sin(-ws.x*1.74+ws.z*.417+seconds*4.);
		float sway=.049*breeze+.03*front+.046;
		float crush=displace ? textureLod(passage,(ws.xz+.5)/vec2(60.,40.),0.).r : .0;
		// Displace in world space to keep all stalks in one moving front,
		// even though every tuft is instanced at a different yaw.
		vec3 shift=vec3(sway+.166*crush,-crush*.29,.025*front)*height*height;
		VERTEX+=transpose(mat3(MODEL_MATRIX))*shift;
		NORMAL=normalize(NORMAL+shift);
	} else if(UV.x>5.5){
		float a=UV.x<7.? UV.y : .95-.23*UV.y;
		float gust=sin(seconds*1.83+ws.x+ws.z)*0.048+0.019*sin(seconds*3.83+ws.y*2.);
		VERTEX.x+=a*gust;
		if(UV.x>7.){
			VERTEX.y+=.021*sin(seconds*3.35+ws.x*2.+ws.z*3.7)*(1.-UV.y);
		}
	}
}
void fragment(){
	if(obscures(ws)) discard;
	vec3 col=COLOR.rgb;
	float hull=grit(local.xy*.47+local.zx*.61);
	if(UV.x>13.5) {
		float front=sin(ws.z*1.68+ws.x*.649-seconds*3.);
		col*=.82+.17*UV.y+.092*front+.085*(hull-.5);
		NORMAL=normalize(mat3(VIEW_MATRIX)*(vec3(0.,1.,0.)+.222*normal_ws));
	} else if (UV.x>7.5){
		vec4 branches;
		if(UV.x<10.0) branches=texture(sprig,vec2(UV.x-8.,UV.y));
		else branches=texture(needles,vec2(UV.x-12.,UV.y));
		if(branches.a<.36) discard;
		col*=.44+.81*branches.r;
	} else if (UV.x>2.5 && UV.x<3.5) {
		// Darken the foot and warm the sun-facing facets of road gravel.
		float fleck=grit(ws.xz*2.73);
		float gleam=grit(ws.xz*.63);
		col*=.649+.33*fleck+.298*gleam+.159*normal_ws.y;
		col*=.832+.168*smoothstep(-.2,.26,local.y);
	} else if (UV.x>3.5 && UV.x<4.5) {
		vec3 n=normalize(normal_ws);
		vec2 stone=vec2((ws.x+ws.z)*.38,ws.y);
		float strata=grit(stone*vec2(.26,.52));
		float fleck=grit(stone*1.24);
		float block=grit(ws.xz*.225);
		float chisel=smoothstep(.34,.51,fract(ws.y*4.4+strata+ws.x*.56+ws.z*.36));
		col*=.57+strata*.44+fleck*.26+block*.31+.081*chisel;
		float frost=smoothstep(.49,.76,n.y+.34*(block-.5)+.26*(strata-.43)+.19*(fleck-.53));
		if(UV.y>.5) {
			frost*=smoothstep(.17,.54,local.y+.24*(block-.4)+.116*ws.y);
			col=mix(col,vec3(.716,.831,.92)*(.74+.23*strata+.077*fleck),frost);
		}
	} else if(UV.x>4.5 && UV.x<5.5){
		vec3 n=normalize(normal_ws);
		vec2 p=vec2(ws.z+ws.x*.48,ws.y+ws.z*.12-ws.x*.26);
		float erosion=grit(p*.106);
		float cut=grit(p*vec2(.48,.123));
		float speckle=grit(p*vec2(1.46,1.29));
		float layer=fract(p.y*3.11+erosion*.744+cut*.347+speckle*.167);
		float crack=min(layer,1.-layer);
		float vein=smoothstep(.543,.616,grit(p*vec2(.42,.18)));
		col*=.59+cut*.62+erosion*.3+speckle*.26;
		col*=.73+.27*smoothstep(.021,.17,crack);
		col+=vec3(.029,.024,.018)*smoothstep(.846,1.,layer)+vec3(.067,.052,.039)*vein;
		float cap=grit(ws.xz*.158)+.31*grit(ws.zx*.85);
		float ice=n.y+.133*ws.y+.36*(cap-.57)+.291*(cut-.526)+.224*(speckle-.57);
		float snow=smoothstep(.672,.974,ice);
		vec3 blizzard=mix(vec3(.399,.495,.617),vec3(.739,.783,.863),smoothstep(.62,1.36,ice));
		float cleft=smoothstep(.066,.299,abs(cut+.17*erosion-.476));
		col*=.832+.168*cleft;
		col=mix(col,blizzard*(.768+.178*cap+.166*speckle),snow);
		col*=.72+.28*smoothstep(.0,1.07,ws.y);
	} else if(UV.x>5.5){
		col*=.61+.48*hull+.31*grit(local.xz*1.75);
		if (season==1. && local.y<.37) col=mix(col,vec3(.55,.676,.757),.68);
	} else {
		col*=.74+hull*.39;
	}
	ALBEDO=clear_view ? col : finish_color(col,ws.xz);
	EMISSION=ALBEDO*.066;
	ROUGHNESS=.95;
}
