// A tabletop spectroscope. The CPU sends up to 10 white segments followed
// by 15 wavelength bands with at most 6 segments per band.
uniform vec4 uEdge[6];   // centre and half of the edge vector
uniform vec4 uRay[200];  // origin, direction / length, wavelength, widths
uniform int uRayCount,uSelected;
uniform bool uVertical;

const vec3 steel=vec3(.46,.72,1.);
const vec3 gold=vec3(1.,.59,.22);
float profile(float x,float w){return 1./(1.+sq(x/w));}
float stripe(float x,float width,float aa){
  return 1.-smoothstep(width-aa,width+aa,abs(x));
}
float rect(vec2 p,vec2 b){
  vec2 d=abs(p)-b;
  return length(max(d,0.))+min(max(d.x,d.y),0.);
}
vec2 local(vec2 p,vec2 dir){return vec2(dot(p,dir),dot(p,vec2(-dir.y,dir.x)));}
vec3 spectrum(float t){
  float red=1.-smoothstep(.17,.36,t)+.52*smoothstep(.73,.99,t);
  float green=smoothstep(.012,.27,t)*(1.-smoothstep(.52,.77,t));
  float blue=smoothstep(.37,.62,t);
  return vec3(red,green*.91,blue);
}

float dust(vec2 p){
  vec2 id=floor(p);
  vec2 v=fract(p)-.5;
  v+=.32*cos(id.xy*3.1+id.yx*4.5+vec2(.72,.41)*uTime);
  float h=hash21(id+19.);
  return exp(-dot(v,v)*147.)*sq(h*h);
}

vec3 emitter(vec3 c,vec2 p,float aa){
  vec2 q=local(p-uRay[0].xy,uRay[0].zw);
  if(length(q)>.41)return c;
  float r=abs(q.y);
  float sleeve=rect(q+vec2(.156,0.),vec2(.096,.058))-.012;
  float cap=rect(q+vec2(.034,0.),vec2(.028,.038))-.006;
  vec3 metal=steel*(.12+.32*profile(q.y-.031,.011)+.13*profile(q.y+.046,.004));
  metal*=.77+.23*sin(q.x*437.);
  metal+=gold*.75*stripe(abs(q.x+.156)-.081,.006,aa);
  metal+=gold*.21*stripe(sleeve+.003,.002,aa);
  c=mix(c,metal,1.-smoothstep(-aa,aa,sleeve));
  c=mix(c,gold*(.32+.57*profile(q.y-.02,.013)),1.-smoothstep(-aa,aa,cap));
  c+=steel*profile(q.x+.005,.004)*stripe(r,.033,aa);
  return c+vec3(.89,.94,1.)*1.3*profile(length(q),.021);
}

// Fine angle marks at 5, 15 and 45 degree intervals around each pivot.
vec3 scaleMarks(vec2 p,float radius,float aa,float selected){
  float r=length(p);
  float azimuth=atan(p.y,p.x+.00001);
  float tick=azimuth*36./PI;
  float index=floor(tick+.5);
  float m=step(.5,mod(index,3.)),s=1.-step(.5,mod(index,9.));
  float size=.029-.015*m+.011*s;
  float d=(tick-index)*PI*r/36.;
  float marks=stripe(d,.0015+.0015*s,aa)*stripe(r-radius+.5*size,.5*size,aa);
  float rings=stripe(r-radius-.011,.0008,aa)+.42*stripe(r-radius+.051,.0012,aa);
  vec3 tint=mix(vec3(.33,.51,.68),gold,selected);
  float lit=.6+.39*cos(azimuth*2.-.42);
  return tint*(.32+selected*.69)*lit*(rings*.69+marks*(.87-.47*m));
}

