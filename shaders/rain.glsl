// Water as tiny lenses and a layer of condensation, inspired by Lucas Bebber.
// https://tympanus.net/codrops/2015/11/04/rain-water-effect-experiments/
uniform int uCount;
uniform vec4 uStroke[32]; // position, time, connected to previous point

float wiped(vec2 p){
  float clearGlass=0.;
  vec2 a=vec2(0.);
  for(int i=0;i<32;i++){
    if(i>=uCount)break;
    vec4 stroke=uStroke[i];
    vec2 b=stroke.xy;
    if(i==0||stroke.w==0.)a=b;
    vec2 v=b-a;
    vec2 d=p-a-v*sat(dot(p-a,v)/max(dot(v,v),.000001));
    float age=uTime-stroke.z;
    float f=1.-smoothstep(1.,4.,age);
    clearGlass=max(clearGlass,f*(1.-smoothstep(.085,.145,length(d))));
    a=b;
  }
  return clearGlass;
}
// Flatten the windward side of each sliding bead. Small drops stay on its trail.
vec4 rain(vec2 p,float rate,float seed){
  p.x+=seed;
  float col=floor(p.x);
  float shift=hash21(vec2(col,seed));
  float time=uTime*rate*(.45+shift);
  p.y+=6.*shift+time+.31*sin(2.6*time+15.*shift);
  float span=rate>0.?4.:1.;
  vec2 cell=vec2(1.,span);
  vec2 id=floor(p/cell);
  vec2 q=(fract(p/cell)-.5)*cell;
  float h=hash21(id+seed);
  float radius=.12+.17*hash21(id+22.);
  if(rate==0.)radius*=.65;
  q.x-=.36*(hash21(id-35.)-.5);
  q.x+=.044*sin(p.y*4.-time*3.9+7.*h);
  q.y*=rate>0.?(.83-.1*sin(time*3.)):1.;
  float intensity=smoothstep(h,h+.24,uData.x*(rate>0.?1.:.82));
  float trail=0.;
  if(rate>0.){
    trail=(1.-smoothstep(.026,.18,abs(q.x)))*intensity*smoothstep(0.,.23,q.y)*(1.-smoothstep(.46,1.55,q.y));
    if(q.y>.36){
      float bead=hash21(vec2(col,floor(q.y*5.)));
      radius*=.07+.21*bead;
      q.y=(fract(q.y*5.)-.5)*.2;
      q.x+=.06*(bead-.5);
      intensity*=trail;
    }
  }
  vec2 n=q/radius;
  float rr=dot(n,n);
  float film=(1.-smoothstep(.69,1.,rr))*intensity;
  return vec4(n*film,film,trail);
}
float lens(vec2 p,float radius,float blur){
  float r=length(p);
  float edge=max(.003,blur*.22);
  float spot=1.-smoothstep(radius-edge,radius+edge,r);
  return spot*(.66+.44*exp(-sq((r-radius)/edge)))+.21*exp(-r*r/(radius*radius*4.));
}
// Out-of-focus street lamps, traffic and their reflections on wet asphalt.
vec3 street(vec2 p,float blur){
  p.y+=.13;
  float road=max(-p.y,0.);
  if(road>0.){
    float water=noise(p*vec2(9.,173.)+uTime*.21)-.5;
    p.x+=water*(.026+road*.19);
    p.y=road*(.73+.22*water);
  }
  vec3 amber=vec3(1.5,.38,.074),blue=vec3(.037,.63,1.12),red=vec3(1.42,.025,.036);
  vec3 c=vec3(.008,.022,.061)+vec3(.021,.137,.21)*exp(-sq(p.x+.51)-p.y*1.6);
  c+=vec3(.052,.32,.39)*exp(-sq(p.x+.96)*2.7-sq(p.y-.51)*2.);
  c+=vec3(.51,.078,.05)*exp(-sq(p.x-.71)*3.6-sq(p.y-.42)*1.7);
  // Randomly lit windows. The focus changes within the freshly wiped region.
  for(int i=0;i<3;i++){
    float k=float(i);
    vec2 tile=vec2(.26,.29)/(1.+k*.56);
    vec2 id=floor((p+k*4.)/tile);
    float h=hash21(id+k*41.);
    vec2 local=mod(p+k*4.,tile)-.5*tile;
    vec2 offset=abs(local/tile);
    float mask=1.-smoothstep(.34,.5,max(offset.x,offset.y));
    local-=tile*.13*(vec2(hash21(id+13.),hash21(id-3.))-.5);
    vec3 hue=mix(blue,amber,smoothstep(-.48,.39,p.x+h-.5));
    float high=.22+.42*hash21(vec2(id.x,k))+.4*abs(p.x);
    float light=smoothstep(.53,.93,h)*(1.-smoothstep(high,high+.14,p.y));
    float radius=.012+.04*blur*(1.36-.39*k);
    c+=hue*light*lens(local,radius,.069*blur)*mask*(.25+.5*h);
  }
  for(int i=0;i<6;i++){
    float k=float(i);
    float lane=1./(1.+.42*k);
    vec2 lamp=vec2(abs(p.x-.07),p.y)-vec2(1.12,.89)*lane;
    vec3 tint=p.x<.07?vec3(.72,1.2,1.54):amber;
    c+=tint*lens(lamp,.014*lane+.069*blur,.056*blur)*lane*1.7;
    float f=fract(.11*uTime+.173*k);
    float z=.07+1.72*f*f;
    vec2 car=vec2(abs(p.x+.11-z*(mod(k,2.)-.5)),p.y)-vec2(.109*z,.047+.13*z);
    vec3 beam=mod(k,2.)>0.?red:vec3(.46,1.17,1.86);
    c+=beam*lens(car,.016*z+.035*blur,.044*blur)*smoothstep(.03,.26,f)*(1.-smoothstep(.81,1.,f))*2.1;
  }
  if(road>0.)c*=vec3(.69,.81,.95)*exp(-road*1.52);
  return c;
}
void main(){
  vec2 p=screen();
  float dry=wiped(p);
  vec2 q=p/uData.y;
  vec4 fast=rain(q*5.2,1.27,3.);
  vec4 small=rain(q*9.7,.83,29.);
  vec4 fixedDrops=rain(q*16.7,0.,47.);
  float trail=max(small.w,fast.w);
  vec4 wet=fast.z>small.z?fast:small;
  fixedDrops*=.77*(1.-trail);
  if(wet.z<fixedDrops.z)wet=fixedDrops;
  wet*=1.-dry;
  float clearGlass=max(dry,max(wet.z,.62*trail));
  float blur=mix(uData.z,.48,clearGlass);
  blur=mix(blur,.1,dry);
  vec2 normal=wet.xy;
  vec2 uv=p-.43*normal;
  uv.x+=.058*sin(uTime*.39);
  vec3 c=street(uv,blur);
  c*=1.-.68*length(normal);
  c+=wet.z*vec3(.48,.78,1.)*(1.6*exp(-sq(6.*length(normal-vec2(-.24,-.6))))
      +.43*exp(-sq(3.9*length(normal-vec2(.24,.62)))));
  c+=vec3(.04,.117,.13)*blur*(.27+noise(p*56.)*.11);
  c*=1.24/(1.+.28*dot(p,p));
  finish(grade(1.-exp(-c),1));
}
