in float tint;
in float energy;
void main(){
  vec2 p=gl_PointCoord-.5;
  float falloff=exp(-dot(p,p)*8.);
  vec3 c=heat(.55+tint*1.6);
  if(uPalette==4)c=mix(vec3(.13,.41,1.),vec3(1.,.12,.51),tint);
  fragColor=vec4(c*energy*falloff,1.);
}
