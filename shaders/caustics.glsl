// A stone basin under a moving surface. Stroke centres are in pond coordinates.
uniform int uCount;
uniform vec4 uStroke[32];

vec2 ripples(vec2 p){
  vec2 slope=vec2(0.);
  for(int i=0;i<12;i++){
    if(i>=uCount)break;
    vec4 s=uStroke[i];
    vec2 delta=p-s.xy;
    float age=max(0.,uTime-s.z),r=length(delta);
    float band=r-.59*age;
    float amp=exp(-sq(band/(.145+.046*age))-.76*age);
    slope+=delta/max(.03,r)*amp*sin(55.*band-5.*age);
  }
  return slope/(1.+.52*length(slope));
}

// Superpose travelling waves. Their slopes bend the view into the pond.
// Where a principal curvature reaches the focal value, sunlight concentrates.
vec3 poolLight(vec2 p,float t,float depth,out vec2 slope){
  vec3 curvature=vec3(0.);
  slope=vec2(0.);
  vec2 dir=vec2(.6,.8);
  float frequency=9.,power=.62;
  for(int i=0;i<9;i++){
    float phase=frequency*dot(p,dir)+sqrt(frequency)*t+float(i)*11.6;
    float a=sin(phase)*power;
    curvature+=a*vec3(dir.x*dir.x,dir.y*dir.y,dir.x*dir.y);
    slope+=cos(phase)*dir*power*(9./frequency);
    dir=mat2(-.736,.677,-.677,-.736)*dir;
    frequency*=1.17;
    power*=.94;
  }
  float mean=(curvature.x+curvature.y)*.5;
  float spread=length(vec2(curvature.x-mean,curvature.z));
  float focus=1.18-.36*depth-.19*uData.x;
  vec3 lens=focus+vec3(-.026,0.,.026);
  vec3 a=abs(lens-(mean+spread)),b=abs(lens-(mean-spread));
  vec3 d=min(a,b);
  float width=.035+7./(uView.z*uView.w);
  vec3 beams=(.37+1.82*exp(-spread*3.))/(1.+d*d/(width*width));
  return (beams+.146*exp(-d*6.))*(.31+.69*uData.x);
}

vec3 stone(vec2 p){
  vec2 grid=rot(.34)*p*2.5;
  vec2 q=fract(grid);
  vec2 joint=min(q,1.-q);
  float d=min(joint.x,joint.y);
  float grout=smoothstep(.005,.018,d);
  float vein=noise(22.*grid);
  float rock=fbm(grid*1.37);
  float bevel=exp(-sq((d-.021)/.012))*(q.y+q.x-1.);
  float shade=.73+.19*hash21(floor(grid))+.22*rock+.11*vein;
  shade*=.7+.3*grout+.27*bevel;
  return vec3(.42,.78,.71)*shade;
}

// Local x points towards the nose. A travelling wave along the spine grows
// in amplitude behind the gills, reaching the fork of the tail last.
vec2 bend(vec2 p,float phase){
  if(p.x<.135){
    vec2 radius=vec2(p.x-.135,.88-p.y);
    p=vec2(.135+.88*atan(radius.x,radius.y),.88-length(radius));
  }
  float back=max(0.,.24-p.x);
  p.y-=back*back*.17*sin(phase-7.*back);
  return p;
}
float oval(vec2 p,vec2 size){
  return (length(p/size)-1.)*min(size.x,size.y);
}
float body(vec2 p){
  float width=.027+.076*smoothstep(-.265,.122,p.x);
  vec2 q=vec2(p.x-clamp(p.x,-.24,.182),p.y);
  return oval(q,vec2(p.x<0.?.06:.172,width));
}
float fins(vec2 p,float phase,out float rays){
  vec2 a=rot(.81+.14*sin(phase))*vec2(p.x-.097,abs(p.y)-.082);
  float wing=oval(a+vec2(.066,0.),vec2(.104,.051));
  vec2 b=rot(.61)*vec2(p.x+.087,abs(p.y)-.052);
  float rear=oval(b+vec2(.045,0.),vec2(.072,.023));
  float lengthwise=-p.x-.23;
  float y=abs(p.y);
  float end=.206+.76*y;
  float tail=max(max(-lengthwise,lengthwise-end),y-.019-.36*lengthwise);
  tail=max(tail,lengthwise+.39*y-.318);
  float fan=atan(y,.014+max(lengthwise,0.));
  float feather=atan(a.y,.016+max(-a.x,0.));
  rays=.5+.5*cos(78.*(tail<wing?fan:feather));
  return min(wing,min(rear,tail));
}

