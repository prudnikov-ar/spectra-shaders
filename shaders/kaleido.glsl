// Polar mirrors from Daniel Ilett's Crazy Kaleidoscopes, with nested enamel petals.
// https://danielilett.com/2020-02-19-tut3-8-crazy-kaleidoscopes/
float filigree(float d,float w,float px){
  return (1.-smoothstep(w-px,w+px,abs(d)))*min(1.,1.7*w/px);
}
void main(){
  vec2 p=screen();
  float t=uTime*.42;
  float r=length(p);
  float a=atan(p.y,p.x+.00001)-PI*.5+uCamera.x+t*.16;
  float px=1./(uView.z*uView.w);
  float halfArc=PI/uData.x;
  vec3 c=vec3(.006,.012,.03);
  float turn=uCamera.y*2.+.56*sin(.8*t);
  vec3 brass=vec3(1.,.49,.128);
  float rays=cos(uData.x*(a-.45*uData.z*r+.08*sin(t)));
  float lace=r+.14*rays;
  float ornament=filigree(lace-.79,.002,px)+filigree(lace-.82,.004,px)
                +filigree(r-.98+.21*rays,.002,px);
  c+=brass*(.38*ornament+.058*exp(-abs(lace-.8)*17.));
  c+=vec3(.01,.13,.18)*exp(-sq(r-.68)*4.)*sq(.55+.45*rays);
  // Work from the back to the centre so the blades partly hide their neighbours.
  float scale=.99;
  for(int i=0;i<7;i++){
    if(i>=int(uData.y))break;
    float k=float(i);
    float phase=k*2.3+t+turn;
    float x=r/scale;
    if(x>1.18){
      scale*=.677+.06*sin(phase*.77);
      continue;
    }
    float phi=a+uData.z*(x-.32)*1.25+.47*halfArc*sin(phase)+k*halfArc;
    float mirror=mod(phi+halfArc,2.*halfArc)-halfArc;
    vec2 q=x*vec2(cos(mirror),abs(sin(mirror))/sin(halfArc));
    float w=px/scale;
    float open=.76+.24*sin(phase*.78+turn);
    q.y*=.85/open;
    vec2 f=vec2((q.x-.53)*1.97,q.y*1.55+.57);
    float d=length(f)-1.04;
    float edge=max(w*2.7,.001);
    // Faceted, ribbed interior with a pair of inlaid arcs.
    float cut=length((q-vec2(.58,.35+sin(phase)*.16))*vec2(1.3,1.7))-.42;
    float cut2=length((q-vec2(.59,-.07))*vec2(1.,.78))-.235;
    float ridge=.5+.5*cos(54.*d+18.*q.x+1.6*sin(phase));
    float lit=.5+.5*cos(8.*q.x-5.*q.y+phase);
    vec3 jewel=mix(vec3(.006,.089,.134),vec3(.008,.63,.68),lit);
    vec3 ruby=mix(vec3(.35,.012,.044),vec3(1.,.17,.025),lit);
    vec3 petal=mix(jewel,ruby,.5+.5*cos(k*2.73+.74*cos(t*.7)));
    petal=mix(petal,petal.bgr,.56*smoothstep(-edge,edge,cut2));
    petal*=(.24+.54*ridge+.31*lit)*(1.+.69*smoothstep(-edge,edge,cut));
    petal*=.52+.48*sat(-d*11.);
    float flash=pow(.5+.5*cos(14.*q.x+7.*q.y+phase),7.);
    vec3 metal=brass*(.75+2.2*flash)+vec3(.69,.52,.28)*flash;
    float line=filigree(d+.026,.012,edge)+.49*filigree(d+.081,.005,edge);
    line+=.76*filigree(cut,.005,w)+.41*filigree(cut2,.003,w);
    petal+=metal*line+brass*.14*exp(-11.*abs(d));
    petal+=vec3(.66,.87,1.)*(.28+.5*flash)*filigree(q.y,.005,w);
    float gem=length(vec2(q.x-.79,q.y*.63));
    petal+=metal*filigree(gem-.049,.005,w)+vec3(1.,.81,.59)*1.9*exp(-sq(gem*33.));
    c*=1.-.74*exp(-5.*max(0.,d));
    c=mix(c,petal,1.-smoothstep(-edge,edge,d));
    c+=metal*(.11*exp(-sq(d*19.))+.52*filigree(d,.005,edge));
    scale*=.677+.06*sin(phase*.77);
  }
  float core=r/scale;
  c+=brass*(.46*exp(-1.65*core)+.82*filigree(core-.28,.04,px/scale));
  c+=vec3(1.,.78,.49)*2.8*exp(-sq(core*5.));
  c+=vec3(.29,.046,.025)*.19*exp(-sq(r-.9)*10.);
  finish(grade(1.-exp(-c*1.29),2));
}
