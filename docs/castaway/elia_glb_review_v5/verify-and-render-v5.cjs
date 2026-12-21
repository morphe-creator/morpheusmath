
const fs=require('fs'),p=require('path'),vm=require('vm'),z=require('zlib');
const d=p.join(process.env.USERPROFILE,'OneDrive','바탕 화면');
const html=fs.readFileSync(p.join(d,'colorburst_3d_prototype.html'),'utf8');
let s=html.split('<script type="module" crossorigin>')[1].split('</script>')[0];
s=s.slice(0,s.indexOf('try{f3()}catch(e){d3(e)}'))+'\nglobalThis.rv={T:Jf,L:__};';
const c={console,process,ArrayBuffer,DataView,Uint8Array,Uint16Array,Uint32Array,Int8Array,Int16Array,Int32Array,Float32Array,Float64Array,AbortController,AbortSignal,DOMException,atob,btoa,Event,EventTarget,structuredClone,queueMicrotask,Uint8ClampedArray,TextDecoder,TextEncoder,URL,Blob,Response,Request,Headers,fetch,performance,setTimeout,clearTimeout,navigator:{userAgent:'Node'},document:{createElement:()=>({relList:{supports:()=>true}}),querySelectorAll:()=>[]}};
c.window=c;c.self=c;vm.createContext(c);vm.runInContext(s,c);
const {T,L}=c.rv;
function sections(b){let n=b.readUInt32LE(12);return {j:JSON.parse(b.subarray(20,20+n)),bin:b.subarray(28+n)};}
function texless(raw){
 const {j,bin}=sections(raw);j.materials=j.materials.map(m=>({name:m.name,doubleSided:true}));delete j.images;delete j.samplers;delete j.textures;delete j.extensionsRequired; delete j.extensionsUsed;
 const str=Buffer.from(JSON.stringify(j),'utf8'), a=Buffer.concat([str,Buffer.alloc((4-str.length%4)%4,32)]), hd=Buffer.alloc(20), bh=Buffer.alloc(8); hd.write('glTF'); hd.writeUInt32LE(2,4);hd.writeUInt32LE(28+a.length+bin.length,8);hd.writeUInt32LE(a.length,12);hd.writeUInt32LE(0x4e4f534a,16);bh.writeUInt32LE(bin.length);bh.writeUInt32LE(0x004e4942,4);return Buffer.concat([hd,a,bh,bin]);
}
const asArray=b=>b.buffer.slice(b.byteOffset,b.byteOffset+b.byteLength);
const hi=p.join(process.env.USERPROFILE,'Downloads','anime girl 3d model.glb');
const base=p.join(d,'bluehair_6head_peria_v1_web.glb'), after=p.join(__dirname,'Elia_Light_v5.glb');
const width=265,height=355, totalW=width*3,totalH=height*2,png=Buffer.alloc((totalW*3+1)*totalH);
const crcTable=Array.from({length:256},(_,n)=>{let c=n;for(let i=0;i<8;i++)c=c&1?0xedb88320^(c>>>1):c>>>1;return c>>>0;});
function pngChunk(type,b){const l=Buffer.alloc(4);l.writeUInt32BE(b.length);const t=Buffer.from(type), c=Buffer.alloc(4);let v=0xffffffff;for(const q of [t,b])for(const a of q)v=crcTable[(v^a)&255]^(v>>>8);c.writeUInt32BE((v^0xffffffff)>>>0);return Buffer.concat([l,t,b,c]);}
function writePng(out){const hd=Buffer.alloc(13);hd.writeUInt32BE(totalW);hd.writeUInt32BE(totalH,4);hd[8]=8;hd[9]=2;fs.writeFileSync(out,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),pngChunk('IHDR',hd),pngChunk('IDAT',z.deflateSync(png)),pngChunk('IEND',Buffer.alloc(0))]));}
function capture(gl){
 gl.scene.updateMatrixWorld(true);gl.scene.traverse(o=>{if(o.skeleton)o.skeleton.update();});
 const box=new T.Box3(),meshes=[];const pt=new T.Vector3();
 gl.scene.traverse(o=>{if(!o.isMesh)return;const pos=o.geometry.attributes.position,n=pos.count,xyz=new Float32Array(n*3);for(let x=0;x<n;x++){o.getVertexPosition(x,pt);pt.applyMatrix4(o.matrixWorld);box.expandByPoint(pt);xyz[x*3]=pt.x;xyz[x*3+1]=pt.y;xyz[x*3+2]=pt.z;}
 const mat=o.material?.name||'', hair=/Hair/.test(mat), ribbon=/Ribbon|Sash/.test(mat), shoe=/Shoes/.test(mat), face=/Face_SKIN|Body_SKIN/.test(mat), iris=/Iris|Eyeline/.test(mat), dark=/Mouth|Brow/.test(mat);
 const color=hair?[150,169,221]:ribbon?[105,149,217]:shoe?[108,86,73]:face?[237,207,196]:iris?[74,104,156]:dark?[130,96,113]:[216,223,235];
 meshes.push({xyz,idx:o.geometry.index?.array||null,color,name:o.name});});return {box,meshes};
}
function render(model,ang,col,row){
 const cx=(model.box.min.x+model.box.max.x)/2, cz=(model.box.max.z+model.box.min.z)/2, k=(height-31)/(model.box.max.y-model.box.min.y);
 const si=Math.sin(ang),co=Math.cos(ang), zbuf=new Float32Array(width*height).fill(-Infinity), rgb=new Uint8Array(width*height*3);for(let i=0;i<width*height;i++){rgb[i*3]=34;rgb[i*3+1]=49;rgb[i*3+2]=69;}
 for(const {xyz,idx,color} of model.meshes){
 const scr=new Float32Array(xyz.length);for(let i=0;i<xyz.length;i+=3){let x=xyz[i]-cx,z=xyz[i+2]-cz;scr[i]=width*.5+(co*x-si*z)*k;scr[i+1]=height-15-(xyz[i+1]-model.box.min.y)*k;scr[i+2]=si*x+co*z;}
 const ic=idx?.length??xyz.length/3;
 for(let i=0;i+2<ic;i+=3){
 const a=(idx?idx[i]:i)*3,b=(idx?idx[i+1]:i+1)*3,c=(idx?idx[i+2]:i+2)*3,x0=scr[a],y0=scr[a+1],x1=scr[b],y1=scr[b+1],x2=scr[c],y2=scr[c+1];
 const lx=Math.max(0,Math.ceil(Math.min(x0,x1,x2)-.5)),rx=Math.min(width-1,Math.floor(Math.max(x0,x1,x2)-.5));if(lx>rx)continue;
 const ly=Math.max(0,Math.ceil(Math.min(y0,y1,y2)-.5)),ry=Math.min(height-1,Math.floor(Math.max(y0,y1,y2)-.5));if(ly>ry)continue;
 const det=(y1-y2)*(x0-x2)+(x2-x1)*(y0-y2);if(Math.abs(det)<1e-10)continue;
 let light=-1;
 for(let y=ly;y<=ry;y++)for(let x=lx;x<=rx;x++){
 const aa=((y1-y2)*(x+.5-x2)+(x2-x1)*(y+.5-y2))/det,bb=((y2-y0)*(x+.5-x2)+(x0-x2)*(y+.5-y2))/det,cc=1-aa-bb;
 if(aa<0||bb<0||cc<0)continue;
 const z=aa*scr[a+2]+bb*scr[b+2]+cc*scr[c+2], ix=y*width+x;if(z<=zbuf[ix])continue;zbuf[ix]=z;
 if(light<0){const u0=scr[b]-scr[a],u1=-(scr[b+1]-scr[a+1]),u2=(scr[b+2]-scr[a+2])*k,v0=scr[c]-scr[a],v1=-(scr[c+1]-scr[a+1]),v2=(scr[c+2]-scr[a+2])*k;
 const nx=u1*v2-u2*v1,ny=u2*v0-u0*v2,nz=u0*v1-u1*v0,N=Math.hypot(nx,ny,nz)||1; const dot=(nx*(-.35)+ny*.64+nz*.68)*(nz<0?-1:1)/N;light=.66+.34*Math.max(0,dot);}
 for(let ch=0;ch<3;ch++)rgb[ix*3+ch]=color[ch]*light;
 }
 }
 }
 for(let y=0;y<height;y++)rgb.copy?rgb.copy(png,(y+row*height)*(totalW*3+1)+1+col*width*3,y*width*3,(y+1)*width*3):png.set(rgb.subarray(y*width*3,(y+1)*width*3),(y+row*height)*(totalW*3+1)+1+col*width*3);
}
(async()=>{
 const low=await new L().parseAsync(asArray(texless(fs.readFileSync(after))),''), before=await new L().parseAsync(asArray(texless(fs.readFileSync(base))),'');
 const bm=capture(before), am=capture(low);if(am.meshes.length!==bm.meshes.length)throw Error('mesh count');
 for(let i=0;i<am.meshes.length;i++){const x=am.meshes[i].xyz,y=bm.meshes[i].xyz;if(x.length!==y.length||x.some((v,k)=>Math.abs(v-y[k])>1e-6))throw Error('Bind stance changed');}
 const moving=low.scene.getObjectByName('CB_Coat_RibbonL');if(!moving)throw Error('Ribbon bone');
 const key0=moving.quaternion.clone(); const a=new T.AnimationMixer(low.scene);
 for(const n of ['Walk','Run']){
 const clip=low.animations.find(x=>x.name===n);a.stopAllAction();a.setTime(0);a.clipAction(clip).reset().play();a.update(.18);low.scene.updateMatrixWorld(true);const angle=key0.angleTo(moving.quaternion);if(angle<.01)throw Error('Ribbon rotation missing '+n); console.log(n+' sampled ribbon angle '+angle.toFixed(3)+' rad');}
 a.stopAllAction();a.setTime(0);a.clipAction(low.animations.find(x=>x.name==="Idle")).reset().play();a.update(.32);const idleModel=capture(low); const raw=fs.readFileSync(hi),{j,bin}=sections(raw), q=j.meshes[0].primitives[0], A=j.accessors[q.attributes.POSITION], B=j.accessors[q.indices], V=j.bufferViews[A.bufferView], I=j.bufferViews[B.bufferView];
 const xyz=new Float32Array(bin.buffer,bin.byteOffset+(V.byteOffset||0)+(A.byteOffset||0),3*A.count), idx=new Uint32Array(bin.buffer,bin.byteOffset+(I.byteOffset||0)+(B.byteOffset||0),B.count);
 const hm={box:{min:{x:A.min[0], y:A.min[1], z:A.min[2]},max:{x:A.max[0],y:A.max[1],z:A.max[2]}},meshes:[{xyz,idx,color:[203,213,231]}]};
 for(let i=0;i<3;i++){const ang=[0,Math.PI/4,Math.PI/2][i];render(hm,ang,i,0);render(idleModel,ang,i,1);}
 writePng(p.join(__dirname,'Elia_3D_Angle_Comparison.png'));console.log('Rendered 6 actual mesh views; bind positions match.');
})().catch(e=>{console.error(e);process.exitCode=1});
