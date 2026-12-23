// An orrery in a sun court. Soft visibility using signed distances, as in
// https://www.joaocosta.eu/Talks/RayMarching/
mat2 orbit,tilt;
vec3 moon;

float box(vec3 p,vec3 size){
  vec3 d=abs(p)-size;
  return length(max(d,0.))+min(0.,max(max(d.x,d.y),d.z));
}
float plinth(vec3 p,vec2 size){
  vec2 d=vec2(length(p.xz),p.y)-size;
  return length(max(d,0.))+min(max(d.x,d.y),0.);
}
float hoop(vec3 p,float radius,float wire){
  return length(vec2(length(p.xy)-radius,p.z))-wire;
}
vec2 court(vec3 p){
  float stone=p.y;
  // Two turned stone steps, plus the stair on the far side of the court.
  stone=min(stone,plinth(p,vec2(1.14,.135))-.019);
  stone=min(stone,plinth(p,vec2(.97,.27))-.014);
  vec3 stair=p-vec3(-2.12,0.,-.45);
  float stepNo=clamp(floor((.96-stair.z+stair.y)*2.),0.,6.);
  float run=stepNo*.25;
  stone=min(stone,box(stair-vec3(0.,0.,-.76-run),vec3(.766,.25+run,1.72))-.012);

  // Arcades cut from terracotta walls. The rear row opens to the sky.
  vec3 arcade=p-vec3(0.,1.33,-2.85);
  float x=mod(arcade.x+1.13,2.26)-1.13;
  float arch=length(vec2(x,max(arcade.y,0.)));
  float wall=max(max(abs(arcade.z)-.245,arcade.y-1.35),.82-arch)-.021;
  vec3 side=p-vec3(2.48,1.35,-.45);
  float gate=length(vec2(side.z,max(side.y,0.)));
  wall=min(wall,max(box(side,vec3(.24,1.55,1.5)),.98-gate)-.021);
  vec2 result=stone<wall?vec2(stone,0.):vec2(wall,1.);

  vec3 q=p-vec3(0.,1.18,0.);
  float orb=length(q)-.423;
  if(orb<result.x)result=vec2(orb,2.);
  float gold=length(q-moon)-.124;
  q.xz=orbit*q.xz;
  gold=min(gold,hoop(q,.797,.038));
  q.yz=tilt*q.yz;
  gold=min(gold,hoop(q,.656,.022));
  if(gold<result.x)result=vec2(gold,3.);
  return result;
}
vec3 normal(vec3 p){
  vec2 e=vec2(.0008,-.0008);
  return normalize(e.xyy*court(p+e.xyy).x+e.yyx*court(p+e.yyx).x+
                   e.yxy*court(p+e.yxy).x+e.xxx*court(p+e.xxx).x);
}
// The cone from the receiver widens with distance to the occluder.
float sunlight(vec3 p,vec3 light){
  float distanceAlong=.016,visibility=1.,previous=100.;
  float spread=uData.x*.23;
  for(int i=0;i<52;i++){
    if(i>=28+uQuality*8)break;
    vec3 q=p+light*distanceAlong;
    if(q.y>3.||distanceAlong>8.)break;
    float h=court(q).x;
    if(h<.0007)return 0.;
    // Estimate clearance between consecutive samples to soften scalloped edges.
    float offset=min(.5*h*h/previous,h*.95);
    float clearance=sqrt(h*h-offset*offset);
    visibility=min(visibility,clearance/(max(.001,distanceAlong-offset)*spread));
    previous=h;
    distanceAlong+=max(.008,h*.92);
  }
  return smoothstep(0.,1.,visibility);
}
float occlusion(vec3 p,vec3 n){
  float sum=0.,weight=1.;
  for(int i=0;i<5;i++){
    float h=.024+.032*sq(float(i));
    sum+=weight*max(0.,1.-court(p+h*n).x/h);
    weight*=.85;
  }
  return exp(-sum*.64);
}
vec3 sky(vec3 d){
  return mix(vec3(.85,.84,.72),vec3(.029,.31,.58),smoothstep(-.08,.28,d.y));
}
void main(){
  vec2 uv=screen();
  float t=uTime*.38;
  orbit=rot(-.39-.65*sin(t));
  tilt=rot(1.14+.64*sin(t*1.37));
  moon=vec3(.8*cos(t+.86),.8*sin(t+.86),0.);
  moon.xz=moon.xz*orbit;
  float yaw=.19-.54*tanh(uCamera.x-.25),pitch=.26+uCamera.y*.15;
  vec3 axis=vec3(sin(yaw),0.,cos(yaw));
  vec3 up=vec3(0.,1.,0.);
  vec3 look=-axis*cos(pitch)-up*sin(pitch);
  vec3 right=cross(look,up)/cos(pitch);
  vec3 ro=vec3(0.,.94,0.)-look*5.9;
  vec3 rd=normalize(look*3.72+uv.x*right+uv.y*cross(right,look));
  bool activePointer=uPointer.x> -9.5;
  float bearing=activePointer?yaw+1.85*tanh(uPointer.x):-.95+.59*sin(.51*t);
  float elevation=radians(uData.z)+(activePointer?.42*tanh(uPointer.y):0.);
  float sunAngle=clamp(elevation,.075,1.5);
  vec3 light=vec3(sin(bearing)*cos(sunAngle),sin(sunAngle),cos(bearing)*cos(sunAngle));
  vec3 c=sky(rd);
  float dist=.12;
  vec2 hit;
  for(int i=0;i<106;i++){
    hit=court(ro+rd*dist);
    if(hit.x<.001||dist>24.)break;
    dist+=hit.x;
  }
  if(hit.x<.001){
    vec3 p=ro+dist*rd,n=normal(p);
    float ao=occlusion(p,n);
    float diffuse=sat(dot(n,light));
    float direct=diffuse>0.?sunlight(p+.003*n,light):0.;
    vec3 clay=vec3(.81,.64,.45);
    if(hit.y==1.)clay=vec3(.68,.175,.073);
    if(hit.y==2.)clay=vec3(.018,.25,.31);
    vec3 ref=reflect(rd,n);
    vec3 bounce=mix(vec3(.39,.126,.059),vec3(.105,.19,.39),n.y*.5+.5);
    vec3 sun=vec3(2.85,1.72,.89)*uData.y;
    float rough=noise3(p*138.)-.5;
    float plaster=.89+.17*noise3(p*4.)+.12*noise3(p*48.)+.19*rough;
    c=clay*plaster*(bounce*ao+sun*direct*diffuse);
    if(hit.y==2.){
      c+=vec3(.2,.39,.48)*(.09+pow(1.-sat(-dot(rd,n)),3.))*ao;
      c+=sun*direct*pow(sat(dot(ref,light)),94.);
    }else if(hit.y==3.){
      vec3 band=mix(vec3(.35,.14,.044),vec3(.99,.83,.5),smoothstep(-.1,.02,ref.y));
      band*=.31+.74*abs(sin(5.*ref.y+ref.z*2.))+.13*rough;
      band+=1.4*exp(-sq(11.*ref.y));
      c=vec3(.95,.51,.135)*ao*(band+sun*direct*(.52*diffuse+7.*pow(sat(dot(ref,light)),50.)));
    }
    c=mix(c,sky(rd),smoothstep(6.,21.,dist));
  }
  // Warm highlights over the cool skylight in the shadowed archways.
  c=1.-exp(-c*1.09);
  c*=1.-.38*smoothstep(.35,2.7,length(uv)*uView.w);
  finish(grade(pow(c,vec3(.61)),2));
}
