const fs=require('fs'),p=require('path'),vm=require('vm');
let s=fs.readFileSync(p.join(__dirname,'Mope-Elia-Angle-Review.html'),'utf8').replace(/\r\n/g,'\n');
function sub(a,b){if(s.split(a).length!==2)throw Error('not unique '+a.slice(0,125));s=s.replace(a,()=>b);}
sub('3D 툰 아바타 · 엘리아 기준 시안','3D 툰 아바타 · 실루엣 보정');
sub('<button id="split">나란히</button>','<button id="shape-compare" aria-pressed="false">이전 체형 보기</button><button id="split">나란히</button>');
sub('function build(){','let oldShape=false;\nfunction build(){');
sub("const elia=d.style==='elia', uniform=d.outfit===3;","const elia=d.style==='elia', uniform=d.outfit===3, tuned=elia&&!oldShape; const fitDress=tuned&&uniform;");
sub("const chest=g(model,0,1.58,0);","const chest=g(model,0,tuned?1.80:1.58,0);");
sub("[[.73,.257,.145,-.018],[.81,.213,.153,-.011],[.878,.148,.132,-.022],[1.012,.113,.108,-.018],[1.155,.137,.128,-.008],[1.24,.154,.131,.004]]","(tuned?[[.71,.199,.127,-.016],[.82,.176,.131,-.011],[.918,.128,.119,-.015],[1.041,.101,.101,-.014],[1.161,.120,.117,-.005],[1.233,.14,.124,.009]]:[[.73,.257,.145,-.018],[.81,.213,.153,-.011],[.878,.148,.132,-.022],[1.012,.113,.108,-.018],[1.155,.137,.128,-.008],[1.24,.154,.131,.004]])");
sub("[[.13,.26,.20],[.28,.265,.196],[.43,.28,.218],[.61,.336,.228],[.74,.359,.220],[.82,.266,.174],[.88,.153,.136]]","(fitDress?[[.17,.214,.172],[.30,.224,.184],[.445,.243,.198],[.61,.277,.209],[.745,.295,.197],[.825,.220,.164],[.885,.147,.129]]:[[.13,.26,.20],[.28,.265,.196],[.43,.28,.218],[.61,.336,.228],[.74,.359,.220],[.82,.266,.174],[.88,.153,.136]])");
sub("const flap=g(chest,0,0,.020);","const flap=g(chest,0,0,fitDress?.012:.020);if(fitDress)flap.scale.x=.83;");
sub("  ring(chest,cloth,[[ -.809,.651,.453],[ -.74,.635,.445],[ -.51,.548,.389],[ -.31,.458,.338],[ -.11,.395,.269],[ .09,.298,.219],[ .21,.266,.197]],true,64);",
"  const skirt=ring(chest,cloth,[[ -.809,.651,.453],[ -.74,.635,.445],[ -.51,.548,.389],[ -.31,.458,.338],[ -.11,.395,.269],[ .09,.298,.219],[ .21,.266,.197]],true,64); if(fitDress){skirt.scale.set(.90,1.225,.89);skirt.position.y=-.041;}");
sub("swept(chest,i%3?pleat:clothLite,q,i%3?.004:.007);","if(fitDress){for(const v of q){v[0]*=.90;v[1]=v[1]*1.225-.041;v[2]*=.89;}} swept(chest,i%3?pleat:clothLite,q,i%3?.004:.007);");
sub("carve(chest,piping,.158,.257,.29,.28,.217,.214,0,true);","carve(chest,piping,.158,.257,fitDress?.231:.29,fitDress?.227:.28,fitDress?.190:.217,fitDress?.191:.214,0,true);");
sub("s*.073,.211,-.232","s*.073,.211,fitDress?-.199:-.232");
sub("const hip=g(model,s*.158,1.63,0);","const hip=g(model,s*(tuned?.11:.158),tuned?1.66:1.63,0);if(tuned)hip.scale.set(.83,1.015,.90);");
sub("carve(shin,uniform?toon('#b9c5da'):boot,-.675,-.02,.105,.139,.125,.145,0,true);",
"if(fitDress){const sock=toon('#e0dce8');ring(shin,sock,[[-.792,.061,.072],[-.68,.067,.076],[-.49,.083,.106],[-.325,.107,.116],[-.17,.112,.112],[-.024,.095,.102],[.035,.092,.098]],true);}else carve(shin,uniform?toon('#b9c5da'):boot,-.675,-.02,.105,.139,.125,.145,0,true);");
sub("blob(shin,boot,0,-.775,.102,.129,.143,.23,true);const shoe=blob(shin,sole,0,-.85,.114,.137,.061,.236,true);","const upper=blob(shin,fitDress?toon('#8b6356'):boot,0,fitDress?-.794:-.775,.102,.129,fitDress?.094:.143,.23,true);const shoe=blob(shin,sole,0,-.85,.114,.137,.061,.236,true);if(fitDress){shoe.scale.set(.82,.51,.925);upper.scale.x=.87;for(let l=0;l<3;l++)swept(shin,linen,[[-.043,-.744-l*.010,.199+l*.026],[0,-.741-l*.010,.201+l*.026],[.041,-.741-l*.012,.199+l*.026]],.006);}");
sub("const arm=g(chest,s*.39,.74,0);arm.rotation.z=s*.20;","const arm=g(chest,s*(tuned?.300:.39),tuned?.729:.74,tuned?-.003:0);arm.rotation.z=s*(tuned?.10:.20);if(tuned)arm.scale.set(.81,1.105,.86);");
sub("[[-.403,.086,.093],[-.32,.093,.100],[-.197,.115,.111],[-.04,.13,.129],[.072,.121,.119],[.103,.051,.057]]","(tuned?[[-.404,.087,.088],[-.32,.094,.104],[-.17,.114,.112],[-.047,.121,.118],[.033,.113,.11],[.088,.064,.061],[.096,.002,.002]]:[[-.403,.086,.093],[-.32,.093,.100],[-.197,.115,.111],[-.04,.13,.129],[.072,.121,.119],[.103,.051,.057]])");
sub("const fore=g(arm,0,-.37,0);","const fore=g(arm,tuned?-s*.009:0,tuned?-.397:-.37,tuned?.011:0);");
sub("[[-.394,.061,.066],[-.319,.068,.07],[-.188,.091,.084],[-.043,.096,.093],[.019,.089,.084]]","(tuned?[[-.394,.060,.064],[-.325,.076,.074],[-.254,.088,.086],[-.17,.093,.089],[-.065,.092,.094],[.019,.089,.084]]:[[-.394,.061,.066],[-.319,.068,.07],[-.188,.091,.084],[-.043,.096,.093],[.019,.089,.084]])");
sub("const head=g(chest,0,elia?1.185:1.13,.011);head.scale.x=d.face/100; if(elia)head.scale.y=.97;","const head=g(chest,0,tuned?1.17:elia?1.185:1.13,.011);head.scale.x=d.face/100*(tuned?.85:1); if(elia){head.scale.y=tuned?.82:.97;head.scale.z=tuned?.91:1;}");
sub("a.arm.rotation.z=greeting?2.20+a.s*.06*Math.sin(t*6):a.s*.20;","a.arm.rotation.z=greeting?2.20+a.s*.06*Math.sin(t*6):a.s*(d.style==='elia'&&!oldShape?.10:.20);");
sub("midx=.019+(j===0?1.14:.93)*u","midx=.019+(j===0?1.14:.93)*u");
sub("const z=-.263-u*(j===0?.47:.62)","const z=(d.style==='elia'&&!oldShape?-.229:-.263)-u*(j===0?.47:.62)");
sub('$("#split").onclick=()=>applyMode("split");','$("#shape-compare").onclick=()=>{oldShape=!oldShape;$("#shape-compare").setAttribute("aria-pressed",oldShape);$("#shape-compare").textContent=oldShape?"보정 체형 보기":"이전 체형 보기";build();};\n$("#split").onclick=()=>applyMode("split");');
new vm.Script(s.slice(s.lastIndexOf('<script>')+8,s.lastIndexOf('</script>')));
fs.writeFileSync(p.join(__dirname,'Mope-Elia-Silhouette-v4.html'),s);
console.log('Generated silhouette A/B comparison.');
