#version 300 es
precision highp float;
uniform vec2 uResolution;
uniform vec4 uView;
uniform vec2 uCamera;
uniform vec3 uPointer;
uniform vec3 uData;
uniform float uTime;
out float energy;
out float tint;

float hash(uint n) {
  n^=n>>16;
  n*=0x7feb352du;
  n^=n>>15;
  n*=0x846ca68bu;
  return float(n^(n>>16))*(1./4294967296.);
}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
void main(){
  uint id=uint(gl_VertexID);
  float a=hash(id*3u), b=hash(id*3u+1u), c=hash(id*3u+2u);
  float t=uTime*.32;
  float seed=float(gl_VertexID%5);
  float x=4.8*a-2.4;
  float s=x*2.55+t+seed*.77;
  float w=.16+.09*cos(s+t);
  float radius=w*pow(b,.58)+.29+.2*sin(s*.8+seed+t);
  float angle=seed*1.2+sin(s*.67+seed)*1.85+b*1.1+(c-.5)*(.11+1.45*b*b);
  vec3 p=vec3(x,radius*cos(angle),radius*sin(angle));
  p.y+=.24*sin(x*2.35+t*.84)+.105*sin(4.*x-1.3*t+seed);
  p.z+=.25*cos(s*.64);
  p.yz=rot(t*.42+uCamera.y)*p.yz;
  p.xz=rot(uCamera.x)*p.xz;
  p.xy=rot(.23)*p.xy;
  p.xy+=(vec2(hash(id+123u),hash(id+7482u))-.5)*(.007+.56*pow(c,11.));
  vec2 screenPoint=p.xy*3./(3.-p.z)*uView.w;
  vec2 delta=screenPoint-uPointer.xy;
  float dist=length(delta);
  float force=exp(-dist*dist*3.7)*uData.z;
  if(force>.0001){
    delta=rot(force*1.6)*delta;
    float k=uPointer.z>0.?max(.18,1.-force*.83):1.+1.52*force;
    screenPoint=uPointer.xy+delta*k;
  }
  gl_Position=vec4(2.*(screenPoint*uView.z+uView.xy)/uResolution-1.,0.,1.);
  float bright=pow(c,18.)+.005;
  gl_PointSize=clamp(uData.y*(.85+bright*2.)*uView.z/320.,1.,6.);
  tint=clamp(.46+.28*sin(s*.53+b*1.8)+.16*p.z+force,.0,1.);
  energy=(.048+.12*b+.64*bright+.082*force)*(.85+.42*p.z)*pow(2./uData.x,.61);
  energy*=(1.-smoothstep(1.25,2.4,abs(x)))*min(1.,uView.z/250.);
}
