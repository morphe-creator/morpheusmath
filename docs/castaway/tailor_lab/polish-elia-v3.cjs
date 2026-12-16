const fs=require('fs'),p=require('path');const f=p.join(__dirname,'Mope-Island-Tailor-v3.html');let s=fs.readFileSync(f,'utf8');function sub(a,b){if(s.split(a).length!==2)throw Error('not unique '+a);s=s.replace(a,()=>b);}
sub("hair:'#98b3e4'","hair:'#a1b9e7'");
sub("elia?'#f7c8af'","elia?'#ffdccf'");
sub("if(uniform){\n  ring","if(uniform){\n  const pleat=toon(shade(d.dye,.72));\n  ring");
sub("i%3?clothDark:clothLite","i%3?pleat:clothLite");
sub("uniform?linen:boot","uniform?toon('#b9c5da'):boot");
sub("const P=(a,b)=>[s*a,b];","const fitX=a=>elia?.169+(a-.169)*.90:a; const fitY=b=>elia?.102+(b-.102)*.81:b; const P=(a,b)=>[s*fitX(a),fitY(b)];");
sub("const xx=x+a.getX(i)*w,yy=y+a.getY(i)*h;","const raw=x+a.getX(i)*w, xx=s*fitX(s*raw),yy=fitY(y+a.getY(i)*h);");
sub("pts.map(([x,y])=>[s*x,y,faceZ(s*x,y,.032)])","pts.map(([x,y])=>{const [u,v]=P(x,y);return [u,v,faceZ(u,v,.032)]})");
sub("0,-.080,.286,.035,.052,.036","0,-.080,.286,elia?.026:.035,elia?.039:.052,elia?.031:.036");
sub("[-.062,-.177,faceZ(-.062,-.177,.018)],[0,-.194,faceZ(0,-.194,.019)],[.063,-.175,faceZ(.063,-.175,.018)]],.009","[-.046,-.178,faceZ(-.046,-.178,.018)],[0,-.188,faceZ(0,-.188,.019)],[.05,-.177,faceZ(.05,-.177,.018)]],elia?.007:.009");
sub(" [[.12,.586,.143],[.262,.512,.25],[.34,.36,.283],[.373,.168,.223],[.443,-.041,.115]]"," [[.12,.586,.143],[.262,.512,.25],[.34,.36,.283],[.373,.168,.223],[.443,-.041,.115]],\n [[.025,.620,.173],[-.018,.545,.288],[-.058,.443,.338],[-.067,.335,.36],[-.106,.258,.338]]");
sub("(j===0?.78:.62)*u","(j===0?1.14:.93)*u");
sub(".263-u*(j===0?.61:.85)",".263-u*(j===0?.47:.62)");
new(require('vm').Script)(s.slice(s.lastIndexOf('<script>')+8,s.lastIndexOf('</script>')));fs.writeFileSync(f,s);console.log('Elia portrait tuning saved');