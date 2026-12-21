import { embedded } from './embedded.js';
import { scenes, palettes, defaults } from './scenes.js';
import { icon } from './icons.js';
import { Renderer } from './gpu.js';

const $ = selector => document.querySelector(selector);
const clamp = (n,min,max) => Math.max(min,Math.min(max,n));
const canvas = $('#view'), bounds = $('#focus');
const compact = matchMedia('(max-width:900px), (max-height:625px)');
const touch = matchMedia('(pointer:coarse)');
const states = scenes.map(defaults);
let index = 0, scene = scenes[0], state = states[0];
let engine, ready=false, playing=true, dirty=true, clean=false;
let layoutUntil=0, noticeTimer, revealTimer;
let mode=0, level=2, nextUpgrade=0, samples=0, sampleStart=0, slow=0, fast=0, last=0;
const qualityNames = ['Авто','Низкое','Среднее','Высокое','Ультра'];

document.querySelectorAll('[data-icon]').forEach(el=>el.innerHTML=icon(el.dataset.icon));
function say(text){
  clearTimeout(noticeTimer);
  $('#notice').textContent=text;
  $('#notice').hidden=false;
  noticeTimer=setTimeout(()=>$('#notice').hidden=true,2100);
}
function changeButton(selector,symbol,label,key){
  const el=$(selector);
  el.innerHTML=icon(symbol);
  el.setAttribute('aria-label',label);
  el.title=label+' ('+key+')';
}
function invalidateLayout(){
  layoutUntil=performance.now()+440;
  dirty=true;
}
function resetSamples(){
  last=sampleStart=samples=slow=fast=nextUpgrade=0;
}
function panel(open){
  document.body.classList.toggle('no-panel',!open);
  $('#showPanel').setAttribute('aria-expanded',open);
  invalidateLayout();
}
function togglePanel(){
  panel(document.body.classList.contains('no-panel'));
}
function reveal(){
  $('#reveal').classList.remove('idle');
  clearTimeout(revealTimer);
  if(clean)revealTimer=setTimeout(()=>$('#reveal').classList.add('idle'),2200);
}
function hideUI(){
  clean=!clean;
  document.body.classList.toggle('clean',clean);
  $('#reveal').hidden=!clean;
  reveal();
  invalidateLayout();
}
function toggle(){
  playing=!playing;
  $('.monitor').classList.toggle('paused',!playing);
  document.body.classList.toggle('stopped',!playing);
  $('#fps').textContent='—';
  changeButton('#play',playing?'pause':'play',playing?'Пауза':'Продолжить','Пробел');
  resetSamples();
}
function controls(){
  $('#ranges').replaceChildren();
  scene.params.forEach(([title,min,max,step,,suffix],i)=>{
    const label=document.createElement('label');
    label.className='range';
    label.innerHTML=`<span>${title}</span><output></output><input type="range" min="${min}" max="${max}" step="${step}" aria-label="${title}">`;
    const input=label.querySelector('input');
    input.value=state.params[i];
    const update=()=>{
      const val=input.valueAsNumber;
      state.params[i]=val;
      const str=val.toFixed(String(step).split('.')[1]?.length||0)+suffix;
      label.querySelector('output').textContent=str;
      input.setAttribute('aria-valuetext',str);
      input.style.setProperty('--value',100*(val-min)/(max-min)+'%');
      dirty=true;
    };
    input.oninput=update;
    update();
    $('#ranges').append(label);
  });
  $('#swatches').replaceChildren();
  palettes.forEach(([name,...colors],i)=>{
    const b=document.createElement('button');
    b.style.background='linear-gradient(42deg,'+colors.join(',')+')';
    b.title=name;
    b.setAttribute('aria-label',name);
    b.setAttribute('aria-pressed',state.palette===i);
    b.onclick=()=>{
      $('#swatches [aria-pressed=true]').setAttribute('aria-pressed',false);
      b.setAttribute('aria-pressed',true);
      state.palette=i;
      dirty=true;
    };
    $('#swatches').append(b);
  });
}
function reset(){
  states[index]=state=defaults(scene);
  if(scene.id==='ink') engine?.fluid?.reset();
  controls();
  dirty=true;
}
function shuffle(){
  state.params=scene.params.map(([,min,max,step])=>min+Math.round(Math.random()*(max-min)/step)*step);
  state.palette=(state.palette+1+Math.floor(Math.random()*(palettes.length-1)))%palettes.length;
  controls();
}
function fail(message){
  $('#failure').hidden=false;
  $('#failure p').textContent=message;
  ready=false;
}
function hint(){
  let text=touch.matches?'Вращайте пальцем, масштабируйте двумя':'Тяните для вращения · Колесо для масштаба';
  if(scene.id==='ink')text=touch.matches?'Проведите пальцем, чтобы создать поток':'Зажмите и ведите, чтобы создать поток';
  if(scene.id==='particles')text=touch.matches?'Коснитесь, чтобы притянуть частицы':'Курсор отталкивает · Нажатие притягивает';
  $('#hintText').textContent=text;
}
function centerCard(){
  const nav=$('#scenes'),card=nav.children[index];
  if(!card)return;
  const x=card.offsetLeft;
  if(x<nav.scrollLeft+10 || x+card.offsetWidth>nav.scrollLeft+nav.clientWidth-10){
    nav.scrollTo({left:x-(nav.clientWidth-card.offsetWidth)/2,behavior:'smooth'});
  }
}
async function select(n){
  index=(n+scenes.length)%scenes.length;
  scene=scenes[index];
  state=states[index];
  $('h1').textContent=scene.title;
  $('#num').textContent=String(index+1).padStart(2,'0');
  canvas.setAttribute('aria-label',scene.title);
  hint();
  [...$('#scenes').children].forEach((b,i)=>b.setAttribute('aria-current',i===index));
  centerCard();
  controls();
  if(compact.matches)panel(false);
  if(!engine)return;
  ready=false;
  $('#failure').hidden=true;
  const current=scene;
  try{
    await engine.prepare(current);
    if(scene!==current)return;
    if(!mode)level=2;
    resetSamples();
    ready=dirty=true;
    invalidateLayout();
  }catch(e){
    console.error(e);
    if(scene===current) fail('Ошибка WebGL при подготовке шейдера. Попробуйте другую сцену или перезагрузите страницу.');
  }
}
function qualityMenu(open){
  $('#qualities').hidden=!open;
  $('#qualityToggle').setAttribute('aria-expanded',open);
}
function quality(n){
  mode=n;
  level=mode?mode-1:2;
  $('#qualityToggle b').textContent=qualityNames[n];
  [...$('#choices').children].forEach((b,i)=>{
    b.innerHTML=qualityNames[i]+(i===n?icon('check'):'');
    b.setAttribute('aria-pressed',i===n);
  });
  qualityMenu(false);
  resetSamples();
  invalidateLayout();
}
function layout(){
  const dpr=mode===4?Math.max(1.5,window.devicePixelRatio):window.devicePixelRatio;
  const cap=mode===0?1.55:2;
  const scale=Math.min([.58,.8,1.15,cap][level],dpr,4096/Math.max(innerWidth,innerHeight));
  const width=Math.round(innerWidth*scale),height=Math.round(innerHeight*scale);
  if(canvas.width!==width||canvas.height!==height){
    canvas.width=width;canvas.height=height;
  }
  engine.quality=level;
  const rect=bounds.getBoundingClientRect();
  const portraitScale=['fractal','glass','ink','galaxy'].includes(scene.id) ? .49 : .63;
  const radius=Math.min(rect.height*.5,rect.width*(innerWidth<681 ? portraitScale : .39));
  engine.view=[(rect.left+rect.width*.5)*scale,(innerHeight-rect.top-rect.height*.5)*scale,Math.max(radius*scale,1)];
  $('#resolution').textContent=width+' × '+height+' px';
  dirty=true;
}
function monitor(t){
  if(!sampleStart)sampleStart=t;
  else samples++;
  if(t-sampleStart<900)return;
  const fps=Math.round(samples*1000/(t-sampleStart));
  $('#fps').textContent=fps;
  samples=0;
  sampleStart=t;
  if(mode)return;
  // Hysteresis limits resolution changes around the target frame rate.
  slow=fps<42?slow+1:0;
  fast=fps>=57?fast+1:0;
  const ceiling=window.devicePixelRatio>1.15?3:2;
  if((slow>=2 && level>0)||(fast>=6 && level<ceiling && t>nextUpgrade)){
    if(slow>=2)nextUpgrade=t+30000;
    level+=slow>=2?-1:1;
    slow=fast=0;
    invalidateLayout();
  }
}
function render(t){
  requestAnimationFrame(render);
  if(!ready || document.hidden)return;
  if(layoutUntil || !engine.view){
    layout();
    if(t>=layoutUntil)layoutUntil=0;
  }
  if(!playing && !dirty)return;
  const dt=playing && last ? Math.min(.065,(t-last)/1000)*state.params[0]:0;
  last=t;
  state.time+=dt;
  engine.draw(scene,state,dt);
  dirty=false;
  if(playing)monitor(t);
}
async function fullscreen(){
  try{
    if(document.fullscreenElement) await document.exitFullscreen();
    else if(document.documentElement.requestFullscreen) await document.documentElement.requestFullscreen();
    else hideUI();
  }catch{say('Полноэкранный режим недоступен в этом браузере');}
}
function capture(){
  if(!ready)return;
  const name='Spectra-'+scene.id+'-'+Date.now()+'.png';
  engine.draw(scene,state,0);
  canvas.toBlob(blob=>{
    if(!blob)return say('Не удалось сохранить кадр');
    const a=document.createElement('a');
    a.download=name;
    a.href=URL.createObjectURL(blob);
    a.click();
    setTimeout(()=>URL.revokeObjectURL(a.href),10000);
    say('Кадр сохранён в PNG');
  });
}
const pointers=new Map();
function distance(){
  const [a,b]=pointers.values();
  return Math.hypot(a.clientX-b.clientX,a.clientY-b.clientY);
}
function zoom(factor){
  state.zoom=clamp(state.zoom*factor,.42,scene.id==='fractal'?8:3.5);
  dirty=true;
}
function pointer(event){
  if(!engine?.view)return;
  const [cx,cy,r]=engine.view,k=canvas.width/innerWidth;
  engine.pointer=[(event.clientX*k-cx)/r,(canvas.height-event.clientY*k-cy)/r,pointers.size?1:0];
}
canvas.onpointerdown=e=>{
  if(!clean && compact.matches && !document.body.classList.contains('no-panel')){panel(false);return;}
  if(clean)reveal();
  canvas.setPointerCapture(e.pointerId);
  pointers.set(e.pointerId,e);
  pointer(e);
  dirty=true;
};
canvas.onpointermove=e=>{
  if(clean)reveal();
  const old=pointers.get(e.pointerId);
  if(old){
    const multi=pointers.size===2;
    const prev=multi?distance():0;
    pointers.set(e.pointerId,e);
    if(multi)zoom(distance()/Math.max(1,prev));
    else if(scene.id!=='ink'){
      state.camera[0]+=(e.clientX-old.clientX)*.007;
      state.camera[1]=clamp(state.camera[1]+(e.clientY-old.clientY)*.006,-1.5,1.5);
    }
    dirty=true;
  }
  pointer(e);
  if(scene.id==='particles')dirty=true;
};
canvas.onpointerup=canvas.onpointercancel=e=>{
  pointers.delete(e.pointerId);
  pointer(e);
  if(e.pointerType==='touch' && engine && !pointers.size)engine.pointer=[-10,-10,0];
  dirty=true;
};
canvas.onpointerleave=()=>{
  if(engine && !pointers.size){engine.pointer=[-10,-10,0];dirty=true;}
};
canvas.onwheel=e=>{e.preventDefault();zoom(Math.exp(-e.deltaY*(e.deltaMode ? .035 : .0013)))};
$('#scenes').onwheel=e=>{
  const nav=e.currentTarget;
  if(nav.scrollWidth<=nav.clientWidth || Math.abs(e.deltaX)>Math.abs(e.deltaY))return;
  e.preventDefault();
  nav.scrollLeft+=e.deltaY*(e.deltaMode?22:1);
};
$('#total').textContent=String(scenes.length).padStart(2,'0');
scenes.forEach((s,i)=>{
  const b=document.createElement('button');
  b.className='scene';
  const preview=embedded?.previews[s.id] ?? `./assets/${s.id}.webp`;
  b.style.setProperty('--preview', `url("${preview}")`);
  b.innerHTML=`${s.title}<i aria-hidden="true"><em></em><em></em><em></em></i>`;
  b.onclick=()=>select(i);
  $('#scenes').append(b);
});
qualityNames.forEach((_,i)=>{
  const b=document.createElement('button');
  b.onclick=()=>quality(i);
  $('#choices').append(b);
});
$('#qualityToggle').onclick=()=>qualityMenu($('#qualities').hidden);
document.addEventListener('pointerdown',e=>{if(!e.target.closest('#quality'))qualityMenu(false)});
$('#play').onclick=toggle;
$('#prev').onclick=()=>select(index-1);
$('#next').onclick=()=>select(index+1);
$('#reset').onclick=reset;
$('#shuffle').onclick=shuffle;
$('#fullscreen').onclick=fullscreen;
$('#shot').onclick=capture;
$('#hide').onclick=$('#reveal').onclick=hideUI;
$('#closePanel').onclick=$('#showPanel').onclick=togglePanel;
$('#failure button').onclick=()=>location.reload();
const dialog=$('dialog');
$('#shortcuts').onclick=()=>dialog.showModal();
$('dialog button').onclick=()=>dialog.close();
dialog.onclick=e=>{if(e.target===dialog && !dialog.matches(':hover'))dialog.close()};
document.onfullscreenchange=()=>{
  const full=document.fullscreenElement;
  changeButton('#fullscreen',full?'contract':'expand',full?'Выйти из полноэкранного режима':'На весь экран','F');
  invalidateLayout();
};
let keyboardFocus=false;
document.addEventListener('pointerdown',()=>keyboardFocus=false);
document.onkeydown=e=>{
  if(e.code==='Tab')keyboardFocus=true;
  if(e.altKey||e.ctrlKey||e.metaKey||dialog.open)return;
  if(e.code==='Escape'){
    if(!$('#qualities').hidden)qualityMenu(false);
    else if(clean)hideUI();
    else panel(false);
    return;
  }
  if(e.target instanceof HTMLInputElement && e.code.startsWith('Arrow'))return;
  if(e.code==='Space' && keyboardFocus && e.target instanceof HTMLButtonElement)return;
  const actions={Space:toggle,ArrowLeft:()=>select(index-1),ArrowRight:()=>select(index+1),
    KeyR:reset,KeyP:togglePanel,KeyS:capture,KeyF:fullscreen,KeyH:hideUI,Slash:()=>dialog.showModal()};
  if(/^Digit[1-8]$/.test(e.code))select(Number(e.code.slice(-1))-1);
  else if(actions[e.code]){e.preventDefault();if(!e.repeat)actions[e.code]();}
};
window.onresize=()=>{invalidateLayout();centerCard();hint()};
document.onvisibilitychange=()=>{resetSamples();invalidateLayout()};
compact.onchange=()=>panel(!compact.matches);
canvas.addEventListener('webglcontextlost',e=>{e.preventDefault();fail('Контекст WebGL потерян. Ожидание восстановления…')});
canvas.addEventListener('webglcontextrestored',()=>location.reload());
panel(!compact.matches);
quality(0);
try{engine=new Renderer(canvas)}
catch{fail('Для просмотра нужен WebGL 2. Включите аппаратное ускорение в браузере и перезагрузите страницу.')}
select(0);
requestAnimationFrame(render);
