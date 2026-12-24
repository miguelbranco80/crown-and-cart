uniform sampler2D grain: repeat_enable,filter_linear_mipmap;
uniform sampler2D vision: repeat_disable,filter_linear;
uniform float season;
uniform float seconds;
varying vec3 ws;
varying vec3 local;
varying vec3 normal_ws;
float grit(vec2 p) { return texture(grain,p).r; }
float cloud(vec2 p) {
	float m=grit(p*0.004+vec2(seconds*0.0023,seconds*0.0009));
	return smoothstep(0.41,0.76,m);
}
float sight(vec2 p) {
	float border=min(min(p.x+0.5,59.5-p.x),min(p.y+0.5,39.5-p.y));
	float v=1.0-texture(vision,(p+0.5)/vec2(60.,40.)).a;
	return v*smoothstep(-3.1,0.2,border);
}
vec3 finish_color(vec3 c,vec2 p) {
	float vis=sight(p);
	float gray=dot(c,vec3(0.27,0.62,0.11));
	vec3 desat=vec3(0.57,0.73,0.88)*gray;
	vec3 out_col=mix(desat,c,smoothstep(0.05,0.89,vis));
	return mix(vec3(0.085,0.134,0.191)+desat*0.12,out_col,vis)*(1.0-0.14*cloud(p));
}

uniform sampler2D clearance:repeat_disable,filter_linear;
uniform bool show_soldiers=false;
uniform vec3 focus;
uniform vec3 screen_x;
uniform vec3 screen_y;
uniform vec3 towards;
// A stable, dithered opening through foreground rock, towers and branches.
// Compute screen coordinates in world space so depth and colour passes agree.
bool obscures(vec3 world) {
	if (!show_soldiers) return false;
	vec3 r=world-focus;
	vec2 xy=vec2(dot(r,screen_x),dot(r,screen_y))+.5;
	vec2 guard=texture(clearance,xy).rg;
	if(guard.y<.081) return false;
	float gap=dot(r,towards)-(guard.x*255./guard.y-128.)*.25;
	float density=guard.y*smoothstep(.78,1.41,gap);
	vec2 pixel=floor(xy*vec2(1280.,720.));
	float n=fract(52.982*fract(dot(pixel,vec2(.06711,.00584))));
	return n<density;
}

float wave_height(vec2 p){
	return .015*sin(seconds*2.+p.y*7.)+.011*sin(seconds*4.+p.x*6.);
}
