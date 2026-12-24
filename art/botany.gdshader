shader_type spatial;
render_mode cull_disabled,specular_disabled;
#include "res://art/weather.gdshaderinc"
uniform sampler2D sprig:filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D needles:filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D wear:repeat_disable,filter_linear;
uniform bool clear_view=false;
void vertex(){
	local=VERTEX;
	ws=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(!clear_view){
		float trim=textureLod(wear,(MODEL_MATRIX[3].xz+0.5)/vec2(60.,40.),0.).g;
		VERTEX.y-=smoothstep(.36,.67,trim)*1.37;
	}
	if(UV.x>5.5){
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
	if (UV.x>7.5){
		vec4 branches;
		if(UV.x<10.0) branches=texture(sprig,vec2(UV.x-8.,UV.y));
		else branches=texture(needles,vec2(UV.x-12.,UV.y));
		if(branches.a<.36) discard;
		col*=.44+.81*branches.r;
	} else if(UV.x>5.5){
		col*=.61+.48*hull+.31*grit(local.xz*1.75);
	} else {
		col*=.74+hull*.39;
	}
	ALBEDO=clear_view ? col : finish_color(col,ws.xz);
	EMISSION=ALBEDO*.066;
	ROUGHNESS=.95;
}
