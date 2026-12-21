float turbulence(vec3 p){
  float f=0.,a=.56;
  for(int j=0;j<5;j++){
    f+=a*noise3(p);p=2.07*p+3.14;a*=.47;
  }
  return f;
}
void main(){
  vec2 uv=screen();
  float t=uTime;
  vec3 rd=normalize(vec3(uv,-2.75)), ro=vec3(0,0,2.75);
  mat2 yaw=rot(uCamera.x),pitch=rot(uCamera.y*.47);
  ro.yz=pitch*ro.yz;rd.yz=pitch*rd.yz;
  ro.xz=yaw*ro.xz;rd.xz=yaw*rd.xz;
  vec3 c=vec3(0);
  float trans=1.;
  int steps=28+uQuality*10;
  float ds=2.75/float(steps);
  float start=1.7+hash21(gl_FragCoord.xy)*ds;
  for (int i=0;i<60;i++){
    if(i>=steps||trans<.012)break;
    vec3 p=ro+rd*(start+float(i)*ds);
    float y=(p.y+.69)/uData.x;
    if(y<-.14||y>2.55||length(p.xz)>1.1)continue;
    vec3 q=vec3(p.x*4.4,y*1.69-t*1.85,p.z*4.4);
    float n=noise3(q*.71+t*.27);
    q.x+=n*2.42+.21*sin(y*6.-t*2.);
    q.z+=noise3(q+3.2)*1.5;
    float f=turbulence(q);
    float r=length(p.xz+vec2((n-.5)*.32+.12*sin(y*3.-t),.04*cos(t+y*5.)));
    float base=smoothstep(-.13,.14,y);
    float hot=sat((f*1.12+n*.15+.13-r*1.19-y*.37)*2.8-.36)*base;
    float smoke=(smoothstep(.39,.72,f)+.14)*smoothstep(.43,1.15,y)*(1.-smoothstep(.28,.85,r))*uData.z;
    float density=hot*4.+smoke*2.2;
    float weight=trans*(1.-exp(-density*ds));
    vec3 emit=heat(hot*hot*2.56*uData.y);
    vec3 soot=mix(vec3(.085,.076,.1),vec3(.52,.48,.51),n*n);
    soot+=heat(.93*exp(-(y-1.)*2.6))*sat(1.-r);
    c+=weight*(emit*(1.12+hot*.89)*uData.y+soot*smoke);
    trans*=exp(-density*ds);
  }
  float halo=exp(-2.*length(uv+vec2(0,.39)));
  c+=heat(halo*.63)*.64+vec3(.014,.011,.022);
  vec2 dust=uv-vec2(.06*sin(uv.y*3.-t*1.2),t*.63);
  dust*=vec2(18.,10.);
  vec2 id=floor(dust),pos=fract(dust)-.5;
  pos-=.72*(vec2(hash21(id+1.3),hash21(id-15.5))-.5);
  pos.x-=.11*sin(t*3.+id.y);
  float spark=exp(-dot(pos,pos)*167.)*smoothstep(.9,.999,hash21(id));
  c+=heat(2.75)*spark*sat(1.1-abs(uv.x))*smoothstep(-.82,-.49,uv.y)*2.;
  finish(c);
}
