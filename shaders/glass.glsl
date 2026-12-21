float blob(vec3 p){
  float t=.48*uTime;
  p.xz=rot(t*.7+uCamera.x)*p.xz;
  p.xy=rot(.58+sin(t)*.48)*p.xy;
  p.yz=rot(.5+uCamera.y)*p.yz;
  float f=uData.z;
  vec3 b=p;
  b.xz=rot(p.y*1.85*f)*b.xz;
  float torus=length(vec2(length(b.xy)-.56,b.z+.27*f*sin(5.*b.x+t)))-.22;
  vec3 center=vec3(.51*cos(t),.47*sin(t*1.4),.34*cos(t*.7));
  float d=length(p-center)-.43;
  float k=.27,h=sat(.5+.5*(torus-d)/k);
  float form=mix(torus,d,h)-k*h*(1.-h);
  return form+f*.077*(sin(p.x*7.+t)*cos(p.y*6.-t)+sin(p.z*8.-t)*cos(p.x*4.));
}
vec3 norm(vec3 p){
  vec2 e=vec2(.001,0);
  return normalize(vec3(blob(p+e.xyy)-blob(p-e.xyy),blob(p+e.yxy)-blob(p-e.yxy),blob(p+e.yyx)-blob(p-e.yyx)));
}
// Soft boxes and coloured strips reflected in the curved interface.
vec3 studio(vec3 d){
  vec3 c=vec3(.045,.031,.091);
  c+=vec3(.53,.51,1.)*smoothstep(.12,.9,d.y);
  c+=vec3(.98,.31,.68)*pow(sat(-d.x),3.);
  c+=vec3(.15,.94,1.2)*pow(sat(d.x),3.);
  c+=vec3(1.,.76,.54)*pow(sat(-d.y),4.);
  c+=2.*smoothstep(.89,.95,cos(d.y*9.+d.z*2.))*smoothstep(.13,.65,abs(d.x));
  c+=vec3(1.3,1.45,1.6)*smoothstep(.95,.99,cos(d.x*10.-.4))*sat(d.y*2.);
  return c;
}
vec3 backdrop(vec2 p){
  float wave=p.y+.19*cos(p.x*2.2+uTime*.19);
  return mix(vec3(.042,.032,.088),vec3(.26,.22,.46),exp(-sq(wave+.12)*4.-sq(p.x)*.42))
    +vec3(.15,.02,.08)*exp(-sq(wave-.25)*7.);
}
void main(){
  vec2 p=screen();
  vec3 ro=vec3(0.,0.,3.15), rd=normalize(vec3(p,-3.));
  vec3 col=backdrop(p);
  float t=1.55;
  bool hitGlass=false;
  for(int i=0;i<90;i++){
    float d=blob(ro+t*rd);
    if(d<.001){hitGlass=true;break;}
    if(t>4.6)break;
    t+=d*.63;
  }
  if(hitGlass){
    vec3 pos=ro+t*rd,n=norm(pos);
    float fresnel=.065+.935*pow(1.-sat(-dot(rd,n)),4.2);
    vec3 inside=refract(rd,n,1./uData.x);
    vec3 hit=pos+inside*.009;
    for(int i=0;i<62;i++){
      float stepSize=-blob(hit);
      if(stepSize<.0006)break;
      hit+=inside*.72*stepSize;
    }
    vec3 endNormal=-norm(hit);
    float thickness=length(hit-pos);
    vec3 transmit=vec3(0.);
    for(int i=0;i<3;i++){
      vec3 exitRay=refract(inside,endNormal,uData.x+(float(i)-1.)*uData.y*.105);
      if(dot(exitRay,exitRay)<.001)exitRay=reflect(inside,endNormal);
      transmit[i]=studio(exitRay)[i];
    }
    vec3 refl=studio(reflect(rd,n));
    col=mix(transmit*exp(-vec3(.97,1.23,.56)*thickness),refl,fresnel);
    col+=.24*refl+.07*vec3(.14,.25,.94);
    col=1.-exp(-col*1.68);
  }
  finish(grade(col,0));
}
