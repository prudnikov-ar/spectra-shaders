// Optical study after PhET's Bending Light, with exaggerated dispersion.
// https://phet.colorado.edu/en/simulation/bending-light
const vec2 leftN=vec2(-.9063078,.4226183),rightN=vec2(.9063078,.4226183);
const float height=1.24;
const vec3 ice=vec3(.54,.77,1.);
float face(vec2 p){
  return max(dot(rightN,vec2(abs(p.x),p.y)),-height-p.y);
}
float beamDist(vec2 p,vec2 d){return dot(p,vec2(d.y,-d.x));}
float line(float x,float w){return 1./(1.+sq(x/w));}
float segment(vec2 p,vec2 a){
  return length(p-a*clamp(dot(p,a)/dot(a,a),-1.,1.));
}
vec3 spectrum(float t){
  float red=1.-smoothstep(.16,.38,t)+.46*smoothstep(.77,1.,t);
  float green=smoothstep(.05,.30,t)*(1.-smoothstep(.56,.78,t));
  float blue=smoothstep(.40,.65,t);
  return vec3(red,.85*green,blue);
}
// Trace the two limiting wavelengths to the second surface, then into air.
float path(vec2 p,vec2 entry,vec2 direction,float index,out vec2 hit,out vec2 bounce){
  vec2 ray=refract(direction,leftN,1./index);
  hit=entry-ray*dot(entry,rightN)/dot(ray,rightN);
  bounce=reflect(ray,rightN);
  if(dot(p,rightN)<0.)return beamDist(p-entry,ray);
  return beamDist(p-hit,refract(ray,-rightN,index));
}
float glint(vec2 p){
  float d=length(p);
  return 4.*line(d,.011)+.55*line(d,.052)+.23*exp(-3.*abs(p.x)-240.*abs(p.y));
}
float reflection(vec2 p,vec2 hit,vec2 ray,float aa){
  // The reflected ray can reach the left wall before it reaches the base.
  float bottom=(-height-hit.y)/ray.y;
  float wall=-dot(hit,leftN)/max(.001,dot(ray,leftN));
  vec2 contact=hit+ray*min(bottom,wall);
  float trace=line(beamDist(p-hit,ray),.005);
  vec2 up=ray*vec2(1.,-1.);
  trace+=.64*line(beamDist(p-contact,up),.005)*smoothstep(0.,.04,wall-bottom);
  return trace*(1.-smoothstep(-aa,aa,face(p)))+.31*glint(p-contact);
}
float motes(vec2 p){
  vec2 cell=floor(p),f=fract(p)-.5;
  float id=hash21(cell);
  f+=.32*sin(vec2(6.,13.)*id+vec2(.34,.23)*uTime);
  return exp(-dot(f,f)*155.)*pow(id,5.);
}
void main(){
  float t=uTime,aa=.8/(uView.z*uView.w);
  vec2 p=screen()+vec2(.16,-.70-.023*sin(.85*t));
  vec2 mouse=uPointer.x< -9.?vec2(0.):tanh(uPointer.xy/uView.w);
  vec2 entry=vec2(.4663077,1.)*(-.66+.21*mouse.y+.045*sin(.52*t));
  float angle=radians(17.+uData.z+5.*mouse.x+1.4*sin(.39*t));
  vec2 direction=vec2(cos(angle),sin(angle));
  float spread=.174*pow(uData.x,.56);
  vec2 redHit,blueHit,redBounce,blueBounce;
  float red=path(p,entry,direction,1.353-spread,redHit,redBounce);
  float blue=path(p,entry,direction,1.353+spread,blueHit,blueBounce);
  float power=uData.y*(1.+.85*uPointer.z);

  // Through the polished front, the back face and bevels remain visible.
  vec2 halfDepth=vec2(-.104+.025*sin(.38*t),-.059+.016*cos(.48*t));
  vec2 corner=vec2(height*.4663077,-height);
  float front=face(p-halfDepth),back=face(p+halfDepth);
  float edge=min(segment(p,halfDepth),min(segment(p-corner,halfDepth),
                                          segment(p-corner*vec2(-1.,1.),halfDepth)));
  float section=dot(p,rightN)/dot(halfDepth,rightN);
  float along=(p-halfDepth*section).y;
  float side=(1.-smoothstep(1.-aa,1.+aa,abs(section)))*step(-height,along)*step(along,0.);
  float inside=1.-smoothstep(-aa,aa,front);
  float mist=fbm(p*2.+vec2(-.057,.115)*t);
  float dust=motes(p*23.+.43*t);
  if(uQuality>0)dust+=.68*motes(p*46.-.61*t);
  float cloud=exp(-.52*sq(p.x)-1.4*sq(p.y+.6));
  vec3 col=vec3(.006,.007,.021)+vec3(.06,.087,.18)*cloud*(.17+mist);
  col+=vec3(.09,.018,.07)*exp(-2.*length(p-vec2(.6,-1.)))*mist;
  col+=ice*dust*(.24*cloud+.05);

  float gloss=p.x+.51*p.y+.58+.14*sin(.58*t);
  vec3 crystal=vec3(.014,.031,.066)+ice*(.16*line(gloss,.065)+.067*line(gloss-.19,.27));
  crystal+=ice*line(front,.040)*.26+vec3(.46,.23,.68)*line(back,.047)*.34;
  crystal+=vec3(.04,.08,.19)*smoothstep(-.19,.0,back);
  crystal+=ice*line(front+.024,.002)*.53;
  col=mix(col,crystal,inside);
  vec3 facet=vec3(.025,.046,.092)+ice*(.13+.10*section);
  facet+=ice*(.56*line(section+.54,.11)+.31*line(section-.8,.05));
  facet+=vec3(.29,.12,.35)*line(along-.19*section+.38,.068);
  col+=side*facet;
  float bevel=line(front,max(aa,.003))+line(edge,max(aa,.003))+.54*line(back,max(aa,.002));
  col+=ice*bevel*(.52+.32*sin(p.y*16.+p.x*12.+t))+.14*ice*line(front,.026);
  col+=ice*.41*(glint(p-halfDepth)+glint(p-corner+halfDepth));
  col+=vec3(1.,.65,.36)*.27*glint(p-corner*vec2(-1.,1.)-halfDepth);

  vec3 rays=vec3(1.,.38,.14)*.36*reflection(p,redHit,redBounce,aa);
  rays+=vec3(.2,.43,1.)*.36*reflection(p,blueHit,blueBounce,aa);
  float d=abs(beamDist(p-entry,direction));
  if(dot(p,leftN)>0.){
    rays+=vec3(.83,.91,1.)*(3.8*line(d,max(.006,aa))+.32*line(d,.034)+.075*line(d,.126));
  }else{
    float width=max(.001,red-blue);
    float band=sat(red/width);
    float outside=max(-red,blue);
    float soft=.012+.027*width;
    float core=1.-smoothstep(-soft,soft,outside);
    float glow=exp(-max(0.,outside)*13.);
    vec3 tint=mix(vec3(1.),spectrum(band),smoothstep(.006,.124,width));
    float fiber=noise(vec2(band*74.,t*.16));
    rays+=tint*(core*(1.22+.61*fiber)+.32*glow+.51*line(outside,soft));
  }
  rays*=.5+.89*mist+1.7*dust;
  rays+=ice*glint(p-entry);
  rays+=vec3(1.,.54,.15)*glint(p-redHit)+vec3(.39,.55,1.)*glint(p-blueHit);
  col+=power*rays;
  finish(grade(1.-exp(-col),5));
}
