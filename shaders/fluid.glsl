precision highp float;
precision highp sampler2D;
uniform sampler2D flow,pressure;
uniform int operation;
uniform float time,stepTime;
uniform vec3 params;
uniform vec4 brush;
uniform bool paint;
out vec4 result;

vec4 field(sampler2D tex,vec2 uv){
  vec4 v=texture(tex,uv);
  #ifdef FIXED_POINT
  v.xy=(v.xy*255.-128.)*(8./127.);
  #endif
  return v;
}
vec4 storeField(vec4 v){
  #ifdef FIXED_POINT
  v.xy=(v.xy*(127./8.)+128.)/255.;
  #endif
  return v;
}
vec2 spin(vec2 d){return vec2(-d.y,d.x);}
float spot(vec2 d,float r){return exp(-dot(d,d)/(r*r));}

void main(){
  vec2 pixel=1./vec2(textureSize(flow,0));
  vec2 uv=gl_FragCoord.xy*pixel;
  vec2 p=(uv-.5)*vec2(5.,2.5);
  vec2 x=vec2(pixel.x,0),y=vec2(0,pixel.y);
  vec4 v=field(flow,uv);
  vec2 vel=v.xy;
  vec3 pres=field(pressure,uv).xyz;
  vec4 outputField=vec4(0.);
  if(operation==0){
    vec2 q=p;
    q.y+=.27*sin(p.x*4.)+.1*sin(p.x*7.);
    vec2 base=spin(p)*spot(p,.9)*4.9;
    vec2 dyes=vec2(spot(q*vec2(.23,1.),.26),spot((q-.13)*vec2(.21,.8),.2));
    dyes*=.62+.31*sin(q.y*32.+q.x*8.);
    outputField=vec4(base,dyes);
  }else if(operation==1){
    // Semi-Lagrangian transport and moving dye emitters.
    vec2 mid=field(flow,uv-.5*stepTime*pixel*vel).xy;
    v=field(flow,uv-stepTime*pixel*mid);
    v.xy*=exp(-.011*stepTime);
    v.zw*=exp(-.018*stepTime*params.z);
    for(int i=0;i<3;i++){
      float phase=2.0944*float(i);
      float a=time*1.25+phase;
      vec2 center=vec2(.78*cos(a),.45*sin(a*1.36+phase));
      vec2 offset=p-center;
      float source=spot(offset,.083+.036*cos(2.8*a));
      vec2 force=vec2(-sin(a),cos(a*1.36+phase))*.52+spin(offset)*(6.7+6.*sin(a*2.1));
      v.xy+=force*source*stepTime*params.x;
      v.zw+=source*(.043*stepTime)*vec2(.8+.68*cos(phase),.82-.55*cos(phase));
    }
    if(paint){
      vec2 delta=brush.xy-brush.zw;
      float h=clamp(dot(p-brush.zw,delta)/max(1e-8,dot(delta,delta)),0.,1.);
      vec2 d=p-mix(brush.zw,brush.xy,h);
      float g=spot(d,params.y);
      v.xy+=g*(clamp(delta*65.,-6.,6.)+spin(d)*8.)*params.x;
      v.zw+=g*vec2(.51,.23);
    }
    outputField=clamp(v,vec4(-7.,-7.,0,0),vec4(7.,7.,1.,1.));
  }else if(operation==2){
    float div=field(flow,uv+x).x-field(flow,uv-x).x+field(flow,uv+y).y-field(flow,uv-y).y;
    float curl=field(flow,uv+x).y-field(flow,uv-x).y-field(flow,uv+y).x+field(flow,uv-y).x;
    outputField=vec4(pres.x*.84,div*.5,.5+.126*curl,0.);
  }else if(operation==3){
    // Jacobi relaxation of the pressure Poisson equation.
    float sum=field(pressure,uv+x).x+field(pressure,uv-x).x+field(pressure,uv+y).x+field(pressure,uv-y).x;
    outputField=vec4(.25*(sum-pres.y),pres.y,pres.z,0.);
  }else if(operation==4){
    vec2 grad=vec2(field(pressure,uv+x).x-field(pressure,uv-x).x,
                   field(pressure,uv+y).x-field(pressure,uv-y).x);
    // Restore rotational detail lost to numerical diffusion.
    vec2 curlGrad=vec2(abs(field(pressure,uv+x).z-.5)-abs(field(pressure,uv-x).z-.5),
                       abs(field(pressure,uv+y).z-.5)-abs(field(pressure,uv-y).z-.5));
    vec2 confinement=spin(curlGrad)*(pres.z-.5)/(.003+length(curlGrad));
    v.xy-=.5*grad+stepTime*confinement*.61;
    if(abs(p.x)>2.47)v.x=0.;
    if(abs(p.y)>1.22)v.y=0.;
    outputField=v;
  }
  result=storeField(outputField);
}
