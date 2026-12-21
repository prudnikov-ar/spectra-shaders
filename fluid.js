// Two ping-pong pairs hold (velocity, dyes) and (pressure, divergence).
// The simulation grid stays fixed when the display resolution adapts.
export class Fluid {
  constructor(gl,program,source){
    this.gl=gl;
    this.width=960;
    this.height=480;
    const fp=gl.getExtension('EXT_color_buffer_float')||gl.getExtension('EXT_color_buffer_half_float');
    this.solver=program(gl,'#version 300 es\n'+(fp?'':'#define FIXED_POINT\n')+source);
    const field=()=>{
      const tex=gl.createTexture();
      gl.bindTexture(gl.TEXTURE_2D,tex);
      gl.texImage2D(gl.TEXTURE_2D,0,fp?gl.RGBA16F:gl.RGBA8,this.width,this.height,0,gl.RGBA,fp?gl.HALF_FLOAT:gl.UNSIGNED_BYTE,null);
      for(const param of [gl.TEXTURE_MIN_FILTER,gl.TEXTURE_MAG_FILTER])gl.texParameteri(gl.TEXTURE_2D,param,gl.LINEAR);
      for(const param of [gl.TEXTURE_WRAP_S,gl.TEXTURE_WRAP_T])gl.texParameteri(gl.TEXTURE_2D,param,gl.CLAMP_TO_EDGE);
      const fbo=gl.createFramebuffer();
      gl.bindFramebuffer(gl.FRAMEBUFFER,fbo);
      gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,tex,0);
      if(gl.checkFramebufferStatus(gl.FRAMEBUFFER)!==gl.FRAMEBUFFER_COMPLETE)throw Error('Fluid framebuffer');
      return {tex,fbo};
    };
    this.flow=[field(),field()];
    this.pressure=[field(),field()];
    this.reset();
  }
  get texture(){return this.flow[0].tex}
  reset(){
    this.initial=true;
    this.previous=null;
  }
  pass(kind,pair){
    const gl=this.gl;
    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D,this.flow[0].tex);
    gl.activeTexture(gl.TEXTURE1);
    gl.bindTexture(gl.TEXTURE_2D,this.pressure[0].tex);
    gl.bindFramebuffer(gl.FRAMEBUFFER,pair[1].fbo);
    gl.uniform1i(this.solver.loc.operation,kind);
    gl.drawArrays(gl.TRIANGLES,0,3);
    pair.reverse();
  }
  update(dt,state,pointer,quality){
    if(!this.initial && dt<=0)return;
    const {gl,flow,pressure,solver:{loc,id}}=this;
    gl.viewport(0,0,this.width,this.height);
    gl.useProgram(id);
    gl.uniform1i(loc.flow,0);
    gl.uniform1i(loc.pressure,1);
    gl.uniform1f(loc.time,state.time);
    gl.uniform1f(loc.stepTime,Math.min(dt*60,2.5));
    gl.uniform3fv(loc.params,state.params.slice(1));
    const x=pointer[0]/state.zoom, y=pointer[1]/state.zoom;
    const [px,py]=this.previous||[x,y];
    gl.uniform4f(loc.brush,x,y,px,py);
    gl.uniform1i(loc.paint,pointer[2]);
    this.previous=pointer[2]?[x,y]:null;
    if(this.initial){
      this.pass(0,flow);
      this.pass(5,pressure);
      this.initial=false;
    }
    this.pass(1,flow);
    this.pass(2,pressure);
    for(let i=0;i<6+quality*3;i++)this.pass(3,pressure);
    this.pass(4,flow);
  }
}
