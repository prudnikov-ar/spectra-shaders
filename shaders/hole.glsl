// Differential rotation shears the turbulent material into filaments.
float disk(vec2 pos,float r){
  float l=log(max(r,1.));
  // A bounded phase offset prevents an ever tighter spiral after long runs.
  float a=atan(pos.x,pos.y)+l*3.1-uTime*.71-1.04*sin(.4*uTime-1.65*l)+uCamera.x*1.75;
  vec2 v=vec2(a*2.8,l*21.);
  float eddy=noise(v*.48+uTime*.15);
  v+=eddy*vec2(.4,1.5);
  float footprint=length(fwidth(v));
  float fine=mix(noise(v*vec2(4.,4.4)),.5,smoothstep(.23,1.1,footprint));
  float grain=mix(noise(v*vec2(10.,9.5)),.5,smoothstep(.08,.68,footprint));
  float bands=noise(v)*.49+noise(v*vec2(1.9,2.1))*.24+fine*.17+grain*.1;
  float clumps=noise(vec2(a*4.,l*7.))-.5;
  float filaments=pow(.55+bands+clumps*.34,3.);
  float inner=smoothstep(1.43,1.73,r);
  float decay=pow(min(1.,1.8/max(1.,r)),1.56);
  return inner*decay*(.22+filaments)*(1.-smoothstep(3.,13.,r));
}
void main(){
  vec2 p=rot(-radians(uData.z)-uCamera.x*.26)*screen()*(2.08/uData.x);
  float r=max(.001,length(p));
  float e=clamp(.120+uCamera.y*.175,.035,.58);
  float x=p.x, y=p.y;
  float doppler=clamp(.99-.34*x/r,.4,1.5);
  vec2 sky=p*(1.-.5/(r*r+.26))*.52+vec2(.08*uCamera.x,.1*uCamera.y);
  vec3 bg=cosmos(rot(.2)*sky);
  // Secondary image under the shadow and lensed far side above it.
  float lens=(1.-1.012/(r*r));
  float backY=y*lens/(y>0.?e*1.12:.042);
  vec2 back=vec2(x,abs(backY));
  float rb=length(back);
  float farLight=disk(back,rb)*smoothstep(1.0,1.045,r)*mix(.39,1.,smoothstep(-.08,.08,y));
  // Foreground material is projected across the lower part of the shadow.
  float frontY=-y/e-.42/(.8+x*x);
  vec2 front=vec2(x,frontY);
  float rf=length(front);
  float nearLight=disk(front,rf)*smoothstep(.02,.64,frontY);
  float plane=exp(-abs(y)*3.4-abs(x)*.32);
  float shadow=smoothstep(.994,1.009,r);
  float arc=abs(r-1.021);
  float halo=.6*exp(-arc*3.6)*shadow+.11*exp(-abs(r-1.)*.92)*shadow;
  halo+=plane*1.65*smoothstep(.88,1.62,abs(x));
  float corona=.64*exp(-arc*18.)+.67*exp(-arc*65.)+1.86*exp(-arc*270.);
  float wisps=fbm(p*vec2(2.,3.5)+uTime*.055);
  float glow=(halo*(.66+wisps*.74)+corona)*doppler;
  float light=farLight*mix(1.05,1.78,smoothstep(-.09,.09,y))+nearLight*1.38;
  light+=exp(-abs(rf-1.69)*2.8)*.60*smoothstep(.0,.5,frontY);
  light+=exp(-abs(rb-1.68)*2.5)*.75*shadow*smoothstep(-.1,.1,y);
  light*=1.-.24*smoothstep(1.1,2.4,abs(x));
  float beam=exp(-abs(y)*12.)*exp(-abs(x)*.39)*smoothstep(.93,1.7,abs(x));
  light+=beam*.44;
  float energy=uData.y*(glow+light*doppler);
  vec3 col=heat(energy);
  if(uPalette==0){
    float warm=sat(.38-.36*x/r);
    col=mix(col,1.-exp(-vec3(.81,.285,.085)*energy),warm*smoothstep(.36,2.,energy)*.57);
    col+=vec3(.04,.046,.112)*min(1.,energy*.63);
  }
  col+=bg*shadow*(1.-.44*sat(energy));
  col+=vec3(.005,.002,.012)*(1.-shadow);
  finish(col);
}
