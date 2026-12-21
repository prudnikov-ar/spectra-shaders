// Mandelbulb in spherical coordinates. The orbit trap controls surface colour.
vec2 bulb(vec3 p){
  vec3 z=p;
  float dr=1.,r=length(p),trap=10.;
  float power=uData.x;
  for(int i=0;i<12;i++){
    if(r>3.5 || i>7+uQuality) break;
    float theta=acos(clamp(z.z/max(r,1e-7),-1.,1.))*power;
    float phi=atan(z.y,z.x)*power;
    float a=pow(r,power-1.);
    dr=a*power*dr+1.;
    z=r*a*vec3(sin(theta)*cos(phi),sin(theta)*sin(phi),cos(theta))+p;
    r=length(z);
    trap=min(trap,abs(z.y)+.26*abs(z.x));
  }
  return vec2(.5*r*log(max(r,1.e-7))/dr,trap);
}
vec3 normal(vec3 p,float eps){
  vec2 h=vec2(1.,-1.)*eps;
  return normalize(h.xyy*bulb(p+h.xyy).x+h.yyx*bulb(p+h.yyx).x+
                   h.yxy*bulb(p+h.yxy).x+h.xxx*bulb(p+h.xxx).x);
}
void main(){
  vec2 uv=screen();
  vec3 ro=vec3(0,0,3.36),rd=normalize(vec3(uv,-2.4));
  mat2 pitch=rot(.32+uCamera.y),yaw=rot(.43+uTime*.126+uCamera.x);
  ro.yz=pitch*ro.yz;rd.yz=pitch*rd.yz;
  ro.xz=yaw*ro.xz;rd.xz=yaw*rd.xz;
  float t=1.8, trap=0.,iter=0.;
  float eps=.0013/uView.w;
  bool hit=false;
  for(int i=0;i<118;i++){
    vec2 scene=bulb(ro+t*rd);
    trap=scene.y;
    if(scene.x<eps){hit=true;break;}
    t+=scene.x*.88;
    iter+=1.;
    if(t>4.95 || i>62+uQuality*17)break;
  }
  vec3 col=vec3(.018,.018,.041)+vec3(.15,.07,.035)*exp(-dot(uv,uv));
  if(hit){
    vec3 p=ro+t*rd, n=normal(p,eps*.78);
    vec3 light=normalize(vec3(-.8,1.,.55));
    float shadow=1.,dist=eps*3.;
    for(int i=0;i<16;i++){
      float d=bulb(p+n*eps*2.+light*dist).x;
      shadow=min(shadow,12.*d/dist);dist+=clamp(d,.004,.22);
      if(d<.0002||dist>.9)break;
    }
    float ao=exp(-.019*iter*uData.y);
    float diff=sat(dot(n,light))*sat(shadow);
    float rim=pow(1.-sat(-dot(n,rd)),2.);
    vec3 base=mix(vec3(.87,.36,.14),vec3(1.,.905,.74),pow(sat(trap*2.7),.46));
    col=base*(.19+1.35*diff)*ao+vec3(.16,.33,.64)*sat(-n.x)*ao*.9;
    col+=.48*vec3(.95,.76,.6)*rim*ao;
    col+=.65*pow(sat(dot(reflect(rd,n),light)),17.)*sat(shadow);
    col*=uData.z;
  }
  finish(grade(col,2));
}
