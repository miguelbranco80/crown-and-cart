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
