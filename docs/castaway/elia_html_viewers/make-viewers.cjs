
const fs=require('fs'),p=require('path'),vm=require('vm'),crypto=require('crypto');
const d=p.join(process.env.USERPROFILE,'OneDrive','바탕 화면'), src=fs.readFileSync(p.join(d,'colorburst_3d_prototype.html'),'utf8');
let script=src.split('<script type="module" crossorigin>')[1].split('</script>')[0];const cut=script.indexOf('try{f3()}catch(e){d3(e)}');if(cut<800000)throw Error('Unexpected loader bundle');
let rt=script.slice(0,cut).replace(/data:[a-z0-9+./-]+;base64,[A-Za-z0-9+/=]{200,}/gi,'data:,');
if(rt.length>1500000||!rt.includes('var Jf=')||!rt.includes('var __=class'))throw Error('Unexpected viewer library');
rt+='\nwindow.eliaViewerRuntime={T:Jf,L:__};';
const base=p.join(__dirname,'..','elia_glb_review_v5','Elia_Light_v5.glb'), light=fs.readFileSync(base);
const tpl=fs.readFileSync(p.join(__dirname,'template.html'),'utf8'), app=fs.readFileSync(p.join(__dirname,'viewer.mjs'),'utf8');
const license=fs.readFileSync(p.join(__dirname,'..','tailor_lab','three.LICENSE.txt'),'utf8');
new vm.Script(rt+'\n'+app);
for(const [file,title,hint,txt,glb] of [
 ['Elia_Tripo_Original_Viewer.html','엘리아 · Tripo 원본','원본 GLB를 직접 열어 보는 비교용 뷰어예요. 파일을 불러오는 데 시간이 걸릴 수 있어요.','GLB 열기를 눌러 다운로드 폴더의 anime girl 3d model.glb를 선택하세요.',null],
 ['Elia_Light_v5_Viewer.html','엘리아 · 경량 v5','경량 모델이 포함되어 있어요. 걷기와 달리기에서 머리와 리본의 움직임을 확인해보세요.','경량 모델을 불러오는 중이에요.',light],
]){
 const strs={TITLE:title,HINT:hint,PLACEHOLDER:txt,GLB:glb?glb.toString('base64'):'',RUNTIME:'/* Three.js / GLTFLoader · MIT\n'+license+'\n*/\n'+rt,VIEW:app};
 const out=tpl.replace(/__(TITLE|HINT|PLACEHOLDER|GLB|RUNTIME|VIEW)__/g,(_,k)=>strs[k]);
 if(glb&&!Buffer.from(out.match(/type="application\/octet-stream">([^<]*)</)[1],'base64').equals(light))throw Error('Embedded asset differs');
 if(!glb&&!out.includes('type="application/octet-stream"></script>'))throw Error('Original asset was inadvertently embedded');
 const where=p.join(__dirname,file);fs.writeFileSync(where,out,{flag:'wx'});console.log(file,fs.statSync(where).size);
}