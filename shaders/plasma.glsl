// Noise-displaced arcs in polar coordinates, inspired by lumenfruit and Argon Orchid.
// https://godotshaders.com/shader/2d-lightning-electric-arc-plasma/
// https://www.akshaypachouri.com/shaders/globe-tendril-arcs/
float falloff(float d,float size){return 1./(1.+sq(d/size));}

// A filament projects to a different length at each latitude of the glass.
vec3 discharge(vec2 p,float r,vec2 tip,float seed,float strength,float px){
  float len=length(tip);
  float u=r/len;
  if(u>1.19)return vec3(0.);
  vec2 axis=tip/len;
  float d=dot(p,vec2(axis.y,-axis.x));
  float t=uTime*1.65;
  vec2 q=vec2(r*5.-t*.42,seed+t);
  float warp=noise(q)-.5+.37*(noise(q*2.53)-.5);
  warp+=.15*(noise(q*6.1)-.5);
  if(uQuality>0)warp+=.065*(noise(q*15.2)-.5);
  // Pin both ends and fork off a short, thinner branch before contact.
  float curve=uData.z*sat(4.*u*(1.-u));
  d+=warp*.37*curve;
  float branch=d+.17*smoothstep(.57,.97,u)*sin(seed+t*.31+warp*1.3);
  float w=.0028+.0019*sin(seed+t*2.+r*5.)+.0032*strength;
  float weight=(1.-smoothstep(.987,1.012,u))*(.77+.23*cos(t*3.+seed-r*12.));
  float width=max(w,px*.73);
  float filament=falloff(d,width)*w/width;
  float split=smoothstep(.58,.69,u)*(1.-smoothstep(.72,.94,u));
  filament+=.47*split*falloff(branch,width*.69);
  vec3 gas=mix(vec3(.14,.13,1.),vec3(1.,.024,.31),smoothstep(.56,.99,u));
  vec3 c=gas*(.17*falloff(d,.058)+.31*falloff(d,.013));
  c+=filament*(gas+vec3(.51,.54,.92));
  c*=weight;
  float contact=length(p-tip);
  c+=vec3(1.,.037,.23)*(.85*falloff(contact,.043)+1.8*falloff(contact,.017));
  c+=vec3(1.,.62,.52)*falloff(contact,.007);
  return c*strength*(1.-smoothstep(1.03,1.19,u));
}
void main(){
  vec2 p=screen()/.91;
  float r=length(p),px=1./(.91*uView.z*uView.w);
  float t=uTime*.42;
  vec2 mouse=uPointer.xy/(.91*uView.w);
  float reach=length(mouse);
  float power=(1.-smoothstep(1.,1.52,reach))*smoothstep(.02,.21,reach);
  float press=uPointer.z*power;
  vec3 purple=vec3(.35,.072,.92);
  vec3 c=vec3(.009,.005,.028)+purple*(.12*exp(-2.2*r*r)+.09*falloff(r-1.,.14));
  vec3 charge=vec3(0.);
  vec2 n=p/max(.0001,r);
  if(r<1.+px){
    float a=atan(n.y,n.x+.00001);
    // Two rings turn at different speeds. Only test nearby terminals per ring.
    for(int k=0;k<2;k++){
      float layer=float(k);
      float count=floor((uData.x+layer)*.5);
      float stepAngle=2.*PI/count;
      float spin=t*(.4-layer*.67)+layer*1.2;
      float nearest=floor((a-spin)/stepAngle+.5);
      for(int i=-1;i<=1;i++){
        float j=mod(nearest+float(i),count);
        float seed=15.72*j+layer*41.;
        float angle=j*stepAngle+spin+.7*stepAngle*(noise(vec2(seed,t))-.5);
        float z=.29+.23*sin(seed*1.17+t)+layer*.34;
        float len=sqrt(1.-z*z);
        vec2 axis=vec2(cos(angle),sin(angle));
        float strength=(1.2-.41*layer)*(.83+.35*sin(t*3.+seed));
        strength*=smoothstep(.16,.6,dot(axis,n))*(1.-smoothstep(1.,1.5,
                   abs((a-spin)/stepAngle-nearest-float(i))));
        if(dot(axis,n)>.16){
          charge+=discharge(p,r,axis*len,seed,strength,px);
        }
      }
    }
    charge*=1.-.44*power;
    if(power>0.){
      vec2 tip=mouse/max(1.025,reach*1.009);
      float alignment=smoothstep(0.,.52,dot(n,normalize(tip)));
      if(alignment>0.){
        charge+=discharge(p,r,tip,311.,power*1.9*alignment,px);
        if(press>0.){
          charge+=discharge(p,r,tip,204.,press*1.5*alignment,px);
          charge+=discharge(p,r,tip,107.,press*1.3*alignment,px);
        }
      }
      charge+=vec3(1.,.17,.38)*falloff(length(p-tip),.062)*(.54+press)*power;
    }
    charge+=purple*(.055+.12*sq(r)+.57*falloff(r-.1,.14));
    // Dark glass electrode with a hot corona.
    charge=mix(vec3(.07,.022,.16)+purple*.43*sat((r-.04)*12.),charge,
               smoothstep(.102-px,.102+px,r));
    charge+=vec3(1.,.19,.31)*1.5*falloff(r-.105,.023);
    charge+=vec3(1.,.57,.85)*1.9*falloff(r-.109,.006);
    charge+=vec3(.9,.69,1.)*falloff(length(p-vec2(-.035,.038)),.024);
    // Grazing reflections and the curved edges of a pair of softboxes.
    float z=sqrt(max(0.,1.-r*r));
    vec3 ref=vec3(2.*p*z,2.*z*z-1.);
    c+=vec3(.25,.45,.94)*pow(1.-z,4.);
    c+=vec3(.82,.79,1.)*smoothstep(.89,1.,-ref.x*.58+ref.y*.8)
       *(.16+.44*smoothstep(.1,.19,abs(ref.z)))*(.42+.58*r);
    c+=vec3(.14,.46,.95)*.4*smoothstep(.963,1.,dot(ref,vec3(.91,.24,-.34)));
    c+=charge*uData.y*(1.-smoothstep(.993,1.+px,r));
  }
  float rim=falloff(r-.994,.003+px);
  c+=vec3(.34,.42,1.)*(rim+.14*falloff(r-.976,.014))*(.46+sq(n.y-n.x));
  finish(grade(1.-exp(-c),0));
}
