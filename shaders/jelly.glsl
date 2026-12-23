// A swimming bell with delayed waves down the arms. Motion and Fresnel study:
// https://www.cyanilux.com/tutorials/jellyfish-shader-breakdown/
const vec3 ice=vec3(.24,1.,1.36), lilac=vec3(.89,.24,1.27);
float halo(float x){return 1./(1.+x*x);}

vec3 water(vec2 uv){
  vec2 p=uv*sqrt(uView.w)-uCamera*vec2(.1,.05);
  float beam=(p.x+.8)/max(4.5-p.y,1.);
  vec2 sun=vec2(beam*36.,uTime*.13);
  float shafts=noise(sun)+.48*noise(sun*2.7)+.29*noise(sun*6.1);
  float light=exp(-.16*sq(p.x+.6)-.23*sq(p.y-2.2));
  vec3 c=vec3(.003,.012,.049)+vec3(.008,.17,.31)*light*(.55+sq(shafts));
  // Suspended plankton at three focal distances.
  for(int i=0;i<3;i++){
    float k=float(i);
    vec2 x=p*(13.-5.*k)-vec2(.13,.24)*uTime+41.*k;
    x.x+=.36*sin(x.y*.48-uTime*.34);
    vec2 cell=floor(x);
    float h=hash21(cell);
    vec2 d=fract(x)-.5-.66*(vec2(hash21(cell-6.),hash21(cell+2.))-.5);
    float r2=dot(d,d);
    float a=exp(-r2*(i==2?230.:1800.))*(i==2?.18:1.);
    c+=ice*(a+.08*exp(-r2*75.))*h*h*h*(.4+.32*sin(77.*h+uTime));
  }
  return c;
}

// Intersect both sides of a tilted ellipsoid analytically. The two components
// of axis project the local meridian and the viewing direction onto its yz plane.
vec3 bell(vec2 p,vec2 radius,vec2 axis,float angle,float phase,float px){
  vec2 q=p/radius;
  float edge=1.-dot(q,q);
  vec3 c=ice*.24*halo(edge*15.)*smoothstep(-.06,.12,q.y);
  if(edge < -px*2.)return c;
  float z=sqrt(max(edge,0.));
  float coverage=smoothstep(-px*2.,px*2.,edge);
  for(int i=0;i<2;i++){
    float side=i==0?1.:-1.;
    vec2 yz=axis*q.y+vec2(-axis.y,axis.x)*(side*z);
    vec3 n=vec3(q.x,yz);
    float a=atan(n.z,n.x+.00001)+angle;
    float y=n.y+.065+.058*cos(16.*a)+.024*cos(32.*a);
    float v=smoothstep(-.1,.65,y);
    vec2 local=rot(angle)*n.xz;
    float fleck=noise3(vec3(local,n.y)*39.);
    float wave=8.*a+.32*sin(y*9.-phase)+.76*sin(a*4.+y*5.);
    float ribs=halo(7.*sin(wave))+.31*halo(5.*sin(3.*wave+y*8.));
    float tissue=noise3(vec3(local*33.,y*6.-phase*.16));
    float spots=smoothstep(.72,.92,fleck)*smoothstep(.02,.53,z);
    float fresnel=sq(1.-z);
    vec3 hue=mix(lilac,ice,.5+.5*cos(3.*a-y*4.+phase*.26));
    vec3 m=vec3(.04,.05,.22)+hue*(.06+.32*tissue+.6*fresnel);
    m+=ice*(.13+.47*v)*ribs*(1.-smoothstep(.85,1.,n.y));
    m+=vec3(1.,.84,.97)*(1.38*spots+1.35*halo(z*7.));
    float shine=pow(sat(dot(n,normalize(vec3(-.48,.81,.32)))),20.);
    m+=ice*shine*(.3+.67*fleck);
    // Scalloped edge with a fine second fringe of light.
    float seam=halo(y*39.)+.36*halo(68.*(y-.075));
    m=m*smoothstep(-.015,.02,y)+mix(hue,vec3(1.,.8,.69),.52)*seam*1.8;
    c+=m*coverage*(i==0?1.:.37);
  }
  return c;
}