vec3 scales(vec2 p,float id,float aa){
  vec2 seed=vec2(13.,17.)*id;
  float marking=fbm(p*vec2(6.,9.)+seed);
  vec3 pearl=vec3(1.04,1.02,.93),red=vec3(1.29,.182,.028);
  if(id==1.)red=vec3(1.46,.58,.043);
  float spot=smoothstep(.47,.52,marking+(id==1.?.09:0.));
  if(id==0.)spot=max(spot,1.-smoothstep(.047,.063,length(p-vec2(.264,0.))));
  vec3 skin=mix(pearl,red,spot);
  if(id==2.)skin=mix(skin,vec3(.043,.069,.094),smoothstep(.51,.58,fbm(p*9.+21.)));
  vec2 uv=p*vec2(44.,57.);
  uv.x+=.5*mod(floor(uv.y),2.);
  vec2 cell=fract(uv)-.5;
  float rim=exp(-sq((cell.x+.31-.97*cell.y*cell.y)/.11));
  float flank=smoothstep(.16,.23,abs(p.x));
  skin*=1.+(1.-flank)*(.17*hash21(floor(uv))-.085-.19*rim);
  // Curved back, translucent dorsal ridge, gill covers and paired eyes.
  float side=abs(p.y)/(.027+.076*smoothstep(-.265,.122,p.x));
  skin*=1.-.44*sq(sat(side));
  skin+=.12*exp(-sq((p.y-.022)/.021));
  float ridge=oval(p+vec2(.033,0.),vec2(.142,.008));
  skin+=.12*(1.-smoothstep(-aa,aa,ridge));
  float gill=length((p-vec2(.28,0.))*vec2(.8,1.))-.099;
  skin*=1.-.25*exp(-sq(gill/.004))*smoothstep(.013,.068,abs(p.y));
  vec2 eye=vec2(p.x-.263,abs(p.y)-.076);
  skin=mix(skin,vec3(.92,.54,.14),1.-smoothstep(.016-aa,.016+aa,length(eye)));
  skin=mix(skin,vec3(.024,.035,.045),1.-smoothstep(.012-aa,.012+aa,length(eye)));
  skin+=exp(-sq(length(eye-vec2(.003,.004))/.004));
  skin*=1.-.44*exp(-sq((p.x-.343+sq(p.y)*4.)/.004))*exp(-sq(p.y/.028));
  return skin;
}

void koi(inout vec3 col,vec2 p,vec2 offset,vec3 light,float id,float t){
  float phase=t*4.1+id*2.8;
  float a=.47+t*.29+2.0944*id+.14*sin(t*.56+id);
  vec2 ring=vec2(.72,.48)+.065*sin(t*.68+id);
  vec2 centre=ring*vec2(cos(a),sin(a));
  vec2 dir=normalize(ring*vec2(-sin(a),cos(a)));
  float size=1.15-.16*id;
  mat2 local=mat2(dir.x,-dir.y,dir.y,dir.x)/size;
  float height=(.76-.15*id)*uData.z;
  vec2 q=local*(p+offset*(1.-.34*height)-centre);
  vec2 shadow=local*(p+offset-centre+vec2(.11,.185)*height);
  if(min(length(q),length(shadow))>.78)return;
  float rays;
  shadow=bend(shadow,phase);
  float penumbra=.021+.055*height;
  float shape=min(body(shadow),fins(shadow,phase,rays)+.025);
  col*=1.-vec3(.82,.68,.53)*(1.-smoothstep(-penumbra,penumbra,shape));
  q=bend(q,phase);
  float d=body(q),fin=fins(q,phase,rays);
  float aa=1.2/(uView.z*uView.w*size);
  if(min(d,fin)>aa)return;
  vec3 color=scales(q,id,aa);
  vec3 silk=mix(vec3(1.,.78,.45),vec3(.91,.97,1.),id*.45);
  float opacity=(1.-smoothstep(-aa,aa,fin))*(.39+.26*rays);
  float fish=1.-smoothstep(-aa,aa,d);
  vec3 sun=vec3(.97,.95,.94)*(.73+.27*uData.y)+light*.44;
  vec3 water=vec3(.01,.047,.059)*(id+.4);
  col=mix(col,silk*sun+water,opacity);
  col=mix(col,color*sun+water,fish);
}

void main(){
  vec2 p=screen();
  float t=uTime,depth=uData.z;
  vec2 wave=ripples(p),slope;
  vec2 swell=vec2(noise(p*2.7+t*.17),noise(p*2.7+7.-t*.16))-.5;
  vec3 light=poolLight(p+.1*swell+.05*wave,t*.35,depth,slope);
  vec2 normal=slope*uData.x+wave*3.2;
  vec2 offset=(.016*normal+.019*swell)*depth;
  vec2 floorPos=p+offset;
  float canopy=fbm(floorPos*1.72+t*.034);
  float sun=smoothstep(.15,.67,canopy+.32-.49*abs(floorPos.y-.43*floorPos.x));
  vec3 color=stone(floorPos)*(.54+.57*sun);
  color*=vec3(.085,.25,.41)+vec3(1.,.89,.68)*sun*(.53+2.95*light)*uData.y;
  color*=exp(-vec3(.55,.18,.08)*depth);
  for(int i=2;i>=0;i--)koi(color,p,offset,light*sun*uData.y,float(i),t);
  if(uPointer.x> -9.5){
    vec2 delta=floorPos-uPointer.xy/uView.w;
    float pool=exp(-dot(delta,delta)*7.)*(.31+.36*uPointer.z);
    color+=pool*(color+vec3(.09,.14,.13)+light*.39);
  }
  float reflection=length(normal-vec2(-.67,.71)+.25*p);
  color+=vec3(.81,.95,1.)*(.19*exp(-sq(reflection/.36))+1.9*exp(-sq(reflection/.098)))*uData.y;
  color+=vec3(.015,.055,.08)*depth+vec3(.19,.32,.37)*dot(wave,wave);
  color*=1.-.51*smoothstep(.83,2.55,length(p)*uView.w);
  finish(grade(pow(1.-exp(-1.23*color),vec3(.78)),1));
}