vec3 mirror(vec3 c,vec2 p,int i,float aa){
  vec4 edge=uEdge[i];
  vec2 v=p-edge.xy;
  float selected=uSelected==i?1.:0.;
  float r=length(v);
  if(r>.45)return c;
  float len=length(edge.zw);
  vec2 q=local(v,edge.zw/len);
  c+=scaleMarks(v,.351,aa,selected);
  // Blackened brass turntable, with a knurled gold edge and a glass strip.
  float disk=length(q)-.131;
  float saddle=rect(q,vec2(len-.016,.052))-.016;
  float shade=rect(q+vec2(.015,.038),vec2(len,.081));
  c*=1.-.87*exp(-max(0.,shade)*17.);
  float shine=.5+.5*cos(2.*atan(v.y,v.x+.00001)+1.29);
  vec3 housing=vec3(.015,.028,.064)+steel*(.048+.065*shine);
  housing+=gold*(.43+.74*shine)*profile(disk+.014,.004);
  housing+=steel*shine*profile(disk+.029,.002)*.53;
  c=mix(c,housing,1.-smoothstep(-aa,aa,disk));
  float x=q.x/len;
  float grain=noise(q*vec2(34.,1080.));
  float spec=pow(sat(.5+.5*cos(6.6*x-1.38)),5.);
  vec3 brass=gold*(.2+.5*spec+.17*grain)+.18*steel;
  brass*=.3+.68*stripe(abs(q.y)-.052,.008,aa);
  brass+=mix(gold,steel,.45)*(.28+spec)*profile(saddle+.008,.003);
  brass+=gold*.45*stripe(x,.006,aa)*step(.04,abs(q.y));
  c=mix(c,brass,1.-smoothstep(-aa,aa,saddle));
  vec3 silver=steel*vec3(.21,.37,.52)*(.45+.62*spec+.13*grain);
  silver+=vec3(.97,.93,1.)*(.23+.49*spec)*profile(abs(q.y)-.019,.003);
  silver+=steel*.36*profile(q.y+.009,.008)+gold*.34*profile(q.y-.008,.007);
  silver+=steel*.41*exp(-sq((x+.76)*14.-q.y*134.));
  c=mix(c,silver,1.-smoothstep(-aa,aa,rect(q,vec2(len,.024))));
  for(int j=0;j<2;j++){
    vec2 pin=vec2(abs(q.x)-len+.039,q.y-(j==0?.046:-.046));
    float d=length(pin);
    vec3 rivet=gold*(.34+.84*sat(50.*(pin.y-pin.x)));
    rivet*=.25+.75*smoothstep(.001,.005,abs(pin.x+.43*pin.y));
    c=mix(c,rivet,1.-smoothstep(.011-aa,.011+aa,d));
  }
  return c+selected*gold*.35*profile(saddle,.013);
}

vec3 crystal(vec3 c,vec2 p,float aa){
  vec3 planes;
  vec2 shift=vec2(.042,-.076);
  float back=-10.,outline=-10.,glints=0.,seam=1.;
  float selected=uSelected==3?1.:0.;
  vec2 center=vec2(.47,-.035);
  c+=scaleMarks(p-center,.69,aa,selected);
  vec3 bevel=vec3(0.);
  for(int i=0;i<3;i++){
    vec4 edge=uEdge[i+3];
    vec2 tangent=normalize(edge.zw);
    vec2 normal=vec2(tangent.y,-tangent.x);
    float d=dot(p-edge.xy,normal);
    planes[i]=d;
    outline=max(outline,d);
    back=max(back,d-dot(shift,normal));
    vec2 at=p-edge.xy+edge.zw;
    seam=min(seam,length(at-shift*sat(dot(at,shift)/dot(shift,shift))));
    glints+=profile(length(at),.012)+.19*profile(length(at),.052);
    float projection=dot(p-edge.xy,tangent);
    float stripeLight=.57+.37*cos(9.*projection-1.9+float(i));
    vec3 edgeColor=mix(steel,vec3(.54,.23,1.),float(i)*.23);
    bevel+=edgeColor*stripeLight*profile(d+.018,.005);
    bevel+=vec3(.88,.75,.68)*profile(d+.048,.0017);
  }
  c*=1.-.85*exp(-max(0.,back)*7.);
  c+=steel*(.065+.09*selected)*profile(outline,.067);
  float frontMask=1.-smoothstep(-aa,aa,outline);
  float sideMask=1.-smoothstep(-aa,aa,min(back,seam-.002));
  vec3 side=vec3(.054,.11,.21)+steel*.36*profile(back+.019,.004);
  side+=vec3(.37,.26,.62)*(.56+.42*cos(160.*back))*profile(back+.051,.029);
  c=mix(c,side,sideMask);
  float facet=p.x-.31*p.y+.06*sin(uTime*.42);
  float sheen=profile(facet-.34,.043)+.18*profile(facet-.49,.14);
  vec3 body=vec3(.019,.047,.11)+steel*(.17*sheen+.15*profile(outline,.046));
  body+=vec3(.025,.028,.078)*sin(dot(planes,vec3(4.,7.,-3.)));
  body+=steel*.32*profile(back,.005)+vec3(.38,.24,.62)*.28*profile(back+.012,.018);
  // Three virtual facets seen in the polished face.
  for(int i=0;i<3;i++){
    float ghost=planes[i]+.39*planes[(i+1)%3]+.415;
    body+=vec3(.092,.12,.23)*profile(ghost,.008);
    body+=steel*.052*smoothstep(-.005,.005,ghost);
  }
  c=mix(c,body+bevel,frontMask);
  c+=mix(steel,gold,selected*.67)*1.2*profile(outline,max(aa,.003));
  c+=steel*(.64*profile(back,.002)+.45*profile(seam,.002));
  return c+steel*.95*glints;
}