vec3 streamers(vec2 p,float radius,vec2 tilt,float angle,float phase,float px){
  vec3 c=vec3(0);
  if(p.y>radius*abs(tilt.y)+.25||p.y< -1.6*uData.z-.5||abs(p.x)>1.45)return c;
  float count=uQuality==0?16.:24.;
  for(int i=0;i<28;i++){
    bool arm=i<4;
    float j=float(i);
    if(j>=count+4.)break;
    float a=(arm?j*.5:(j-4.)*2./count)*PI-angle;
    float h=fract(3.237*j+.31);
    float root=radius*(arm?.29:.94);
    float depth=sin(a);
    float start=(arm?.24:.02)-root*depth*tilt.y;
    float dist=(start-p.y)/tilt.x;
    float v=dist/((arm?1.14+.23*h:.65+.8*h)*uData.z);
    if(v<0.||v>1.)continue;
    float wave=dist*6.7-phase+3.*h;
    float x=root*cos(a)*(1.-.24*v+.14*sin(wave)*v);
    x+=v*(.14*sin(wave*.73+j)+.046*cos(wave*2.5+a)+.16*sin(dist*3.-uTime*.88));
    float d=p.x-x;
    float fade=smoothstep(0.,.065,v)*(1.-smoothstep(.49,1.,v))*(.7+.32*depth);
    vec3 hue=mix(ice,lilac,h);
    if(arm){
      // Broad oral arms twist into thin ribbons with ruffled margins.
      float curl=wave*2.7+a;
      float w=(.027+.071*abs(sin(curl)))*(1.-.67*v);
      float f=noise(vec2(dist*41.-phase,j*5.+d*12.));
      float rim=abs(d)-w*(.58+.9*f);
      float fold=halo((d*.75+w*sin(curl+f*2.))*90.);
      float silk=(.23+.75*f+.55*fold)*(1.-smoothstep(-.014,.014,rim));
      c+=fade*(hue*(.6*silk+.55*halo(rim*150.))+.17*ice*halo(d*9.));
    }else{
      float w=(.0015+.0026*h)*(1.-.64*v);
      float width=max(w,px*.72);
      float line=halo(d/width)*(w/width);
      float glint=sq(sq(.5+.5*cos(87.*dist-j-3.*phase)));
      c+=fade*(hue*(line*(.65+glint)+.084*halo(d*55.))+.26*ice*line);
    }
  }
  return c;
}

void main(){
  vec2 uv=screen(),delta=uv-uPointer.xy/uView.w;
  float proximity=exp(-dot(delta,delta)*10.)*(1.+uPointer.z);
  vec3 c=water(uv);
  float px=1./(uView.z*uView.w);
  float phase=uTime*2.35;
  float pulse=uData.x*(.69*sin(phase)+.31*sin(phase*2.+.8));
  float radius=.59-.084*pulse,height=.52+.057*pulse;
  float angle=uCamera.x+.17*uTime;
  float pitch=.19+.38*uCamera.y+.08*sin(.72*uTime);
  vec2 tilt=vec2(cos(pitch),sin(pitch));
  vec2 axis=vec2(height,-radius)*tilt;
  vec2 centre=vec2(.065*sin(.51*uTime),.264-.047*uData.x*cos(phase)+.038*sin(uTime*.63));
  mat2 turn=rot(.25+.17*sin(.58*uTime)+.24*sin(uCamera.x));
  vec2 p=turn*(uv-centre);
  vec3 jelly=bell(p,vec2(radius,length(axis)),normalize(axis),angle,phase,px);
  vec2 strands=p-.46*proximity*(turn*delta)*smoothstep(-.08,.54,-p.y);
  jelly+=streamers(strands,radius,tilt,angle,phase,px);
  jelly+=vec3(.32,.48,1.)*exp(-sq(p.x*1.87)-sq((p.y-.15)*3.3))*.47;
  c+=uData.y*jelly*(1.+.11*pulse+.45*proximity)+ice*.085*proximity;
  finish(grade(1.-exp(-c),1));
}
