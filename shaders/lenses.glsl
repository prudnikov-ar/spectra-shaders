// Orthographic view of two spherical lenses. The curvatures and apertures
// also define the ray intersections in lenses.js.
uniform vec4 uCentre;
uniform vec4 uFaces[2];
uniform vec3 uRim[2];
uniform float uCos;
uniform bool uVertical;
uniform int uSelected;

float line(float d,float w){return 1./(1.+sq(d/w));}

vec3 spaceLight(vec2 p){
  float t=.1*uTime;
  float m=fbm(p*1.21+vec2(.21*t,.36*t));
  vec3 c=vec3(.003,.005,.016);
  c+=vec3(.072,.17,.34)*exp(-sq(p.x+.48)-sq(1.6*p.y-.62))*sq(m);
  c+=vec3(.22,.066,.27)*exp(-sq(p.x-.63)-sq(1.4*p.y+.73))*sq(1.-m);
  c+=vec3(.07,.15,.35)*exp(-sq(2.*p.y+.22))*sq(m);
  for(int i=0;i<2;i++){
    vec2 q=p*(i==0?21.:8.)+vec2(-.58,.19)*t;
    vec2 id=floor(q),v=fract(q)-.5;
    float h=hash21(id);
    v+=.39*cos(id.xy*2.8+t*1.4);
    float mote=exp(-dot(v,v)*(i==0?168.:79.));
    c+=vec3(.53,.68,1.)*mote*pow(h,6.)*(i==0?.47:.12);
  }
  return c;
}

// A dark studio with narrow champagne, ice and violet softboxes.
vec3 studio(vec3 d){
  vec3 c=vec3(.004,.01,.034)+vec3(.016,.031,.12)*sq(d.y);
  float strip=d.y-.21*d.z;
  c+=vec3(.15,.52,.86)*line(strip-.76,.12)*smoothstep(-.45,.35,d.x);
  c+=vec3(.74,.87,1.)*line(strip-.79,.016)*smoothstep(-.27,.47,d.x);
  c+=vec3(.52,.22,.71)*line(strip+.57,.137)*smoothstep(-.12,.41,-d.x);
  c+=vec3(.91,.62,.37)*line(strip+.7,.028)*smoothstep(-.11,.43,-d.x);
  c+=vec3(.13,.42,.86)*line(d.x+.85,.036);
  c+=vec3(.38,.23,.73)*line(d.x-.9,.068);
  c+=vec3(1.8,2.4,3.2)*pow(sat(dot(d,normalize(vec3(-.46,.89,.32)))),36.);
  c+=vec3(.98,.63,1.65)*pow(sat(dot(d,normalize(vec3(.63,-.31,.8)))),62.);
  c+=vec3(.5,.78,1.)*2.6*line(d.x+.13,.036)*smoothstep(.3,.92,d.z);
  c+=vec3(2.1,1.42,.95)*line(d.y-.53,.008)*smoothstep(.13,.57,-d.z);
  c+=vec3(1.1,1.5,2.6)*line(d.y+.37,.015)*smoothstep(.16,.57,-d.z);
  return c;
}

struct Hit{float t; vec3 n;};
void surface(inout Hit h,vec3 o,vec3 d,vec2 vk,float radius,float depth){
  o.x-=vk.x;
  float k=vk.y;
  float b=d.x+k*dot(o,d),c=2.*o.x+k*dot(o,o);
  float disc=b*b-k*c;
  if(disc<=0.)return;
  float q=-b-(b<0.?-1.:1.)*sqrt(disc);
  for(int j=0;j<2;j++){
    if(j==1&&abs(k)<.000001)break;
    float t=j==0?c/q:q/k;
    if(t<=.0001||t>=h.t)continue;
    vec3 p=o+t*d;
    vec3 n=vec3(1.,0.,0.)+k*p;
    if(n.x<0.||abs(p.z)>depth||dot(p.yz,p.yz)>radius*radius)continue;
    h=Hit(t,normalize(n));
  }
}
float edgeX(vec2 vk,float r2){
  return vk.x-vk.y*r2/(1.+sqrt(max(0.,1.-vk.y*vk.y*r2)));
}
Hit intersectGlass(vec3 o,vec3 d,vec4 faces,vec3 rim,float depth){
  Hit h=Hit(10.,vec3(0.));
  surface(h,o,d,faces.xy,rim.x,depth);
  surface(h,o,d,faces.zw,rim.x,depth);
  float a=dot(d.yz,d.yz),b=dot(o.yz,d.yz);
  float disc=b*b-a*(dot(o.yz,o.yz)-sq(rim.x));
  if(a>.000001 && disc>0.){
    for(int j=0;j<2;j++){
      float t=(-b+(j==0?-1.:1.)*sqrt(disc))/a;
      vec3 p=o+t*d;
      if(t>.0001&&t<h.t&&abs(p.z)<depth&&p.x>rim.y&&p.x<rim.z)h=Hit(t,vec3(0.,normalize(p.yz)));
    }
  }
  // Two parallel cuts through the second lens expose its curved cross-section.
  if(depth<rim.x&&abs(d.z)>.00001){
    for(int j=0;j<2;j++){
      float t=((j==0?depth:-depth)-o.z)/d.z;
      if(t<=.0001||t>=h.t)continue;
      vec3 p=o+t*d;
      float r2=dot(p.yz,p.yz);
      if(r2<sq(rim.x)&&p.x>edgeX(faces.xy,r2)&&p.x<edgeX(faces.zw,r2))h=Hit(t,vec3(0.,0.,1.));
    }
  }
  if(dot(h.n,d)>0.)h.n=-h.n;
  return h;
}
float fresnel(vec3 n,vec3 d){
  return .055+.945*pow(1.-sat(-dot(n,d)),5.);
}