vec3 lightPaths(vec2 p,float aa,float motes){
  vec3 c=vec3(0.);
  float path=0.,entry=0.,last=-1.;
  float beam=max(.00235,aa*.81);
  for(int i=0;i<100;i++){
    if(i>=uRayCount)break;
    vec4 ray=uRay[2*i],data=uRay[2*i+1];
    vec2 q=local(p-ray.xy,ray.zw);
    float len=data.x,lambda=data.y;
    if(lambda!=last){
      if(last<0.)entry=path;
      path=entry;
      last=lambda;
    }
    float u=clamp(q.x,0.,len);
    float phase=path+u-uTime*1.35;
    path+=len;
    float axial=q.x-u;
    float d=length(vec2(axial,q.y));
    float pulse=exp(-sq(19.*(mod(phase+1.35,2.7)-1.35)));
    if(lambda<0.){
      float impact=length(q-vec2(len,0.));
      float white=4.*profile(d,beam)*min(1.,.0037/beam);
      float haze=.34*profile(d,.016)+.097*profile(d,.075);
      c+=vec3(.94,.965,1.)*white+steel*haze*(1.+3.*motes);
      c+=vec3(.79,.94,1.)*(2.5*profile(impact,.017)+.41*profile(impact,.08));
      c+=vec3(.64,.81,1.)*pulse*profile(d,.025)*1.7;
      c+=steel*.49*profile(q.y,.002)*profile(q.x-len,.13);
    }else{
      float spacing=mix(data.z,data.w,u/len);
      float width=max(beam*1.44,spacing*.89);
      if(abs(axial)>.28||abs(q.y)>width*7.+.28)continue;
      vec3 color=spectrum(lambda);
      float gap=exp(-sq(axial/(aa+.004)));
      float core=exp(-sq(q.y/width))*gap;
      float haze=profile(d,width*3.+.016)*(1.-smoothstep(.06,.17,abs(axial)))
        *(1.-smoothstep(width*4.+.06,width*7.+.12,abs(q.y)));
      float weight=clamp(spacing/(beam*1.36),.16,1.);
      c+=color*((1.31+.85*pulse)*core*weight+.065*haze*(1.+motes*4.));
      float impact=length(q-vec2(len,0.));
      c+=color*.36*profile(impact,.036)*(1.-smoothstep(.08,.27,impact));
    }
  }
  return c*uData.z;
}

void main(){
  vec2 p=screen();
  if(uVertical)p=vec2(-p.y,p.x);
  float aa=.87/(uView.z*uView.w);
  vec2 drift=vec2(.032,.012)*uTime;
  float cloud=fbm(p*1.9+drift);
  float motes=dust((p+drift)*16.)+.38*dust((p-drift)*38.);
  vec3 c=vec3(.004,.006,.023)+vec3(.052,.105,.19)*sq(cloud);
  c+=vec3(.036,.034,.115)*exp(-sq(.92*p.x)-sq(1.42*p.y));
  c+=vec3(.095,.038,.014)*exp(-sq((p.x+.94)*2.)-sq(p.y*1.48));
  c+=steel*.17*motes;
  c=emitter(c,p,aa);
  for(int i=0;i<3;i++)c=mirror(c,p,i,aa);
  c=crystal(c,p,aa);
  if(uPalette!=5)c=.19*c+heat(dot(c,vec3(.62,1.31,.56)));
  vec3 light=lightPaths(p,aa,motes);
  c+=light*(.8+.51*cloud+.58*motes);
  c*=1.-.46*smoothstep(1.17,2.75,length(p)*uView.w);
  finish(1.-exp(-c));
}
