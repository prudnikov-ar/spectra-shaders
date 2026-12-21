uniform sampler2D uInk;
void main(){
  vec2 uv=screen()/vec2(5.,2.5)+.5;
  vec2 p=abs(uv-.5);
  float fade=(1.-smoothstep(.39,.5,max(p.x,p.y)));
  vec2 ink=texture(uInk,uv).zw*fade;
  float l=ink.x+.76*ink.y;
  float edge=length(vec2(dFdx(l),dFdy(l)))*uView.z*.058;
  vec3 col=heat(l*2.1+.65*edge);
  if(uPalette==3){
    col=mix(col,vec3(.04,.42,.77)*ink.y*1.46,sat(ink.y*1.3-ink.x));
    col+=vec3(.014,.09,.27)*smoothstep(.04,.35,edge);
  }
  finish(vec3(.008,.012,.028)+col);
}