vec3 glass(vec3 c,vec2 q,int i){
  vec3 rim=uRim[i];
  vec4 faces=uFaces[i];
  float s=sqrt(1.-uCos*uCos);
  float px=1./(uView.z*uView.w);
  if(abs(q.x)>.73||abs(q.y)>rim.x+.15)return c;
  vec3 d=vec3(-s,0.,-uCos);
  vec3 o=vec3(q.x*uCos,q.y,-q.x*s)-d*1.6;
  float depth=i==0?1.:.196;
  Hit first=intersectGlass(o,d,faces,rim,depth);
  bool selected=uSelected==i;
  vec3 azure=vec3(.25,.69,1.);
  vec3 pink=vec3(.87,.38,.97);
  vec3 film=mix(azure,pink,.5+.46*cos(q.y*5.+q.x*7.+float(i)));
  if(selected)film=mix(film,vec3(1.,.78,.52),.68);
  // The two circles around the ground edge also act as polished bevels.
  float bevel=1.;
  for(int j=0;j<2;j++){
    vec2 v=vec2((q.x-rim[j+1]*uCos)/s,q.y);
    float delta=abs(length(v)-rim.x);
    float deltaR=delta/max(length(normalize(v+.000001)*vec2(1./s,1.)),1.);
    bevel=min(bevel,length(vec2(deltaR,max(0.,abs(v.x)-depth)*s)));
    if(depth<rim.x){
      vec2 vk=j==0?faces.xy:faces.zw;
      float r2=min(sq(rim.x),sq(q.y)+sq(depth));
      float u=q.x-edgeX(vk,r2)*uCos;
      float end=max(0.,abs(q.y)-sqrt(sq(rim.x)-sq(depth)));
      bevel=min(bevel,length(vec2(abs(u)-depth*s,end)));
    }
  }
  vec3 ring=film*(.67*line(bevel,max(.0019,px*.77))+.18*line(bevel,.014));
  if(first.t>9.)return c+ring;
  vec3 p=o+d*first.t;
  vec3 n=first.n;
  float f=fresnel(n,d);
  vec3 reflected=studio(reflect(d,n))*(abs(n.z)>.9999?.09:1.);
  vec3 tint=vec3(.5,.78,1.);
  vec3 color=reflected*(.19+f)+film*(.041+.29*f);
  vec3 transmission=vec3(1.-f);
  d=refract(d,n,1./1.6);
  for(int j=0;j<5;j++){
    if(j>=2+uQuality)break;
    Hit h=intersectGlass(p,d,faces,rim,depth);
    if(h.t>9.)break;
    p+=h.t*d;
    transmission*=exp(-vec3(1.24,.73,.24)*h.t);
    vec3 exitRay=refract(d,h.n,1.6);
    if(dot(exitRay,exitRay)>.1){
      float internal=fresnel(h.n,d);
      vec3 transmitted=studio(exitRay);
      transmitted+=spaceLight(q+exitRay.xy*.45)*.72;
      color+=transmission*(1.-internal)*transmitted;
      transmission*=internal;
      if(max(transmission.r,max(transmission.g,transmission.b))<.029)break;
    }
    d=reflect(d,h.n);
    color+=transmission*film*.058;
  }
  color+=transmission*.18*tint;
  color+=ring*(.49+.53*sat(2.*q.y+.52));
  color+=film*(.19+float(selected)*.77)*pow(f,.53);
  color+=mix(vec3(.98,.87,.76),azure,sat(.5-q.y))*pow(f,1.42)*1.33;
  color+=film*line(abs(q.y)-rim.x,max(.002,px))*.68;
  if(i==1){
    float across=q.x+q.y*.26+.05*sin(uTime*.39);
    float caustic=q.x+.57*q.y*q.y*faces.y;
    color+=film*(.29*line(across-.05,.032)+.093*line(across+.068,.012));
    color+=vec3(.47,.29,.86)*line(caustic-.095,.021)*.34;
    color+=vec3(.92,.53,.23)*line(caustic-.112,.0025)*smoothstep(.03,.48,abs(q.y));
    color+=azure*(.46*line(bevel+.002,.008));
    float edge=abs(q.y)-sqrt(sq(rim.x)-sq(depth));
    color+=film*.48*line(edge,.002);
  }
  return color;
}
void main(){
  vec2 p=screen();
  if(uVertical)p=vec2(-p.y,p.x);
  vec3 c=spaceLight(p);
  c=glass(c,p-uCentre.xy,0);
  c=glass(c,p-uCentre.zw,1);
  if(uPalette!=5)c=mix(heat(dot(c,vec3(.64,1.15,.48))),c,.24);
  finish(1.-exp(-c));
}
