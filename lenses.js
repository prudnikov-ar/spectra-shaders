import { deflect } from './optics.js';

// The camera sees a little of the circular faces. Project the meridional
// section of each lens by the same factor as the rays travelling through it.
const viewCos=.989;
const initial=[-.69,.006,.59,-.015];
const bands=23;
const clamp=(x,lo,hi)=>Math.max(lo,Math.min(x,hi));

// A surface of signed curvature k passes through x=v. Its profile satisfies
// k*((x-v)^2+y^2)+2*(x-v)=0, including the flat case when k is zero.
function shape(radius,k0,k1,rim){
  const sag=k=>k*radius**2/(1+Math.sqrt(1-(k*radius)**2));
  const a=sag(k0),b=sag(k1);
  const left=-rim+Math.min(0,a),right=rim+Math.max(0,b);
  return {radius,faces:[left,k0,right,k1],caps:[left-a,right-b]};
}
const objective=shape(.675,-1.26,1.19,.045);
const second=bend=>shape(.61,.14-1.13*bend,.14+1.31*bend,.067);

function intersect(lenses,positions,x,y,dx,dy){
  let hit=null;
  for(let i=0;i<2;i++){
    const {radius,faces,caps}=lenses[i];
    const px=x-positions[i*2]/viewCos,py=y-positions[i*2+1];
    function take(t,tx,ty,side){
      if(t>1e-5 && (!hit||t<hit.t))hit={t,tx,ty,face:4*i+side};
    }
    for(let j=0;j<4;j+=2){
      const u=px-faces[j],k=faces[j+1];
      const b=dx+k*(u*dx+py*dy),c=2*u+k*(u*u+py*py);
      const d=b*b-k*c;
      if(d<0)continue;
      // Stable quadratic roots, including nearly flat and grazing surfaces.
      const q=-b-(b<0?-1:1)*Math.sqrt(d);
      for(const t of [c/q,q/k]){
        if(!(t>1e-5&&Number.isFinite(t)))continue;
        const nx=1+k*(u+t*dx),height=py+t*dy;
        if(nx>0&&Math.abs(height)<=radius)take(t,-k*height,nx,j/2);
      }
    }
    // The polished edge closes the glass at both ends of this section.
    if(Math.abs(dy)>1e-8)for(const sign of [-1,1]){
      const t=(sign*radius-py)/dy;
      const edge=px+dx*t;
      if(edge>=caps[0]&&edge<=caps[1])take(t,1,0,sign>0?2:3);
    }
  }
  return hit;
}

function path(lenses,positions,y,angle,index){
  let x=-16,dx=Math.cos(angle),dy=Math.sin(angle);
  y+=Math.tan(angle)*x;
  let inside=false,distance=0;
  const segments=[];
  for(let bounce=0;bounce<11;bounce++){
    const hit=intersect(lenses,positions,x,y,dx,dy);
    const t=hit?.t??36;
    const endX=x+dx*t,endY=y+dy*t;
    segments.push({x:x*viewCos,y,endX:endX*viewCos,endY,face:hit?.face,distance});
    if(!hit)break;
    // Keep the animated pulse continuous across projected segment boundaries.
    distance+=t*Math.hypot(dx*viewCos,dy);
    x=endX;y=endY;
    const [vx,vy,crossed]=deflect(hit.tx,hit.ty,dx,dy,inside?index:1/index);
    if(crossed)inside=!inside;
    dx=vx;dy=vy;
  }
  return segments;
}

// Interpolate only between colours that hit the same sequence of faces.
// Total internal reflection can split adjacent wavelengths into separate paths.
function spacing(r,adjacent){
  const dx=adjacent.endX-adjacent.x,dy=adjacent.endY-adjacent.y;
  const len=Math.hypot(dx,dy);
  const gap=(x,y)=>Math.abs((x-adjacent.x)*dy-(y-adjacent.y)*dx)/len;
  return [gap(r.x,r.y),gap(r.endX,r.endY)];
}

