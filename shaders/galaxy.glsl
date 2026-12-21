void main(){
  vec2 uv=screen(),p=rot(-.37+uCamera.x*.31)*uv;
  p.y/=clamp(.62+uCamera.y*.4,.17,1.);
  float r=max(.0001,length(p));
  float t=uTime*.07+uCamera.x;
  vec2 plane=rot(-t)*p;
  vec2 whirl=rot(uData.z*log(r+.2))*plane;
  float fine=fbm(whirl*16.);
  float cloud=fbm(plane*5.3+fine*.6);
  float angle=atan(whirl.y,whirl.x)*uData.x;
  float spiral=.5+.5*cos(angle+cloud*5.+fine*1.85);
  float belt=pow(spiral,1.7);
  float strand=pow(.46+fine*.72+cloud*.57,4.);
  float gas=(.16+.95*belt)*strand*exp(-1.85*r*r);
  float regions=noise(plane*76.);
  float dust=smoothstep(.45,.88,cloud*.38+fine*.62);
  float stars1=stars(plane+8.,194.,.27,.16)+stars(plane,104.,.18,.22)*1.5+stars(plane,43.,.11,.68)*2.9;
  float core=exp(-6.3*r)*1.5+1.6*exp(-21.*r);
  float energy=gas*(.48+.32*regions+.92*stars1)+core+exp(-3.2*r)*.43;
  vec3 bg=cosmos(uv+vec2(.04*uCamera.x,0));
  vec3 col=heat(energy*uData.y);
  if(uPalette==1){
    col=mix(col,col.bgr*vec3(1.,.74,.98),sat(1.35-r*2.9)*.89);
    col+=vec3(.71,.29,.013)*core;
    col+=vec3(1.2,.22,.5)*dust*gas*(.68+stars1);
  }
  col+=bg+stars(plane+7.,21.,.063,.76)*gas*2.6;
  col+=vec3(1.,.9,.72)*exp(-abs(p.y)*83.-r*2.3)*.41;
  finish(col);
}
