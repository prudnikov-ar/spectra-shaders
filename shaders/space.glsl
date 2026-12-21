float stars(vec2 p,float density,float radius,float cut){
  vec2 uv=p*density, id=floor(uv);
  float k=hash21(id+71.3);
  vec2 d=fract(uv)-.18-.64*vec2(hash21(id),hash21(id+.18));
  float r2=dot(d,d)/(radius*radius);
  float size=smoothstep(cut,1.,k);
  return size*(exp(-r2*3.)+size*(.12*exp(-r2*.18)+.017*exp(-r2*.025)));
}
vec3 cosmos(vec2 p){
  vec2 cloud=rot(.37)*p;
  cloud.y+=.24*sin(2.*p.x+1.)-.19;
  float a=fbm(cloud*vec2(2.2,3.4)+13.);
  float b=fbm(cloud*vec2(4.5,7.2)+a*3.);
  float dust=smoothstep(.31,.84,.46*b+.54*a);
  float strand=exp(-1.7*abs(cloud.y+a*.6-.3));
  float gas=(.055+.46*dust)*strand*(.38+b*b)*smoothstep(.22,.68,a);
  vec3 col=vec3(.009,.009,.024)+heat(gas*.9)*vec3(1.,.95,.75);
  float s=stars(p,113.,.20,.69)*.27+stars(p+7.,63.,.139,.77)*.66+
          stars(p+11.,22.,.071,.83)*1.55+stars(p-5.,8.,.038,.91)*1.89;
  return col+s*(.32+.78*a+gas)*mix(vec3(.69,.73,1.),vec3(1.,.79,.65),b*b);
}
