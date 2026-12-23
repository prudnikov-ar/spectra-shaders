// Polar projection inspired by Lode Vandevenne's Tunnel Effect.
// https://lodev.org/cgtutor/tunnel.html
float strip(float d,float width,float aa){
  return 1.-smoothstep(width-aa,width+aa,abs(d));
}
float neon(float d,float width,float aa){
  float w=max(width,aa);
  return strip(d,w,aa)*width/w*4. + .71/(1.+sq(d/(width*3.2)));
}
void main(){
  vec2 p=screen();
  p+=vec2(.084*sin(.41*uTime),.36*uCamera.y+.046*sin(.57*uTime))/uView.w;
  float r=max(.001,length(p));
  float faces=uData.x,h=PI/faces,twist=.42*uData.z;
  float roll=uCamera.x+twist*(.63*uTime-.72);
  float angle=(r>.001?atan(p.y,p.x):0.)-.5*PI+roll;
  float cylinder=2.18/r;

  // For a twisted prism the angle of a face depends on the hit depth.
  // Solve a + twist*log(cos(a)) = phi inside the visible sector.
  float edge=twist*log(cos(h));
  float phi=mod(angle+twist*log(cylinder)-edge+h,2.*h)-h+edge;
  float a=phi-edge;
  for(int i=0;i<3;i++){
    if(i==2 && uQuality<2)break;
    a=clamp(a-(a+twist*log(cos(a))-phi)/(1.-twist*tan(a)),-h,h);
  }
  float z=cylinder/cos(a);
  float x=abs(tan(a))/tan(h);
  float depth=z+1.26*uTime-.36;
  float bay=floor(depth+.5),v=depth-bay;
  float ax=clamp(.6*fwidth(x),.0002,.2);
  float az=clamp(.6*fwidth(z),.0002,.25);

  vec3 blue=vec3(.016,.55,1.),pink=vec3(1.,.014,.27);
  vec3 lamp=mix(blue,pink,mod(bay,2.));
  vec3 rail=mix(pink,blue,smoothstep(-.24,.24,cos(angle+twist*log(z)-a)));
  // Split the steel lining into bevelled plates, recessed tracks and vents.
  float track=strip(x-.74,.086,ax);
  float seam=max(strip(x-.48,.012,ax),strip(x-.94,.012,ax));
  float frame=strip(v,.105,az);
  float panel=(1.-.84*track)*(1.-.9*seam)*(1.-.85*frame);
  float brush=.5;
  if(uQuality>0)brush=noise(vec2(x*114.,depth*6.));
  float vents=strip(x-.25,.08,ax)*strip(fract(depth*24.)-.5,.27,az*24.);
  panel*=1.-.66*vents*(1.-smoothstep(.005,.025,az));
  vec3 metal=vec3(.026,.037,.084)+vec3(.032,.035,.051)*brush;
  metal+=vec3(.12,.13,.21)*(strip(x-.46,.006,ax)+strip(abs(v)-.11,.006,az));
  metal+=.21*rail*exp(-abs(x-.74)*5.);
  metal+=.4*lamp*exp(-abs(v)*7.)*(.24+brush);
  vec3 col=panel*metal+vec3(.007,.006,.022);

  // Recessed emitters, their halos, and fast pulses running along the rails.
  float mask=1.-strip(x-.74,.112,ax)-strip(x-.99,.048,ax);
  float rib=neon(v,.011,az)+.28*neon(v+.055,.003,az);
  float halo=exp(-abs(v)*13.)*.41;
  vec3 light=lamp*(rib*mask+halo)+.12*sq(rib*mask);
  float pulse=fract(.227*z+uTime*.74+.17*sign(a));
  float trail=smoothstep(.43,.94,pulse)*(1.-smoothstep(.94,1.,pulse));
  float beam=neon(x-.74,.009,ax)*(.15+1.06*trail);
  beam+=neon(x-.797,.002,ax)*.34+exp(-abs(x-.74)*13.)*.19;
  light+=rail*beam+.075*sq(beam);
  col+=light*uData.y;

  // Haze replaces the distant subpixel ribs near the vanishing point.
  float fog=smoothstep(5.,22.,z);
  vec3 mist=vec3(.11,.078,.29)+vec3(.32,.14,.52)*exp(-r*6.);
  col=mix(col,mist,fog);
  col+=uData.y*vec3(.87,.55,1.)*(1.8*exp(-35.*r)+.17*exp(-58.*abs(p.y)-4.*r));
  col*=.55+.45/(1.+.12*r*r);
  finish(grade(1.-exp(-col),4));
}
