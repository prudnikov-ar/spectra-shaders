// Two finite light sources in a flat distance field. See Ryan Kaplan's
// https://www.rykap.com/2020/09/23/distance-fields/
mat2 gate;
float wall(vec2 p,vec2 halfSize){
  vec2 d=abs(p)-halfSize;
  return min(max(d.x,d.y),0.)+length(max(d,0.))-.018;
}
float plan(vec2 p){
  // A revolving central shutter and four stone piers.
  float d=wall(gate*p,vec2(.026,.214));
  vec2 q=abs(p);
  d=min(d,length(q-vec2(.36,.39))-.097);
  d=min(d,length(q-vec2(.846,.169))-.07);
  vec2 corner=q-vec2(.8,.692);
  d=min(d,wall(corner,vec2(.227,.036)));
  d=min(d,wall(corner-vec2(.19,-.10),vec2(.037,.12)));
  d=min(d,wall(q-vec2(.131,.817),vec2(.038,.153)));
  // More columns beyond the court, visible when zooming out.
  vec2 grid=vec2(.62,.48);
  vec2 post=q-grid*round(q/grid);
  return min(d,min(length(vec2(min(post.x,q.x-1.24),post.y)),
                   length(vec2(post.x,min(post.y,q.y-1.44))))-.092);
}
vec2 gradient(vec2 p){
  vec2 e=vec2(.001,0.);
  vec2 g=vec2(plan(p+e.xy)-plan(p-e.xy),plan(p+e.yx)-plan(p-e.yx));
  return g/max(.00001,length(g));
}
vec2 place(vec2 p){
  float clearance=plan(p);
  if(clearance<.045){
    vec2 n=gradient(p);
    p+=(dot(n,n)<.5?vec2(1.,0.):n)*(.045-clearance);
  }
  return p;
}
// At each step, compare signed clearance to the width of the cone that
// connects this pixel to the lamp. Keep marching through partial occlusion.
float visibility(vec2 p,vec2 dir,float range,float radius){
  float t=.001,visible=1.;
  for(int i=0;i<56;i++){
    if(t>=range||i>=32+8*uQuality)break;
    float d=plan(p+dir*t);
    float cone=max(.0001,radius*t/range);
    visible=min(visible,d/cone);
    if(visible<=-1.)return 0.;
    t+=max(.0015,max(.72*d,.27*cone));
  }
  return smoothstep(-1.,1.,visible);
}
vec3 lightAt(vec2 p,vec2 source,vec3 color,float power,float d,vec2 n,float aa){
  vec2 v=source-p;
  float dist=max(length(v),.00001);
  vec2 dir=v/dist;
  float radius=.126*uData.x;
  float core=.026+.22*radius;
  vec3 light=color*(.071*exp(-sq(dist/.19))+.79*exp(-sq(dist/.064)));
  light+=vec3(4.,3.64,3.5)*(1.-smoothstep(core-aa,core+aa,dist));
  if(d>-.018){
    vec2 surface=p+n*max(.002-d,0.);
    float vis=visibility(surface,dir,dist,min(radius,.84*plan(source)));
    float falloff=1./(1.+sq(dist*3.5/uData.y));
    float edge=exp(-sq(d/.009))*sat(dot(n,dir));
    float pool=(1.-smoothstep(.35,2.4,dist/uData.y))*.88;
    light+=vis*falloff*(color*(pool+edge*2.)+edge*.7);
  }
  return power*light;
}
void main(){
  vec2 p=screen();
  float aa=1./(uView.z*uView.w);
  float t=uTime*.69;
  gate=rot(.39+.64*sin(t));
  vec2 torch=vec2(-.43+.19*sin(.73*t),.22*sin(t+.37));
  if(uPointer.x> -9.5)torch=uPointer.xy/uView.w;
  vec2 other=vec2(.5+.164*sin(t+.44),-.244*cos(.84*t+.62));
  float d=plan(p);
  vec2 n=abs(d)<.045?gradient(p):vec2(0.);
  vec3 gold=vec3(1.65,.54,.092),ice=vec3(.047,.71,1.49);
  vec3 light=lightAt(p,place(torch),gold,1.44+1.65*uPointer.z,d,n,aa);
  if(uData.z>0.)light+=lightAt(p,place(other),ice,uData.z*1.56,d,n,aa);

  // Dark inlaid tiles and a fine double bevel around each obstacle.
  vec2 grid=abs(fract(p*5.)-.5);
  float line=smoothstep(.493-5.*aa,.5,max(grid.x,grid.y));
  float rock=noise(120.*p)*.09+.12*noise(38.*p)+.12*noise(9.*p);
  vec3 floorColor=vec3(.009,.016,.032)+light*(.88+rock-.22*line);
  vec3 stone=vec3(.019,.026,.048)*(.69+rock*1.5);
  stone+=vec3(.053,.067,.087)*exp(-sq((d+.012)/.002));
  stone+=light*exp(-sq(d/.008));
  vec3 c=mix(stone,floorColor,smoothstep(-aa,aa,d));
  c*=1.-.42*smoothstep(.73,2.28,length(p)*uView.w);
  finish(grade(pow(1.-exp(-c),vec3(.69)),1));
}
