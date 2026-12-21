(()=>{

const {T,L}=window.eliaViewerRuntime, host=document.querySelector('#host'), status=document.querySelector('#status'), empty=document.querySelector('#empty'), fileInput=document.querySelector('#select'), pause=document.querySelector('#pause'), frame=document.querySelector('#frame');
function showError(e){status.textContent='열지 못했어요: '+(e?.message||e);empty.hidden=false;empty.textContent=status.textContent;}
let renderer;
try{renderer=new T.WebGLRenderer({antialias:true,alpha:true,powerPreference:'high-performance'});renderer.setPixelRatio(Math.min(devicePixelRatio,1.65));renderer.outputColorSpace=T.SRGBColorSpace;renderer.toneMapping=T.ACESFilmicToneMapping;renderer.toneMappingExposure=1.12;host.append(renderer.domElement);}catch(e){showError('WebGL이 꺼져 있어요. Chrome 또는 Edge의 그래픽 가속을 확인하세요.');}
const loader=new L(), scene=new T.Scene(), camera=new T.OrthographicCamera(-1,1,1,-1,.01,20);scene.add(new T.HemisphereLight(0xffffff,0xa6bbd2,2.05));const key=new T.DirectionalLight(0xfff1e9,1.20);key.position.set(-3,4,5);scene.add(key);
let stage=null, mixer=null, clips=[], yaw=0, pitch=.025, focus=false, zoom=1, paused=false, mode='Idle', loadId=0,last=performance.now(),mouse=null,dirty=true;
function fitCamera(){
 const w=host.clientWidth,h=host.clientHeight;if(!w||!h||!renderer)return;
 const asp=w/h, hy=(focus?.245:Math.max(.595,.44/asp))/zoom;
 camera.top=hy;camera.bottom=-hy;camera.right=hy*asp;camera.left=-hy*asp;camera.updateProjectionMatrix();
 const y=focus?.838:.498;camera.position.set(2.8*Math.sin(yaw)*Math.cos(pitch),y+2.8*Math.sin(pitch),2.8*Math.cos(yaw)*Math.cos(pitch));camera.lookAt(0,y,0);renderer.setSize(w,h,false);dirty=true;
}
function setMode(next){mode=next;paused=false;if(mixer){mixer.stopAllAction();const c=clips.find(a=>a.name===next);if(c)mixer.clipAction(c).reset().play();}pause.textContent='멈춤';pause.setAttribute('aria-pressed','false');document.querySelectorAll('[data-clip]').forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.clip===next)));dirty=true;}
function boxBounds(obj){obj.updateMatrixWorld(true);return new T.Box3().setFromObject(obj);}
function dispose(group){const gs=new Set(),ms=new Set(),ts=new Set();group.traverse(o=>{if(!o.isMesh)return;gs.add(o.geometry);for(const m of Array.isArray(o.material)?o.material:[o.material]){ms.add(m);for(const t of Object.values(m))if(t?.isTexture)ts.add(t);}});ts.forEach(t=>{t.dispose();t.source?.data?.close?.()});ms.forEach(m=>m.dispose());gs.forEach(g=>g.dispose());}
async function show(buffer,name){
 if(!renderer)return;
 const run=++loadId;status.textContent='모델 불러오는 중… ('+(buffer.byteLength/1e6).toFixed(1)+'MB)';
 const a=new DataView(buffer);if(buffer.byteLength<20||a.getUint32(0,true)!==0x46546c67||a.getUint32(4,true)!==2||a.getUint32(8,true)!==buffer.byteLength)throw Error('유효한 GLB 2.0 파일이 아니거나 다운로드가 덜 끝났어요.');
 const gl=await loader.parseAsync(buffer,'');if(run!==loadId){dispose(gl.scene);return;}
 const b=boxBounds(gl.scene),size=b.getSize(new T.Vector3()),mid=b.getCenter(new T.Vector3());
 if(!Number.isFinite(size.y)||size.y<1e-6)throw Error('모델의 크기를 읽지 못했어요.');
 const group=new T.Group();group.add(gl.scene);group.scale.setScalar(1/size.y);group.position.set(-mid.x/size.y,-b.min.y/size.y,-mid.z/size.y);
 if(stage){mixer?.stopAllAction();scene.remove(stage);dispose(stage);}stage=group;scene.add(stage);clips=gl.animations||[];mixer=clips.length?new T.AnimationMixer(gl.scene):null;
 document.querySelectorAll('[data-clip]').forEach(b=>b.disabled=!clips.some(c=>c.name===b.dataset.clip));pause.disabled=!clips.length;
 setMode('Idle');zoom=1;fitCamera();empty.hidden=true;status.textContent=name+' · '+(buffer.byteLength/1e6).toFixed(2)+'MB · '+(clips.length?clips.length+'개 모션':'정적 모델');
}
function file(f){if(!f)return;status.textContent='파일 읽는 중…';f.arrayBuffer().then(b=>show(b,f.name)).catch(showError);}
document.querySelectorAll('[data-a]').forEach(el=>el.onclick=()=>{yaw=Number(el.dataset.a)*Math.PI/180;pitch=.025;document.querySelectorAll('[data-a]').forEach(b=>b.setAttribute('aria-pressed',String(b===el)));fitCamera();});
document.querySelectorAll('[data-clip]').forEach(el=>el.onclick=()=>setMode(el.dataset.clip));
frame.onclick=()=>{focus=!focus;frame.textContent=focus?'전신 보기':'얼굴 보기';frame.setAttribute('aria-pressed',String(focus));zoom=1;fitCamera();};
pause.onclick=()=>{paused=!paused;pause.textContent=paused?'재생':'멈춤';pause.setAttribute('aria-pressed',String(paused));};
fileInput.onchange=()=>file(fileInput.files[0]);host.ondragover=e=>e.preventDefault();host.ondrop=e=>{e.preventDefault();file(e.dataTransfer.files[0]);};
host.addEventListener('wheel',e=>{e.preventDefault();zoom=Math.max(.55,Math.min(4,zoom*Math.exp(-e.deltaY*.0015)));fitCamera();},{passive:false});
host.onpointerdown=e=>{if(e.button!==0)return;mouse=[e.pointerId,e.clientX,e.clientY];host.setPointerCapture(e.pointerId);host.classList.add('dragging');};
host.onpointermove=e=>{if(!mouse||mouse[0]!==e.pointerId)return;yaw-=(e.clientX-mouse[1])*.007;pitch=Math.max(-1,Math.min(1,pitch+(e.clientY-mouse[2])*.006));mouse=[e.pointerId,e.clientX,e.clientY];document.querySelectorAll('[data-a]').forEach(b=>b.setAttribute('aria-pressed','false'));fitCamera();};
host.onpointerup=host.onpointercancel=()=>{mouse=null;host.classList.remove('dragging');};
new ResizeObserver(fitCamera).observe(host);fitCamera();
function loop(t){const dt=Math.min(.06,(t-last)/1000);last=t;if(renderer){if(mixer&&!paused){mixer.update(dt);dirty=true;}if(dirty){renderer.render(scene,camera);dirty=false;}}requestAnimationFrame(loop);}requestAnimationFrame(loop);
if(renderer){
const raw=document.querySelector('#asset').textContent.trim();
if(raw){requestAnimationFrame(()=>{try{const data=Uint8Array.from(atob(raw),c=>c.charCodeAt(0));show(data.buffer,'엘리아 경량 v5').catch(showError);}catch(e){showError(e);}});}
else status.textContent='GLB 선택 대기 · 원본 파일을 열어 주세요.';
}

})();