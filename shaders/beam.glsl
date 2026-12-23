in vec2 offset;
flat in vec4 band;
flat in float span;
uniform float uBands;
vec3 spectrum(float t){
  return vec3(1.-smoothstep(.19,.37,t)+.52*smoothstep(.76,1.,t),
              smoothstep(.05,.29,t)*(1.-smoothstep(.49,.75,t)),
              smoothstep(.4,.61,t));
}
void main(){
  float px=1./(uView.z*uView.w);
  float x=clamp(offset.x,0.,span);
  float outside=abs(x-offset.x);
  float d=length(vec2(outside,offset.y));
  float arc=band.y+x-uTime*1.02;
  float spark=exp(-sq(16.*(mod(arc,2.64)-1.32)));
  float endpoint=length(vec2(span-offset.x,offset.y));
  float impact=exp(-sq(endpoint/.011))+.093*exp(-sq(endpoint/.034));
  float w=max(.0024,px*.87);
  vec3 c;
  if(band.x<0.){
    float core=exp(-sq(d/w))*min(1.,.0045/w);
    float glow=.18*exp(-sq(d/.012))+.08*exp(-sq(d/.042));
    c=vec3(.9,.96,1.)*core*1.52+vec3(.49,.72,1.)*(glow+impact+.73*spark*exp(-sq(d/.021)));
  }else{
    float gap=mix(band.z,band.w,x/span);
    float width=max(w,min(.048,gap*.81));
    float cover=exp(-sq(offset.y/width)-sq(outside/w));
    float halo=exp(-sq(d/(.018+width)));
    float power=mix(2.28/uBands,.48,smoothstep(0.,.008,gap))/(1.+gap*4.);
    c=spectrum(band.x)*(power*(cover*(1.+.56*spark)+halo*(.095+.32*spark))+impact*.068);
    c*=1.-smoothstep(.047,.075,outside);
  }
  fragColor=vec4(c,0.);
}
