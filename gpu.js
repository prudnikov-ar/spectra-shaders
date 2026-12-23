import { embedded } from './embedded.js';
import { Fluid } from './fluid.js';
import { drawOptics } from './optics.js';
import { Lenses } from './lenses.js';

const fullscreen = `#version 300 es
void main() {
  vec2 pos=vec2((gl_VertexID<<1)&2,gl_VertexID&2);
  gl_Position=vec4(pos*2.-1.,0.,1.);
}`;

export function program(gl, fragment, vertex=fullscreen) {
  const id=gl.createProgram();
  for(const [type,src] of [[gl.VERTEX_SHADER,vertex],[gl.FRAGMENT_SHADER,fragment]]){
    const shader=gl.createShader(type);
    gl.shaderSource(shader,src);
    gl.compileShader(shader);
    gl.attachShader(id,shader);
    gl.deleteShader(shader);
  }
  gl.linkProgram(id);
  if (!gl.getProgramParameter(id,gl.LINK_STATUS)){
    const log=gl.getAttachedShaders(id).map(s=>gl.getShaderInfoLog(s)).join('\n');
    throw Error(log+gl.getProgramInfoLog(id));
  }
  const loc={};
  for(let i=0;i<gl.getProgramParameter(id,gl.ACTIVE_UNIFORMS);i++){
    const {name}=gl.getActiveUniform(id,i);
    loc[name]=gl.getUniformLocation(id,name);
  }
  return {id,loc};
}
const sources=new Map();
function load(name){
  if(embedded) return embedded.shaders[name];
  if(!sources.has(name)) sources.set(name,fetch(`./shaders/${name}.glsl`).then(r=>{
    if(!r.ok) throw Error('Не найден '+name+'.glsl');
    return r.text();
  }));
  return sources.get(name);
}

// The second channel stores the next slice of a periodic 3D noise field.
function noiseTexture(gl){
  const bytes=new Uint8Array(256*256*2);
  let seed=69842;
  for(let i=0;i<bytes.length;i+=2){
    seed=(Math.imul(1664525,seed)+1013904223)>>>0;
    bytes[i]=seed>>>24;
  }
  for(let y=0;y<256;y++) for(let x=0;x<256;x++){
    bytes[2*(y*256+x)+1]=bytes[2*(((y+17)&255)*256+((x+37)&255))];
  }
  const texture=gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D,texture);
  gl.texImage2D(gl.TEXTURE_2D,0,gl.RG8,256,256,0,gl.RG,gl.UNSIGNED_BYTE,bytes);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);
  return texture;
}

export class Renderer {
  constructor(canvas){
    this.canvas=canvas;
    const gl=this.gl=canvas.getContext('webgl2',{antialias:false,alpha:false,depth:false,stencil:false,powerPreference:'high-performance'});
    if(!gl) throw Error('WebGL 2');
    this.noise=noiseTexture(gl);
    this.programs=new Map();
    this.quality=2;
    this.pointer=[-10,-10,0];
  }
  async prepare(scene){
    const {gl,programs}=this;
    if(programs.has(scene.id)) return;
    const [common,sky,source,vert,sim,beams]=await Promise.all([
      load('common'),scene.space?load('space'):'',load(scene.id),
      scene.id==='particles'?load('points'):fullscreen,scene.id==='ink'?load('fluid'):null,
      scene.id==='lenses'?Promise.all([load('beam'),load('beam-vertex')]):null
    ]);
    if(programs.has(scene.id))return;
    if(sim) this.fluid=new Fluid(gl,program,sim);
    if(beams)this.lenses=new Lenses(gl,program(gl,common+beams[0],beams[1]));
    const shader=program(gl,common+sky+source,vert);
    programs.set(scene.id,shader);
  }
  draw(scene,state,dt){
    const {gl,canvas,view,quality}=this;
    const shader=this.programs.get(scene.id);
    if(!shader || !view)return;
    const {id,loc}=shader;
    const particles=scene.id==='particles';
    if(scene.id==='ink') this.fluid.update(dt,state,this.pointer,quality);
    gl.bindFramebuffer(gl.FRAMEBUFFER,null);
    gl.viewport(0,0,canvas.width,canvas.height);
    gl.useProgram(id);
    gl.uniform2f(loc.uResolution,canvas.width,canvas.height);
    gl.uniform4f(loc.uView,...view,state.zoom);
    gl.uniform2fv(loc.uCamera,state.camera);
    gl.uniform3fv(loc.uPointer,this.pointer);
    gl.uniform3fv(loc.uData,state.params.slice(1));
    gl.uniform1f(loc.uTime,state.time);
    gl.uniform1i(loc.uPalette,state.palette);
    gl.uniform1i(loc.uQuality,quality);
    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D,this.noise);
    gl.uniform1i(loc.uNoise,0);
    if(scene.id==='ink'){
      gl.activeTexture(gl.TEXTURE1);
      gl.bindTexture(gl.TEXTURE_2D,this.fluid.texture);
      gl.uniform1i(loc.uInk,1);
    }
    if(scene.id==='optics')drawOptics(gl,loc,state,this.pointer,this.vertical);
    if(scene.id==='lenses')this.lenses.prepare(loc,state,this.pointer,this.vertical);
    if(scene.trail){
      const trail=state.trail;
      while(trail?.length && state.time-trail[0][2]>4)trail.shift();
      gl.uniform1i(loc.uCount,trail?.length||0);
      if(trail?.length)gl.uniform4fv(loc['uStroke[0]'],trail.flat());
    }
    if(particles){
      gl.clearColor(.012,.009,.031,1);
      gl.clear(gl.COLOR_BUFFER_BIT);
      gl.enable(gl.BLEND);
      gl.blendFunc(gl.ONE,gl.ONE);
      gl.drawArrays(gl.POINTS,0,Math.round(state.params[1]*1e6));
      gl.disable(gl.BLEND);
    }else{
      gl.drawArrays(gl.TRIANGLES,0,3);
      if(scene.id==='lenses')this.lenses.draw(view,state,this.vertical);
    }
  }
}
