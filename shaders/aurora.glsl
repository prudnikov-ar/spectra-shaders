// Emission along a folded curtain, inspired by Lawlor & Genetti,
// https://www.cs.uaf.edu/~olawlor/papers/2010/aurora/lawlor_aurora_2010.pdf
vec3 curtain(vec2 p,float pan){
  float t=uTime*(.15+.63*uData.z);
  // Follow a magnetic field line down to the apparent base of each fold.
  float x=pan+(p.x+.14*p.y)/max(.38,1.-.135*p.y);
  float streak=x+.11*sin(3.*x+t*.37)+t*.055;
  float rays=noise(vec2(streak*82.,t*.5))*.68+noise(vec2(streak*220.,t))*.32;
  int steps=24+uQuality*8;
  float width=.023+.22/float(steps);
  vec3 emission=vec3(0.);
  for(int i=0;i<48;i++){
    if(i>=steps)break;
    float h=.095+.82*(float(i)+.5)/float(steps);
    if(h>p.y+.19)break;
    float s=x+(.17+.14*uData.z)*sin(6.8*h+.27*t)+.18*h;
    s+=.13*(noise(vec2(x*4.+.12*t,h*5.+.09*t))-.5);
    float base=.49+.19*sin(s*2.4-.5+.18*t)+.12*cos(s*4.35+1.75-.31*t);
    base+=.065*sin(8.*s+.41*t)+.03*(noise(vec2(24.*s,.33*t))-.5);
    float band=exp(-sq((h-base)/width));
    float y=(p.y-h)/(uData.x*(.38+.94*h));
    float light=smoothstep(-.09,.08,y)*exp(-max(0.,y)*3.8);
    light+=.14*exp(-abs(y)*6.5);
    float detail=noise(vec2(31.*x+t*1.5,13.*h+t*.45));
    float intensity=.16+detail*(.64+1.8*rays*rays);
    vec3 color=mix(vec3(.09,1.65,.6),vec3(.07,.64,1.1),smoothstep(.03,.34,y));
    color=mix(color,vec3(1.15,.16,1.7),smoothstep(.18,.65,y));
    emission+=band*light*intensity*color;
  }
  // A second, more distant band remains visible between folds.
  float height=(p.y-.32-.095*sin(x*4.-.36*t)-.038*cos(x*9.+.5*t))/uData.x;
  float veil=smoothstep(-.06,.07,height)*exp(-max(height,0.)*5.);
  veil*=.8*rays+.32*noise(vec2(x*12.+t,t*.35));
  return uData.y*(emission*(.66/(width*float(steps)))+vec3(.015,.21,.34)*veil);
}

float starlight(vec2 p,float density){
  vec2 uv=p*density;
  vec2 id=floor(uv);
  vec2 d=fract(uv)-.19-.62*vec2(hash21(id),hash21(id+51.63));
  float intensity=smoothstep(.77,1.,hash21(id+27.49));
  float r=dot(d,d);
  return intensity*(exp(-r*450.)+.08*exp(-r*45.))*(.78+.22*sin(uTime*1.7+id.y));
}

float ridge(float x,float seed){
  float h=0.,a=.49;
  for(int i=0;i<7;i++){
    h+=a*abs(noise(vec2(x,seed))*2.-1.);
    x=x*2.19+seed;
    a*=.54;
  }
  return h;
}

void main(){
  vec2 p=screen()+vec2(0.,.29+uCamera.y*.41);
  float pan=-uCamera.x*.44;
  float water=max(-p.y,0.);
  float ripple=0.;
  if(water>0.){
    vec2 uv=vec2(p.x*8.,sqrt(water+.02)*110.);
    ripple=noise(uv+vec2(.37,1.)*uTime)+.52*noise(uv*2.7-1.4*uTime)-.76;
    ripple*=.4+.6*uData.z;
    p.y=water*(1.+ripple*.38);
    p.x+=water*.082*ripple;
  }
  vec2 sky=p+vec2(pan,0.);
  vec3 col=vec3(.008,.013,.062)+vec3(.15,.36,.45)*exp(-p.y*3.1);
  col+=vec3(.31,.12,.08)*exp(-p.y*9.);
  col+=vec3(.85,.91,1.)*(2.1*starlight(sky,15.)+.9*starlight(sky,44.));
  col+=curtain(p,pan);
  if(p.y<.45){
    float x=sky.x;
    float farHill=.028+.34*ridge(x*2.3,41.2)+.062*abs(sin(1.8*x));
    float nearHill=.011+.22*ridge(x*1.8,75.4)+.056*abs(sin(1.4*x));
    float snow=fbm(vec2(x+.56*p.y,p.y)*vec2(58.,24.));
    float edge=1.45/(uView.z*uView.w);
    vec3 peaks=vec3(.047,.098,.17)+vec3(.23,.37,.5)*smoothstep(.18,.32,p.y+.37*(snow-.5));
    col=mix(col,peaks,smoothstep(-edge,edge,farHill-p.y));
    col=mix(col,vec3(.006,.016,.045),smoothstep(-edge,edge,nearHill-p.y));
  }
  if(water>0.){
    col*=vec3(.49,.62,.8)*(.85+ripple*.5)*exp(-water*.53);
    col+=vec3(.003,.016,.034)*(.95+ripple);
  }
  finish(grade(1.-exp(-col),3));
}
