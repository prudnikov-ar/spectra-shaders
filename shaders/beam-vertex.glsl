#version 300 es
// One instanced strip for each straight section of a ray.
layout(location=0) in vec4 endpoints;
layout(location=1) in vec4 properties;
uniform vec4 uView;
uniform vec2 uResolution;
uniform bool uVertical;
out vec2 offset;
flat out vec4 band;
flat out float span;
void main(){
  vec2 v=endpoints.zw-endpoints.xy;
  span=length(v);
  vec2 dir=v/span;
  float side=float(gl_VertexID&1)*2.-1.;
  float end=float(gl_VertexID>>1);
  float px=1./(uView.z*uView.w);
  vec2 w=clamp(properties.zw*2.8,vec2(.05+px*2.),vec2(.22));
  if(properties.x<0.)w=vec2(.102);
  offset=vec2(mix(-.075,span+.075,end),mix(w.x,w.y,end)*side);
  band=properties;
  vec2 p=endpoints.xy+mat2(dir,vec2(-dir.y,dir.x))*offset;
  if(uVertical)p=vec2(p.y,-p.x);
  gl_Position=vec4((p*uView.z*uView.w+uView.xy)*2./uResolution-1.,0.,1.);
}
