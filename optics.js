// Trace the beam once per optical configuration. The fragment shader renders
// these paths, using the same six edges for the glass and the silver mirrors.
const mirrors=[[-.12,.61],[-1.03,-.063],[-.53,-.61]];
const pivot=[.47,-.035];
const glass=[[.47,.625],[-.027,-.365],[.967,-.365]];
const source=[-1.57,.145];
const angle=([x,y],[a,b])=>Math.atan2(b-y,a-x);
const launch=angle(source,mirrors[0]);
const route=[source,...mirrors,[.185,.057]];
const rests=mirrors.map((m,i)=>(angle(route[i],m)+angle(m,route[i+2]))*.5);
const rad=Math.PI/180;

export function pickOptic([x,y],zoom,vertical){
  if(vertical)[x,y]=[-y,x];
  x/=zoom;y/=zoom;
  for(const [i,[a,b]] of mirrors.entries()){
    if(Math.hypot(x-a,y-b)<.36)return i;
  }
  return Math.hypot(x-pivot[0],y-pivot[1])<.71?3:-1;
}

function surfaces(turn){
  // Each edge is encoded as its centre and half-vector.
  const result=mirrors.map(([x,y],i)=>{
    const a=rests[i]+turn[i];
    return [x,y,.293*Math.cos(a),.293*Math.sin(a)];
  });
  const c=Math.cos(turn[3]),s=Math.sin(turn[3]);
  const corners=glass.map(([x,y])=>{
    x-=pivot[0];y-=pivot[1];
    return [pivot[0]+x*c-y*s,pivot[1]+x*s+y*c];
  });
  corners.forEach(([x,y],i)=>{
    const [a,b]=corners[(i+1)%3];
    result.push([.5*(x+a),.5*(y+b),.5*(a-x),.5*(b-y)]);
  });
  return result;
}

// Intersect a half-line with each finite face and choose the first contact.
function closest(edges,x,y,dx,dy){
  let distance=32,face=-1;
  for(let i=0;i<edges.length;i++){
    const [cx,cy,tx,ty]=edges[i];
    const cross=dx*ty-dy*tx;
    if(Math.abs(cross)<1e-8)continue;
    const t=((cx-x)*ty-(cy-y)*tx)/cross;
    if(t<1e-5||t>=distance)continue;
    if(Math.abs((cx-x)*dy-(cy-y)*dx)>Math.abs(cross))continue;
    face=i;
    distance=t;
  }
  return {face,distance};
}

export function deflect(tx,ty,dx,dy,ratio){
  const length=Math.hypot(tx,ty);
  const tangent=(dx*tx+dy*ty)/length;
  const normal=(dy*tx-dx*ty)/length;
  // Preserve the tangential wave vector across an interface (Snell's law).
  // A grazing ray above the critical angle stays inside the glass.
  if(ratio && Math.abs(tangent*ratio)<1){
    const t=ratio*tangent,n=Math.sign(normal)*Math.sqrt(1-t*t);
    return [(t*tx-n*ty)/length,(t*ty+n*tx)/length,true];
  }
  return [dx+2*normal*ty/length,dy-2*normal*tx/length,false];
}

function follow(edges,x,y,dx,dy,index){
  let inside=!!index;
  const path=[];
  for(let bounce=0;bounce<(index?6:10);bounce++){
    const {face,distance}=closest(edges,x,y,dx,dy);
    path.push({x,y,dx,dy,distance,face});
    if(face<0||(!index&&face>=3))break;
    x+=dx*distance;
    y+=dy*distance;
    const ratio=face<3?0:inside?index:1/index;
    const [vx,vy,crossed]=deflect(edges[face][2],edges[face][3],dx,dy,ratio);
    if(crossed)inside=!inside;
    dx=vx;dy=vy;
  }
  return path;
}

const bands=15;
export function traceOptics(turn,offset,dispersion){
  const edges=surfaces(turn);
  const a=launch+offset*rad;
  const white=follow(edges,...source,Math.cos(a),Math.sin(a),0);
  const rays=[];
  for(const {x,y,dx,dy,distance} of white)rays.push(x,y,dx,dy,distance,-1,0,0);
  const hit=white.at(-1);
  if(hit.face>=3){
    const {x,y,dx,dy,distance,face}=hit;
    const paths=Array.from({length:bands},(_,i)=>{
      // Emphasise the difference in refractive index for a readable spectrum.
      const index=1.48+.44*dispersion*(i/(bands-1)-.5);
      const [vx,vy]=deflect(edges[face][2],edges[face][3],dx,dy,1/index);
      // The first segment of each band starts just inside the glass.
      return follow(edges,x+dx*distance,y+dy*distance,vx,vy,index);
    });
    paths.forEach((path,i)=>{
      path.forEach(({x,y,dx,dy,distance,face},j)=>{
        // Adjacent rays determine the width of each colour at both ends.
        // Don't interpolate across different paths near total reflection.
        const near=[paths[i-1],paths[i+1]]
          .filter(p=>p?.[j]?.face===face && (!j||p[j-1].face===path[j-1].face))
          .map(p=>p[j]);
        let start=0,end=0;
        for(const r of near){
          const d=(x-r.x)*r.dy-(y-r.y)*r.dx;
          start+=Math.abs(d)/near.length;
          end+=Math.abs(d+distance*(dx*r.dy-dy*r.dx))/near.length;
        }
        rays.push(x,y,dx,dy,distance,i/(bands-1),start,end);
      });
    });
  }
  return {edges:edges.flat(),rays};
}

const cache=new WeakMap();
export function drawOptics(gl,loc,state,pointer,vertical){
  const {params,zoom,turn=[0,0,0,0]}=state;
  const key=[params[1],params[2],...turn].join(',');
  let data=cache.get(state);
  if(data?.key!==key){
    data={key,...traceOptics(turn,params[1],params[2])};
    cache.set(state,data);
  }
  gl.uniform4fv(loc['uEdge[0]'],data.edges);
  gl.uniform4fv(loc['uRay[0]'],data.rays);
  gl.uniform1i(loc.uRayCount,data.rays.length/8);
  gl.uniform1i(loc.uSelected,state.selected??pickOptic(pointer,zoom,vertical));
  gl.uniform1i(loc.uVertical,vertical?1:0);
}
