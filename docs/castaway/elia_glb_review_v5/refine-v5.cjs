
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm'),http=require('http');
const here=__dirname, home=process.env.USERPROFILE, desktop=path.join(home,'OneDrive','바탕 화면');
const base=path.join(desktop,'bluehair_6head_peria_v1_web.glb');
const hi=path.join(home,'Downloads','anime girl 3d model.glb');
const old=fs.readFileSync(base);
const off=20+old.readUInt32LE(12), g=JSON.parse(old.subarray(20,off));
const bin=old.subarray(off+8,off+8+g.buffers[0].byteLength);
let pending=[],offset=bin.length;
function acc(a,type,min,max){
 const w=type==='SCALAR'?1:4;
 if(offset%4){const pad=Buffer.alloc(4-offset%4);pending.push(pad);offset+=pad.length;}
 const bytes=Buffer.alloc(a.length*4);a.forEach((x,i)=>bytes.writeFloatLE(x,4*i));
 const view=g.bufferViews.push({buffer:0,byteOffset:offset,byteLength:bytes.length})-1;offset+=bytes.length;pending.push(bytes);
 return g.accessors.push({bufferView:view,componentType:5126,count:a.length/w,type,...(min?{min,max}:{})})-1;
}
function mul(a,b){return [a[3]*b[0]+a[0]*b[3]+a[1]*b[2]-a[2]*b[1],a[3]*b[1]-a[0]*b[2]+a[1]*b[3]+a[2]*b[0],a[3]*b[2]+a[0]*b[1]-a[1]*b[0]+a[2]*b[3],a[3]*b[3]-a[0]*b[0]-a[1]*b[1]-a[2]*b[2]];}
function qx(t){return [Math.sin(t/2),0,0,Math.cos(t/2)];}
function qz(t){return [0,0,Math.sin(t/2),Math.cos(t/2)];}
const ribbons=g.nodes.map((n,i)=>({n,i})).filter(x=>/^CB_Coat_Ribbon[LR]$/.test(x.n.name||''));
if(ribbons.length!==2)throw Error('Ribbon joints missing');
const hair=g.nodes.map((n,i)=>({n,i})).filter(x=>/^HairJoint-/.test(x.n.name||'')&&x.n.children?.some(k=>/^HairJoint-/.test(g.nodes[k].name||'')));
const clipAudit=[];
for(const a of g.animations.filter(x=>['Walk','Run'].includes(x.name))){
 const dur=Math.max(...a.samplers.map(s=>g.accessors[s.input].max[0]));
 const frames=25, ts=Array.from({length:frames},(_,i)=>i*dur/(frames-1)),input=acc(ts,'SCALAR',[0],[dur]);
 const run=a.name==='Run', before=a.channels.length, touched=[];
 function add(x,lift,flutter,sway,lag){
  if(a.channels.some(c=>c.target.node===x.i&&c.target.path==='rotation'))return;
  const b=x.n.rotation||[0,0,0,1];
  const qs=ts.flatMap((_,i)=>{const p=(i%(frames-1))*2*Math.PI/(frames-1)-lag; const q=mul(b,mul(qx(lift+Math.sin(p)*flutter),qz(Math.cos(p)*sway)));const n=Math.hypot(...q);return q.map(v=>v/n);});
  const sampler=a.samplers.push({input,output:acc(qs,'VEC4'),interpolation:'LINEAR'})-1;
  a.channels.push({sampler,target:{node:x.i,path:'rotation'}});touched.push(x.n.name);
 }
 ribbons.forEach((x,i)=>add(x,run?.27:.09,run?.11:.045,(i===0?1:-1)*(run?.075:.042),i*.55));
 hair.forEach((x,i)=>add(x,run?.018:.007,run?.030:.012,(i%2?1:-1)*(run?.018:.008),.25+(i%5)*.17));
 clipAudit.push({clip:a.name,dur,before,after:a.channels.length,ribbons:touched.filter(n=>/Ribbon/.test(n)).length,hair:touched.filter(n=>/HairJoint/.test(n)).length});
}
if(clipAudit.length!==2||clipAudit.some(v=>v.ribbons!==2||v.hair===0))throw Error('Invalid motion coverage');
g.asset.extras={...g.asset.extras,eliaRevision:'v5: independent hair/ribbon loop rotations added to Walk and Run; original rig and mesh preserved'};
const body=Buffer.concat([bin,...pending]);g.buffers[0].byteLength=body.length;
const data=Buffer.from(JSON.stringify(g),'utf8'),j=Buffer.concat([data,Buffer.alloc((4-data.length%4)%4,32)]),bb=Buffer.concat([body,Buffer.alloc((4-body.length%4)%4)]);
const h=Buffer.alloc(20),bh=Buffer.alloc(8);h.write('glTF');h.writeUInt32LE(2,4);h.writeUInt32LE(28+j.length+bb.length,8);h.writeUInt32LE(j.length,12);h.writeUInt32LE(0x4e4f534a,16);bh.writeUInt32LE(bb.length);bh.writeUInt32LE(0x004e4942,4);
const out=path.join(here,'Elia_Light_v5.glb'), o=Buffer.concat([h,j,bh,bb]);fs.writeFileSync(out,o,{flag:'wx'});
const check=JSON.parse(o.subarray(20,20+j.length));if(check.animations.length!==13||!body.subarray(0,bin.length).equals(bin)||o.readUInt32LE(8)!==o.length)throw Error('Verification failed');
console.log(JSON.stringify({out,size:o.length,meshCount:check.meshes.length,clipAudit}));
