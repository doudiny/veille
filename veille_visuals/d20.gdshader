shader_type spatial;
render_mode unshaded, cull_back;

uniform sampler2D inscriptions : filter_linear_mipmap, repeat_disable;
uniform vec3 accent = vec3(0.0);

float noise2(vec2 p) {
	vec2 cell = floor(p);
	vec2 s = smoothstep(vec2(0.0),vec2(1.0),fract(p));
	vec4 h = dot(cell,vec2(27.43,87.17))+vec4(0.0,27.43,87.17,114.6);
	vec4 samples = fract(sin(h)*7312.793);
	return mix(mix(samples.x,samples.y,s.x),mix(samples.z,samples.w,s.x),s.y);
}

// Un losange effilé à chaque pointe du chaton.
float ornament(vec2 p) {
	float y = max(p.y,.8660254*abs(p.x)-.5*p.y);
	float x = sqrt(max(dot(p,p)-y*y,0.0));
	float mark = x+abs(y-.389)*.36;
	return (1.0-smoothstep(.018,.024,mark)) + .8*(1.0-smoothstep(.006,.012,length(vec2(x,y-.307))));
}

float engrave(vec2 p, float number) {
	vec2 offset = vec2(mod(number-1.0,5.0),floor((number-1.0)*.2));
	bool underline = number == 6.0 || number == 9.0;
	vec2 local = (p+vec2(0.0,underline ? .003 : .041))*vec2(1.56,-2.34);
	if (number < 10.0) { local *= .88; }
	float glyph = texture(inscriptions,(offset+clamp(local+.5,.0,1.0))/vec2(5.0,4.0)).a;
	if (underline) {
		float bar = max(abs(p.x)-.075,abs(p.y+.212)-.009);
		glyph = max(glyph,1.0-smoothstep(-.002,.004,bar));
	}
	return glyph;
}

void fragment() {
	float number = floor(UV2.x+.5);
	float edge = 1.0-3.4641016*max(-UV.y,.8660254*abs(UV.x)+.5*UV.y);
	vec3 n = normalize(NORMAL);
	float front = smoothstep(.78,.995,n.z);
	vec3 light = normalize(vec3(-.65,.85,.5));
	float key = max(0.0,dot(n,light));
	vec3 r = reflect(-VIEW,n);
	float window = smoothstep(.22,.98,dot(r,normalize(vec3(-.8,.9,.2))));
	float ribbon = pow(max(0.0,dot(r,normalize(vec3(.98,.12,-.22)))),9.0);
	float shine = pow(max(0.0,dot(r,normalize(vec3(-.32,.69,.63)))),23.0);
	vec2 plane = UV + number*1.3;
	float grain = noise2(plane*78.0);
	float fracture = noise2(plane*vec2(8.0,15.0))+.30*noise2(plane*31.0);
	float vein = 1.0-smoothstep(.0,.038,abs(fracture-.62));
	vec3 stone = vec3(.034,.03,.076) + vec3(.075,.064,.098)*fracture;
	stone += vec3(.067,.11,.155)*(key+window*1.35+ribbon*.84);
	stone += vec3(.09,.12,.2)*(grain*.10+vein*.16+shine*.73);
	stone *= .52+.48*smoothstep(.08,.32,edge);
	stone += front*accent*(.06+.35*pow(1.0-clamp(edge,.0,1.0),2.0));

	// Variations chaudes et froides sur les biseaux d’or poli.
	float glint = .5+.5*sin(9.0*r.y+6.0*r.x+dot(UV,vec2(4.0,7.0)));
	float gold_light = clamp(.28+.34*key+.27*glint+.23*window+.24*ribbon+.12*grain,.0,1.0);
	vec3 gold = mix(vec3(.28,.119,.05),vec3(1.0,.72,.298),gold_light);
	gold += vec3(.2,.32,.52)*smoothstep(.72,1.04,gold_light+shine);
	vec3 color = mix(stone,gold,smoothstep(.004,.022,edge)*(1.0-smoothstep(.056,.079,edge)));
	float inlay = 1.0-smoothstep(.006,.018,abs(edge-.143));
	color = mix(color,gold,max(ornament(UV),.6*inlay));
	if (edge > .088) {
		float ink = engrave(UV,number);
		float high = engrave(UV+vec2(.006,-.009),number);
		float low = engrave(UV-vec2(.006,-.009),number);
		vec3 ivory = vec3(1.0,.935,.778)*(.44+.53*front+.12*key+.05*grain);
		color = mix(color,vec3(.03,.016,.042),low);
		color = mix(color,vec3(.94,.69,.38)*(.24+.42*front),high);
		color = mix(color,ivory*(.64+.36*low),smoothstep(.08,.94,ink));
	}
	ALBEDO = color;
}
