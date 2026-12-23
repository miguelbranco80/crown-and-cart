shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
#include "res://art/weather.gdshaderinc"
void vertex(){
	ws=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	VERTEX.y+=0.013*sin(seconds*2.0+ws.z*7.)+0.008*sin(seconds*4.+ws.x*6.);
}
void fragment(){
	vec2 p=ws.xz;
	float a=grit(p*vec2(0.13,0.52)+vec2(0.017,-0.049)*seconds);
	float b=grit(p*vec2(0.19,1.36)+vec2(-0.018,0.034)*seconds+a*0.054);
	float sparkle=smoothstep(0.68,0.80,a*.46+b*.54);
	float bank=COLOR.r;
	float foam=smoothstep(0.82,0.99,bank+(b-.5)*0.44);
	vec3 c=mix(vec3(0.055,0.27,0.36),vec3(0.21,0.67,0.65),0.55*bank+0.40*a+0.22*b);
	c+=vec3(0.76,0.88,0.87)*(0.49*foam+sparkle);
	ALBEDO=finish_color(c,p);
	NORMAL=normalize(NORMAL+vec3((a-0.5)*0.24,(b-0.5)*0.28,0.));
	ROUGHNESS=0.26;
	SPECULAR=0.72;
	ALPHA=0.94-bank*0.34;
}