export function traceLenses(positions,params,camera){
  const [,count,bend,dispersion]=params;
  const lenses=[objective,second(bend)];
  const lines=[];
  const add=(r,wavelength,a=0,b=0)=>lines.push(
    r.x,r.y,r.endX,r.endY,wavelength,r.distance,a,b);
  for(let i=0;i<count;i++){
    const y=camera[1]+(count===1?0:.566*(i/(count-1)-.5));
    const paths=Array.from({length:bands},(_,j)=>{
      const index=1.6+.12*dispersion*(j/(bands-1)-.5);
      return path(lenses,positions,y,camera[0],index);
    });
    add(paths[0][0],-1);
    paths.forEach((segments,j)=>{
      let adjacent=[paths[j-1],paths[j+1]].filter(Boolean);
      for(let k=1;k<segments.length;k++){
        const r=segments[k];
        adjacent=adjacent.filter(p=>p[k]&&p[k].face===r.face);
        let a=0,b=0;
        for(const p of adjacent){
          const [u,v]=spacing(r,p[k]);
          a+=u/adjacent.length;b+=v/adjacent.length;
        }
        add(r,j/(bands-1),a,b);
      }
    });
  }
  return {lenses,lines:new Float32Array(lines)};
}

export class Lenses {
  constructor(gl,shader){
    this.gl=gl;
    this.shader=shader;
    this.vao=gl.createVertexArray();
    this.buffer=gl.createBuffer();
    gl.bindVertexArray(this.vao);
    gl.bindBuffer(gl.ARRAY_BUFFER,this.buffer);
    for(let i=0;i<2;i++){
      gl.enableVertexAttribArray(i);
      gl.vertexAttribPointer(i,4,gl.FLOAT,false,32,16*i);
      gl.vertexAttribDivisor(i,1);
    }
    gl.bindVertexArray(null);
    gl.bindBuffer(gl.ARRAY_BUFFER,null);
  }
  pick(state,[x,y],vertical){
    if(vertical)[x,y]=[-y,x];
    const p=state.positions??initial;
    const shapes=[objective,second(state.params[2])];
    for(const [i,{radius,faces}] of shapes.entries()){
      const u=x/state.zoom-p[2*i],v=y/state.zoom-p[2*i+1];
      if(Math.abs(v)>radius+.045)continue;
      const r2=Math.min(v*v,radius*radius);
      const edge=(x,k)=>viewCos*(x-k*r2/(1+Math.sqrt(1-k*k*r2)));
      if(u>=edge(faces[0],faces[1])-.067&&u<=edge(faces[2],faces[3])+.067)return i;
    }
    return -1;
  }
  move(state,dx,dy){
    if(state.selected<0){
      state.camera[0]=clamp(state.camera[0]+.54*dx,-.45,.45);
      state.camera[1]=clamp(state.camera[1]+dy,-.7,.7);
      return;
    }
    const p=state.positions??=[...initial];
    const i=state.selected*2;
    // Keep both glasses reachable and disjoint even at maximum curvature.
    p[i]=clamp(p[i]+dx,i===0?-1.24:p[0]+.81,i===0?p[2]-.81:1.24);
    p[i+1]=clamp(p[i+1]+dy,-.67,.67);
  }
  prepare(loc,state,pointer,vertical){
    const {gl}=this;
    const pos=state.positions??initial;
    const key=[...pos,...state.params.slice(1),...state.camera].join(',');
    if(key!==this.key){
      const {lenses,lines}=traceLenses(pos,state.params,state.camera);
      this.shapes=lenses;
      this.count=lines.length/8;
      gl.bindBuffer(gl.ARRAY_BUFFER,this.buffer);
      gl.bufferData(gl.ARRAY_BUFFER,lines,gl.DYNAMIC_DRAW);
      gl.bindBuffer(gl.ARRAY_BUFFER,null);
      this.key=key;
    }
    gl.uniform4fv(loc.uCentre,pos);
    gl.uniform1f(loc.uCos,viewCos);
    gl.uniform4fv(loc['uFaces[0]'],this.shapes.flatMap(s=>s.faces));
    gl.uniform3fv(loc['uRim[0]'],this.shapes.flatMap(s=>[s.radius,...s.caps]));
    gl.uniform1i(loc.uSelected,state.selected??this.pick(state,pointer,vertical));
    gl.uniform1i(loc.uVertical,vertical?1:0);
  }
  draw(view,state,vertical){
    const {gl,vao,count,shader:{id,loc}}=this;
    gl.useProgram(id);
    gl.uniform4f(loc.uView,...view,state.zoom);
    gl.uniform2f(loc.uResolution,gl.drawingBufferWidth,gl.drawingBufferHeight);
    gl.uniform1f(loc.uTime,state.time);
    gl.uniform1i(loc.uVertical,vertical?1:0);
    gl.uniform1f(loc.uBands,bands);
    gl.bindVertexArray(vao);
    gl.enable(gl.BLEND);
    gl.blendFunc(gl.ONE,gl.ONE);
    gl.drawArraysInstanced(gl.TRIANGLE_STRIP,0,4,count);
    gl.disable(gl.BLEND);
    gl.bindVertexArray(null);
  }
}
