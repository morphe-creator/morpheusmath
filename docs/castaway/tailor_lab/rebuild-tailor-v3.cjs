const fs=require('fs'), path=require('path');
const src=path.join(__dirname,'Mope-Island-Tailor-v2.html'),dst=path.join(__dirname,'Mope-Island-Tailor-v3.html'); let x=fs.readFileSync(src,'utf8').replace(/\r\n/g,'\n');
function sub(a,b){if(x.split(a).length!==2)throw Error('Anchor mismatch: '+a.slice(0,110));x=x.replace(a,()=>b);}
sub('3D 툰 아바타 · 두 번째 시안','3D 툰 아바타 · 엘리아 기준 시안');
sub('<button data-preset="0">','<button data-preset="3" class="primary">엘리아 · 기준 모델</button><button data-preset="0">');
sub('바닷가 긴 코트</option>','바닷가 긴 코트</option><option>엘리아의 흰 교복</option>');
sub('걸어보기</button><button id="capture">','걸어보기</button><button id="wave" aria-pressed="false">손인사</button><button id="look" aria-pressed="false">고개 돌리기</button><button id="capture">');
sub("const seeds=[", "const seeds=[");
sub("outfit:2,dye:'#655e93'}];","outfit:2,dye:'#655e93'},\n{name:'엘리아',style:'elia',fringe:0,back:1,eyes:'#3d78bd',hair:'#98b3e4',height:102,face:94,outfit:3,dye:'#edf1fb'}];");
sub("if(typeof d.name==='string')","if(d.style==='elia')x.style='elia';\nif(typeof d.name==='string')");
sub("['outfit',0,2]","['outfit',0,3]");
sub("let d={...seeds[0]};","let d={...seeds[3]};");
sub("let capeSurface=null, hairTipGroups=[];","let capeSurface=null, hairTipGroups=[], ribbonSurfaces=[];");
sub("capeSurface=null; hairTipGroups=[];","capeSurface=null; hairTipGroups=[]; ribbonSurfaces=[];");
sub("const skin=toon('#edb696'), ears=toon('#d99080'), hair=toon(d.hair), glow=toon(shade(d.hair,1.7)), root=toon(shade(d.hair,.56)), iris=flat(d.eyes);","const elia=d.style==='elia', uniform=d.outfit===3; const coolInk=flat('#52546c');\n const skin=toon(elia?'#f7c8af':'#edb696'), ears=toon(elia?'#eda799':'#d99080'), hair=toon(d.hair), glow=toon(shade(d.hair,1.32)), root=toon(shade(d.hair,elia?.75:.56)), iris=flat(d.eyes);");
sub("const chest=g(model,0,1.58,0);\n carve(chest,skin,.8,1.19,.178,.149,.135,.13,0,false);",[
"const chest=g(model,0,1.58,0);",
" const sleeve=uniform?toon('#e1e8fb'):cream, piping=uniform?toon('#97b5dc'):gold;",
" const neckShade=toon(elia?'#dca4a2':'#ba8577');",
" ring(chest,skin,[[.73,.257,.145,-.018],[.81,.213,.153,-.011],[.878,.148,.132,-.022],[1.012,.113,.108,-.018],[1.155,.137,.128,-.008],[1.24,.154,.131,.004]],false);",
" if(uniform){",
"  ring(chest,cloth,[[.13,.26,.20],[.28,.265,.196],[.43,.28,.218],[.61,.336,.228],[.74,.359,.220],[.82,.266,.174],[.88,.153,.136]],true);",
"  const collar=toon('#f8fbff');",
"  for(const s of [-1,1]){const flap=g(chest,0,0,.020);",
"   const pos=[0,.855,.143,s*.136,.923,.129,s*.252,.804,.179,s*.144,.743,.204,s*.065,.783,.219];",
"   const geo=new T.BufferGeometry();geo.setAttribute('position',new T.Float32BufferAttribute(pos,3));geo.setIndex(s<0?[0,2,1,0,3,2,0,4,3]:[0,1,2,0,2,3,0,3,4]);",
"   const cm=collar.clone();cm.side=T.DoubleSide;mesh(flap,geo,cm);",
"   swept(flap,piping,[[s*.014,.849,.155],[s*.069,.781,.220],[s*.139,.743,.207],[s*.235,.792,.19]],.006);",
"  }",
"  swept(chest,neckShade,[[-.125,.923,.102],[0,.862,.145],[.125,.923,.102]],.014);",
"  for(let j=0;j<4;j++)blob(chest,piping,0,.721-j*.093,.235,.014,.017,.012);",
"  ring(chest,cloth,[[ -.809,.651,.453],[ -.74,.635,.445],[ -.51,.548,.389],[ -.31,.458,.338],[ -.11,.395,.269],[ .09,.298,.219],[ .21,.266,.197]],true,64);",
"  for(let i=0;i<15;i++){let az=i/15*Math.PI*2;const q=[[-.75,.634,.447],[-.52,.554,.394],[-.33,.469,.345],[-.09,.387,.267],[.13,.279,.207]].map(([y,p,z])=>[Math.sin(az)*p,y,Math.cos(az)*z]);swept(chest,i%3?clothDark:clothLite,q,i%3?.004:.007);}",
"  carve(chest,piping,.158,.257,.29,.28,.217,.214,0,true);",
"  for(const s of [-1,1]){const knot=blob(chest,piping,s*.073,.211,-.232,.103,.049,.042,true);knot.rotation.z=s*.31;}",
"  for(let j=0;j<2;j++){const points=[];let ids=[];for(let k=0;k<=18;k++){points.push(0,0,0,0,0,0);if(k<18)ids.push(k*2,k*2+2,k*2+1,k*2+1,k*2+2,k*2+3);}",
"   const geo=new T.BufferGeometry();geo.setAttribute('position',new T.Float32BufferAttribute(points,3));geo.setIndex(ids);geo.computeVertexNormals();const m=piping.clone();m.side=T.DoubleSide;const ob=mesh(chest,geo,m);ob.frustumCulled=false;ribbonSurfaces.push({geo,j});",
"  }",
" } else {"
].join('\n'));
sub(" rig=[];\n for(const s"," }\n rig=[];\n for(const s");
sub("carve(hip,clothDark,-.765,-.01,.101,.146,.108,.131,0,true);","carve(hip,uniform?linen:clothDark,-.765,-.01,.101,.146,.108,.131,0,true);");
sub("carve(shin,boot,-.675,-.02,.105,.139,.125,.145,0,true);","carve(shin,uniform?linen:boot,-.675,-.02,.105,.139,.125,.145,0,true);");
sub("carve(shin,leather,-.20,-.105,.135,.145,.15,.149,0);\n  for(let j=0;j<3;j++)","if(!uniform)carve(shin,leather,-.20,-.105,.135,.145,.15,.149,0);\n  for(let j=0;!uniform&&j<3;j++)");
sub("carve(arm,d.outfit===1?linen:cloth,-.38,.08,.090,.131,.099,.133,0,true);","ring(arm,uniform?sleeve:(d.outfit===1?linen:cloth),[[-.403,.086,.093],[-.32,.093,.100],[-.197,.115,.111],[-.04,.13,.129],[.072,.121,.119],[.103,.051,.057]],true);");
sub("carve(fore,cream,-.41,.015,.079,.091,.075,.09,0,true);\n  carve(fore,leather,-.34,-.235,.099,.097,.092,.09,0,true);\n  blob(fore,skin,0,-.445,.014,.079,.125,.064,true);blob(fore,skin,-s*.054,-.410,.045,.04,.075,.045);\n  rig.push({hip,shin,arm,fore,s,shoe});",[
"ring(fore,sleeve,[[-.394,.061,.066],[-.319,.068,.07],[-.188,.091,.084],[-.043,.096,.093],[.019,.089,.084]],true);",
"  carve(fore,uniform?piping:leather,-.381,-.326,.076,.078,.075,.077,0,true);",
"  const hand=g(fore,0,-.375,.012);",
"  const fingers=[];",
"  blob(hand,skin,0,-.060,0,.073,.085,.043,true);",
"  for(let f=0;f<4;f++){const span=[.101,.127,.122,.092][f];const px=s*(-.051+.034*f);",
"   const joint=g(hand,px,-.107,-.005);joint.rotation.z=s*(-.14+f*.095);",
"   blob(joint,skin,0,-span*.27,0,.017,span*.40,.021);",
"   const tip=g(joint,0,-span*.53,.004);blob(tip,skin,0,-span*.23,.005,.015,span*.32,.019);fingers.push({joint,tip});",
"  }",
"  const thumb=g(hand,-s*.057,-.053,.016);thumb.rotation.z=-s*.61;blob(thumb,skin,0,-.03,.004,.023,.050,.026);",
"  rig.push({hip,shin,arm,fore,s,shoe,hand,fingers,thumb});"
].join('\n'));
sub("const head=g(chest,0,1.09,.01);head.scale.x=d.face/100; faceGroup=head;","const head=g(chest,0,elia?1.185:1.13,.011);head.scale.x=d.face/100; if(elia)head.scale.y=.97; faceGroup=head;");
sub("[-.275,.157,.180,.057],[-.20,.282,.254,.013]","[-.275,elia?.138:.157,.180,.057],[-.20,elia?.251:.282,.254,.013]");
sub("const lash=flat('#322530'),pink=flat('#d99083'),pupil=flat('#243246'),lip=flat('#f5c3bd');","const lash=elia?coolInk:flat('#322530'),pink=flat(elia?'#e6a2aa':'#d99083'),pupil=flat('#28486a'),lip=flat('#f5c3bd');");
sub("if(s===-1)blob(head,gold,u,-.111,.066,.026,.042,.025,true);","if(s===-1&&!elia)blob(head,gold,u,-.111,.066,.026,.042,.025,true);");
sub("const length=[.57,1.13,.87][d.back];","const length=[.57,elia?1.43:1.13,.87][d.back];");
sub("for(const s of [-1,1]){\n  const part=g(head,s*.29,.37,.16)","for(const s of [-1,1]){\n  const part=g(head,s*.29,.37,.16)");
sub("const fw=d.fringe===0?","const fw=d.fringe===0&&elia?[\n [[-.02,.589,.158],[-.109,.58,.295],[-.21,.428,.37],[-.274,.265,.378],[-.301,.211,.281]],\n [[.026,.596,.151],[.099,.595,.309],[.183,.498,.341],[.257,.306,.359],[.327,.182,.260]],\n [[-.131,.588,.112],[-.28,.49,.277],[-.354,.328,.301],[-.395,.126,.232],[-.447,-.071,.094]],\n [[.12,.586,.143],[.262,.512,.25],[.34,.36,.283],[.373,.168,.223],[.443,-.041,.115]]\n ]:d.fringe===0?");
sub("fw.forEach((q,i)=>lock(head,hair,null,q,.115+(i%2)*.019,.073));","fw.forEach((q,i)=>lock(head,hair,null,q,(elia?.111:.115)+(i%2)*.019,elia?.064:.073));");
sub("if(d.fringe===0){lock(head,root", "if(d.fringe===0&&!elia){lock(head,root");
sub("let yaw=.09,yy=.09,view='face',walk=false,drag=null;","let yaw=.09,yy=.09,view='face',walk=false,wave=false,look=false,drag=null;");
sub("if(walk&&view==='face')setView('body');};","if(walk&&view==='face')setView('body');if(walk){wave=false;$('#wave').setAttribute('aria-pressed',false);}};\n$('#wave').onclick=()=>{wave=!wave;$('#wave').setAttribute('aria-pressed',wave);if(wave){walk=false;$('#walk').setAttribute('aria-pressed',false);setView('greet');yaw=.16;}};\n$('#look').onclick=()=>{look=!look;$('#look').setAttribute('aria-pressed',look);if(look)setView('face');};");
sub("x==='body'?'STUDIO / FULL BODY':'FIELD / GAME SCALE'","x==='body'?'STUDIO / FULL BODY':x==='greet'?'STUDIO / GESTURE':'FIELD / GAME SCALE'");
sub("view==='face'?2.88*h:view==='body'?1.78*h:1.58*h","view==='face'?2.98*h:view==='body'?1.85*h:view==='greet'?2.78*h:1.64*h");
sub("view==='face'?3.02*fit:view==='body'?7.65*fit:11.8*fit","view==='face'?3.10*fit:view==='body'?7.84*fit:view==='greet'?4.45*fit:11.8*fit");
sub(" a.arm.rotation.x=-stride*.34;a.fore.rotation.x=-.09-swing*.28;"," const greeting=wave&&a.s===1;\n  a.arm.rotation.x=greeting?-.20:-stride*.34;a.arm.rotation.z=greeting?2.20+a.s*.06*Math.sin(t*6):a.s*.20;\n  a.fore.rotation.x=greeting?-.44:-.09-swing*.28;a.fore.rotation.z=greeting?.52:0;\n  a.hand.rotation.z=greeting?Math.sin(t*8)*.26:0;a.hand.rotation.y=greeting?-.40:0;\n  for(let i=0;i<a.fingers.length;i++){const f=a.fingers[i];f.joint.rotation.x=greeting?.06:.24+i*.04;f.tip.rotation.x=greeting?.08:.36+i*.041;}\n  a.thumb.rotation.z=-a.s*(greeting?.83:.61);");
sub(" model.updateMatrixWorld(true);"," faceGroup.rotation.y=look?Math.sin(t*1.7)*.38:walk?Math.sin(phase*.5)*.038:0;\n faceGroup.rotation.z=look?Math.sin(t*1.2)*.055:0;\n model.updateMatrixWorld(true);");
sub(" shad.position.x=model.position.x; r.render(scene,cam);",[
" for(const {geo,j} of ribbonSurfaces){const a=geo.attributes.position, sway=walk?1:.52;",
"  for(let k=0;k<=18;k++){const u=k/18;const midx=.019+(j===0?.78:.62)*u+Math.sin(u*5-t*2.45+j)*.125*u*sway;",
"   const midy=.216-u*(j===0?.22:.431)+(.12*Math.sin(5.7*u-t*2.5+j)+.035)*u*sway;",
"   const z=-.263-u*(j===0?.61:.85)+.053*Math.sin(t*2.3-u*6)*u;",
"   const width=(.057+.030*Math.sin(Math.PI*u))*(1-.62*u**3);",
"   a.setXYZ(k*2,midx,midy-width,z+.018*Math.sin(5*u+j));a.setXYZ(k*2+1,midx,midy+width,z-.018*Math.sin(5*u+j));",
"  } a.needsUpdate=true;geo.computeVertexNormals();",
" }",
" shad.position.x=model.position.x; r.render(scene,cam);"
].join('\n'));
const app=x.slice(x.lastIndexOf('<script>')+8,x.lastIndexOf('</script>'));new (require('vm').Script)(app);fs.writeFileSync(dst,x,'utf8');console.log(dst,fs.statSync(dst).size);
