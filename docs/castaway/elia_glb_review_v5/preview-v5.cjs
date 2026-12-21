
const fs=require('fs'),path=require('path'),http=require('http');
const D=__dirname, d=path.join(process.env.USERPROFILE,'OneDrive','바탕 화면'), h=path.join(process.env.USERPROFILE,'Downloads');
const html=fs.readFileSync(path.join(d,'colorburst_3d_prototype.html'),'utf8');
const f=html.split('<script type="module" crossorigin>')[1].split('</script>')[0];
const cutoff=f.indexOf('try{f3()}catch(e){d3(e)}');
if(cutoff<800000||!f.includes('var __=class'))throw Error('bundle mismatch');
const runtime=f.slice(0,cutoff)+'\nwindow.review3d={T:Jf,L:__};';
const original=path.join(process.env.USERPROFILE,'StudioProjects','morpheusmath','assets','images','social_sim','castaway','elia-v9-portrait.webp');
const types={'.html':'text/html; charset=utf-8','.glb':'model/gltf-binary','.webp':'image/webp'};
const routes={'/':path.join(D,'review-v5.html'),'/new.glb':path.join(D,'Elia_Light_v5.glb'),'/old.glb':path.join(d,'bluehair_6head_peria_v1_web.glb'),'/hi.glb':path.join(h,'anime girl 3d model.glb'),'/art.webp':original};
http.createServer((q,r)=>{const u=q.url.split('?')[0]; if(u==='/runtime.js'){r.writeHead(200,{'Content-Type':'application/javascript; charset=utf-8'});return r.end(runtime);}const p=routes[u];if(!p||!fs.existsSync(p)){r.writeHead(404);return r.end();}r.writeHead(200,{'Content-Type':types[path.extname(p)],'Content-Length':fs.statSync(p).size,'Cache-Control':'no-store'});fs.createReadStream(p).pipe(r);}).listen(18521,'127.0.0.1');
