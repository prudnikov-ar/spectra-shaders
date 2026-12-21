// Wind-driven wave spectrum. Each octave advects the next set of crests.
float waves(vec2 p,int count){
  float f=1.42,w=.52,total=0.,a=1.85;
  p*=vec2(.72,1.09);
  float t=uTime*1.25;
  for(int i=0;i<12;i++){
    if(i>=count)break;
    vec2 dir=vec2(cos(a),sin(a));
    float phase=dot(dir,p)*f+t*sqrt(f)*uData.y;
    float h=exp(sin(phase)-1.);
    p-=dir*h*cos(phase)*w*.36;
    total+=w*h;
    f*=1.72;w*=.595;a+=2.398;
  }
  return (total-.48)*.73*uData.x;
}
vec3 skyColor(vec3 d,vec3 sun){
  float power=max(0.,dot(d,sun));
  float haze=exp(-max(0.,d.y)*5.1);
  vec3 color=mix(vec3(.055,.18,.39),vec3(.7,.887,.97),haze);
  vec2 cloud=d.xz/max(d.y+.075,.02);
  float layer=fbm(cloud*vec2(.9,1.7)+uTime*.043);
  color=mix(color,vec3(.92,.87,.91),smoothstep(.47,.81,layer)*.73);
  color+=vec3(1.,.65,.4)*(.48*pow(power,18.)+.5*pow(power,125.)+3.*pow(power,2000.));
  return color;
}
void main(){
  vec2 p=screen();
  vec3 ro=vec3(uCamera.x,1.32,-uTime*.24);
  vec3 rd=normalize(vec3(p.x,p.y-.29+uCamera.y*.53,1.62));
  rd.xz=rot(.4*uCamera.x)*rd.xz;
  vec3 sun=normalize(vec3(-.41,sin(radians(uData.z)),.98));
  vec3 sky=skyColor(rd,sun),col=sky;
  if(rd.y<-.009){
    int octaves=uQuality==0?5:7;
    float t=max(.01,(ro.y-uData.x*.7)/-rd.y);
    for(int i=0;i<25;i++){
      vec3 pos=ro+rd*t;
      float d=pos.y-waves(pos.xz,octaves);
      if(d<.002||t>130.)break;
      t+=d/(.35-rd.y);
    }
    vec3 hit=ro+rd*t;
    float eps=clamp(t*t*.00048,.004,.21);
    int detail=uQuality==0?8:11;
    float h=waves(hit.xz,detail);
    vec2 side=vec2(eps,0.);
    vec3 n=normalize(vec3(h-waves(hit.xz+side.xy,detail),eps,h-waves(hit.xz+side.yx,detail)));
    n=normalize(mix(n,vec3(0,1,0),.5*smoothstep(8.,62.,t)));
    vec3 reflected=reflect(rd,n);
    float fresnel=.065+.93*pow(sat(1.-dot(-rd,n)),4.);
    vec3 water=vec3(.001,.084,.155)+vec3(.0,.3,.38)*pow(sat(.42+h*.99+.2*n.z),2.);
    water+=vec3(.01,.47,.39)*max(0.,h)*sat(.78+dot(n,-sun));
    vec3 light=skyColor(vec3(reflected.x,abs(reflected.y),reflected.z),sun);
    float spec=pow(sat(dot(reflected,sun)),380.);
    col=mix(water,light,fresnel)+spec*vec3(1.,.95,.77)*2.;
    col=mix(col,sky,smoothstep(19.,90.,t));
  }
  finish(grade(col,1));
}
