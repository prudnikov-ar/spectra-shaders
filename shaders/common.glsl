#version 300 es
precision highp float;
precision highp sampler2D;
out vec4 fragColor;

uniform vec2 uResolution;
uniform vec4 uView; // optical centre in pixels, radius, zoom
uniform vec2 uCamera;
uniform vec3 uPointer;
uniform vec3 uData;
uniform float uTime;
uniform int uPalette;
uniform int uQuality;
uniform sampler2D uNoise;
const float PI = 3.14159265;

vec2 screen(){return (gl_FragCoord.xy-uView.xy)/uView.z/uView.w;}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
float sat(float x){return clamp(x,0.,1.);}
float sq(float x){return x*x;}
float hash21(vec2 p){
  vec3 h=fract(p.xyx*vec3(.1031,.1030,.0973));
  h+=dot(h,h.yzx+33.33);
  return fract((h.x+h.y)*h.z);
}
float noise(vec2 p){
  vec2 i=floor(p), f=fract(p);
  f=f*f*(3.-2.*f);
  return textureLod(uNoise,(i+.5+f)/256.,0.).r;
}
float noise3(vec3 p){
  vec3 i=floor(p),f=fract(p);
  f=f*f*(3.-2.*f);
  vec2 uv=i.xy+vec2(37,17)*i.z+f.xy;
  vec2 n=textureLod(uNoise,(uv+.5)/256.,0.).rg;
  return mix(n.x,n.y,f.z);
}
float fbm(vec2 p){
  float n=0.,w=.51;
  for (int i=0;i<6;i++){
    n+=w*noise(p);
    p=mat2(1.63,-1.18,1.18,1.63)*p+12.34;
    w*=.495;
  }
  return n;
}
// Gradients share a linear intensity scale with a white-hot centre.
vec3 heat(float t){
  t=max(t,0.);
  vec3 outer=vec3(.32,.11,.76), mid=vec3(1.,.43,.54),core=vec3(1.,.83,.71);
  if(uPalette==1){outer=vec3(.093,.19,.55);mid=vec3(.12,.72,1.);core=vec3(.5,1.,1.);}
  if(uPalette==2){outer=vec3(.56,.045,.022);mid=vec3(1.,.35,.04);core=vec3(1.,.84,.39);}
  if(uPalette==3){outer=vec3(.025,.24,.32);mid=vec3(.02,.89,.55);core=vec3(.68,1.,.81);}
  if(uPalette==4){outer=vec3(.28,.026,.65);mid=vec3(.97,.11,.69);core=vec3(1.,.67,.84);}
  if(uPalette==5){outer=vec3(.28);mid=vec3(.64);core=vec3(.92);}
  vec3 tint=mix(outer,mid,smoothstep(.26,1.65,t));
  tint=mix(tint,core,smoothstep(1.5,3.,t));
  return 1.-exp(-tint*t);
}
vec3 grade(vec3 c,int natural){
  if(uPalette==natural) return c;
  return heat(dot(c,vec3(.34,.5,.16))*2.4);
}
float grain(){return (hash21(gl_FragCoord.xy)-.5)/155.;}
void finish(vec3 c){
  fragColor=vec4(max(vec3(0),c+grain()),1.);
}
