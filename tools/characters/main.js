import addFoods from './foods.js';
import addRun from './run.js';
import * as T from 'three';
import {RoomEnvironment} from 'three/examples/jsm/environments/RoomEnvironment.js';
const R=new T.WebGLRenderer({antialias:true,alpha:true,preserveDrawingBuffer:true});
R.setSize(384,384);R.setPixelRatio(2);R.toneMapping=T.NeutralToneMapping;R.toneMappingExposure=.78;document.body.append(R.domElement);
const env=new T.PMREMGenerator(R).fromScene(new RoomEnvironment(),.04).texture;
let seed=7;const rnd=()=>(seed=(seed*16807)%2147483647)/2147483647;
const V=(x,y,z)=>new T.Vector3(x,y,z);
function tex(w,h,f,color=true){const c=document.createElement('canvas');c.width=w;c.height=h;f(c.getContext('2d'),w,h);const t=new T.CanvasTexture(c);t.wrapS=t.wrapT=T.RepeatWrapping;if(color)t.colorSpace=T.SRGBColorSpace;t.anisotropy=8;return t}
const clay=tex(512,512,(g,w,h)=>{g.fillStyle='#808080';g.fillRect(0,0,w,h);for(let i=0;i<5000;i++){const v=100+rnd()*56|0;g.fillStyle=`rgba(${v},${v},${v},.35)`;g.beginPath();g.arc(rnd()*w,rnd()*h,1+rnd()*5,0,7);g.fill()}},false);
const mat=(c,o={})=>new T.MeshPhysicalMaterial({color:c,roughness:.55,bumpMap:clay,bumpScale:1.2,sheen:.4,sheenRoughness:.5,clearcoat:.15,clearcoatRoughness:.5,...o});
const smooth=(c,o={})=>mat(c,{bumpMap:null,...o});
const M=(g,m,p,s)=>{const x=new T.Mesh(g,m);if(p)x.position.set(...p);if(s)x.scale.set(...s);x.castShadow=x.receiveShadow=true;return x};
const S=(r,m,p,s)=>M(new T.SphereGeometry(r,64,48),m,p,s);
function shape(f,r=1){const g=new T.SphereGeometry(r,200,160),p=g.attributes.position,v=V();for(let i=0;i<p.count;i++){v.fromBufferAttribute(p,i);f(v);p.setXYZ(i,v.x,v.y,v.z)}g.computeVertexNormals();return g}
// uçları yuvarlak kapalı boru
const tube=(pts,r,m)=>{const t=M(new T.TubeGeometry(new T.CatmullRomCurve3(pts.map(p=>V(...p))),50,r,16),m);t.add(S(r,m,pts[0]),S(r,m,pts[pts.length-1]));return t};
const ray=new T.Raycaster();
function front(b,x,y){b.updateMatrixWorld(true);ray.set(V(x,y,9),V(0,0,-1));const h=ray.intersectObject(b,true)[0];return h?h.point.z:0}
function face(G,b,{x=0,y=0,s=1,mood='smile',gap=.3,cheek='#ff7f8c'}={}){
 const blk=smooth('#17121a',{roughness:.12,clearcoat:1,clearcoatRoughness:.05}),wh=new T.MeshBasicMaterial({color:'#fff'});
 for(const k of[-1,1]){const ex=x+k*gap*s,z=front(b,ex,y);
  G.add(S(.125*s,blk,[ex,y,z],[1,1.2,.6]));
  G.add(S(.04*s,wh,[ex-.035*s,y+.06*s,z+.075*s]),S(.018*s,wh,[ex+.04*s,y-.05*s,z+.075*s]));
  const cx=x+k*gap*1.65*s,cy=y-.2*s;G.add(S(.1*s,smooth(cheek),[cx,cy,front(b,cx,cy)-.01],[1,.8,.35]));
  if(mood=='angry'||mood=='brave'){const a=[ex-k*.13*s,y+.17*s],c=[ex+k*.14*s,y+(mood=='angry'?.3:.2)*s];G.add(tube([[...a,front(b,...a)+.04],[(a[0]+c[0])/2,(a[1]+c[1])/2+.01,front(b,ex,y+.22*s)+.05],[...c,front(b,...c)+.04]],.032*s,blk))}}
 const my=y-.17*s,z=front(b,x,my)+.012;
 if(mood=='smile'||mood=='brave'){const sh=new T.Shape();const w=(mood=='brave'?.14:.17)*s;sh.moveTo(-w,0);sh.quadraticCurveTo(0,-.05*s,w,0);sh.bezierCurveTo(w*.95,-.24*s,-w*.95,-.24*s,-w,0);
  const o={depth:.02,bevelEnabled:true,bevelSize:.012,bevelThickness:.012};G.add(M(new T.ExtrudeGeometry(sh,o),smooth('#5a1220'),[x,my,z]));G.add(S(.075*s,smooth('#ff6f7d'),[x,my-.125*s,z+.02],[1.1,.55,.4]))}
 else if(mood=='o')G.add(S(.075*s,smooth('#5a1220'),[x,my-.06*s,z],[1,1.25,.4]));
 else G.add(tube([-1,-.4,.4,1].map((t,i)=>{const X=x+t*.15*s,Y=my-.05*s+(mood=='angry'?-.05*t*t:.03*Math.sin(i*3))*s;return[X,Y,front(b,X,Y)+.02]}),.026*s,blk));
}
let pose=null;
function limbs(G,c,{w=.8,y=-.1,b=-.85,lx=.3,x=0,shoe='#ffffff'}={}){const m=smooth(c),sh=smooth(shoe),L=new T.Group();L.position.x=x;G.add(L);
 if(pose){ // koşu karesi: pose.ph 0-1 adım evresi, pose.dir koşu yönü
  const D=pose.dir,P=(p,a,l)=>[p[0]+D*Math.sin(a)*l,p[1]-Math.cos(a)*l,p[2]];pose.foot=b-.66;
  for(const k of[0,1]){const s=(pose.ph+k/2)*Math.PI*2,z=k?-.2:.22,a=.85*Math.sin(s),hip=[D*(k?1:-1)*lx*.35,b+.22,z],kn=P(hip,a,.42),q=a-.15-1.1*Math.max(0,Math.cos(s)),ft=P(kn,q,.34);
   L.add(tube([hip,kn,ft],.08,m));const f=S(.17,sh,[ft[0]+D*.07*Math.cos(q),ft[1]+.07*Math.sin(q),z],[1.45,.75,1]);f.rotation.z=D*q;L.add(f);
   const e=k?1:-1,A=-.8*Math.sin(s),sd=[e*w*.9,y,.12],el=P(sd,A+D*e*.45,.27),hd=P(el,A+1.2,.26);L.add(tube([[e*w*.5,y+.05,0],sd,el,hd],.07,m),S(.135,sh,hd))}
  return}
 // koşu pozu; kol ve bacaklar gövdenin içinden başlar ki kopuk görünmesin
 L.add(tube([[-w*.55,y+.05,0],[-w,y,.02],[-w-.24,y-.1,.06],[-w-.3,y+.16,.22]],.07,m),S(.135,sh,[-w-.3,y+.23,.24]));
 L.add(tube([[w*.55,y+.05,0],[w,y,0],[w+.24,y-.14,0],[w+.42,y-.32,-.05]],.07,m),S(.135,sh,[w+.45,y-.37,-.05]));
 L.add(tube([[-lx*.9,b+.35,0],[-lx,b+.1,0],[-lx-.03,b-.18,.05],[-lx-.02,b-.36,.05]],.08,m),S(.17,sh,[-lx-.04,b-.42,.14],[1,.65,1.4]));
 L.add(tube([[lx*.9,b+.35,0],[lx,b+.1,0],[lx+.14,b-.12,.1],[lx+.34,b-.2,-.05]],.08,m),S(.17,sh,[lx+.42,b-.2,0],[.75,1.1,1]));
}
const C={
 badem(G){
  const st=(bg,cols,n)=>(g,w,h)=>{g.fillStyle=bg;g.fillRect(0,0,w,h);for(let i=0;i<n;i++){let x=rnd()*w,y=rnd()*h;const L=h*(.12+rnd()*.5);g.strokeStyle=cols[rnd()*cols.length|0];g.lineWidth=1+rnd()*3.5;g.globalAlpha=.25+rnd()*.45;g.beginPath();g.moveTo(x,y);for(let k=1;k<9;k++)g.lineTo(x+=(rnd()-.5)*7,y+L*k/8);g.stroke()}g.globalAlpha=1};
  const map=tex(2048,1024,st('#a65f32',['#7a411c','#8b4d23','#c07d48','#d0935c','#69371a'],1500)),bump=tex(2048,1024,st('#888',['#333','#555','#bbb'],1100),false);
  const g=shape(v=>{const y=v.y,t=(y+1)/2;const r=Math.sqrt(Math.max(0,1-y*y))||0;const w=.98*Math.pow(t,.5)*Math.pow(1-t,.72)*1.56*(1-.1*t);v.x=r?v.x/r*w:0;v.z=r?v.z/r*w*.6:0;v.y=y*1.16;v.x+=.07*t*t});
  const b=M(g,mat('#fff',{map,bumpMap:bump,bumpScale:3,roughness:.72,clearcoat:.05,sheen:.1}));G.add(b);limbs(G,'#7d421d',{w:.64,b:-.95,lx:.2,shoe:'#ff5f57'});face(G,b,{y:-.12,s:.88,mood:'brave',gap:.27,cheek:'#f0826a'})},
 oksi(G){ // O2: eşit iki atom
  const m=smooth('#1fa2ff',{roughness:.12,clearcoat:1,clearcoatRoughness:.05}),b=S(.72,m,[-.2,-.12,.1]);G.add(b,S(.72,m,[.55,.36,-.5]));limbs(G,'#0f7fd0',{x:-.2,w:.72,b:-.74,lx:.28,shoe:'#ffc91f'});face(G,b,{x:-.2,y:-.04});
  const h=M(new T.TorusGeometry(.655,.065,16,120),smooth('#ffc91f'),[-.2,.2,.1]);h.rotation.x=Math.PI/2-.12;G.add(h)},
 karbo(G){ // CO2: doğrusal O=C=O
  const b=S(.66,mat('#5b5f73'));G.add(b);for(const k of[-1,1])G.add(S(.43,mat('#e8574f'),[k*.88,.12,-.1]));
  limbs(G,'#44485a',{w:1.15,b:-.62,lx:.24,shoe:'#a8b0c8'});face(G,b,{y:.08,s:.95,mood:'worry'})},
 alyuvar(G){
  const g=shape(v=>{const r=Math.hypot(v.x,v.y);v.z*=.36*(1-.62*Math.exp(-r*r*5.5));});
  const b=M(g,mat('#e3203a',{roughness:.6,clearcoat:.1}));G.add(b);limbs(G,'#b5142b',{w:.9,b:-.9,lx:.32,shoe:'#ffffff'});face(G,b,{y:.08,s:1.1,cheek:'#ff8a94'})},
 akyuvar(G){
  const g=shape(v=>{const n=v.clone();let k=1+.05*Math.sin(5*n.x+1)*Math.cos(5*n.y)+.05*Math.sin(6*n.z+4*n.y);v.multiplyScalar(.9*k)});
  const m=mat('#eef0ff',{sheen:1,sheenColor:new T.Color('#a99cff')});const b=M(g,m);G.add(b);for(let i=0;i<26;i++){const u=i*2.4,y=1-2*(i+.5)/26,r=Math.sqrt(1-y*y),p=V(r*Math.cos(u),y,r*Math.sin(u));if(p.z>.45)continue;G.add(S(.13,m,p.multiplyScalar(.9).toArray()))}
  limbs(G,'#cfd0f5',{w:.88,b:-.85,lx:.3,shoe:'#7b5cff'});face(G,b,{y:.0,mood:'brave'});
  G.add(M(new T.CylinderGeometry(.62,.72,.2,64,1,false),smooth('#7b5cff'),[0,.72,0]),S(.62,smooth('#8f74ff'),[0,.8,0],[1,.62,1]),M(new T.BoxGeometry(.3,.09,.08),smooth('#fff'),[0,.98,.56]),M(new T.BoxGeometry(.09,.3,.08),smooth('#fff'),[0,.98,.56]))},
 glikoz(G){ // altıgen halka
  const sh=new T.Shape();for(let i=0;i<6;i++){const a=i*Math.PI/3;sh[i?'lineTo':'moveTo'](.72*Math.cos(a),.72*Math.sin(a))}
  const g=new T.ExtrudeGeometry(sh,{depth:.35,bevelEnabled:true,bevelSize:.17,bevelThickness:.17,bevelSegments:14});g.translate(0,0,-.17);
  const b=M(g,smooth('#ffb81c',{roughness:.2,clearcoat:1,clearcoatRoughness:.1}));G.add(b);for(let i=0;i<6;i++){const a=i*Math.PI/3;G.add(S(.17,smooth(i==1?'#ff5a4e':'#fff0c2',{roughness:.2}),[.9*Math.cos(a),.9*Math.sin(a),0]))}
  limbs(G,'#e08a00',{w:.86,y:-.12,b:-.72,lx:.28,shoe:'#ff7a3d'});face(G,b,{y:.08})},
 toz(G){ // yumuşak toz yumağı
  const cs=['#8a7a6a','#9c8c7b','#776859','#ab9c8a'].map(c=>mat(c,{roughness:1,clearcoat:0,sheen:1,sheenColor:new T.Color('#d8c8b0'),bumpScale:5}));const b=S(.72,cs[0]);G.add(b);
  for(let i=0;i<95;i++){const u=i*2.39996,y=1-2*(i+.5)/95,r=Math.sqrt(1-y*y),d=V(r*Math.cos(u),y,r*Math.sin(u));if(d.z>.5&&Math.abs(d.y)<.62&&Math.abs(d.x)<.72)continue;G.add(S(.15+rnd()*.12,cs[rnd()*4|0],d.clone().multiplyScalar(.7).toArray()));
   if(i%2==0){const t=V(-d.y,d.x,.3).multiplyScalar(.12*(rnd()>.5?1:-1)),P=(k,q)=>d.clone().multiplyScalar(k).add(t.clone().multiplyScalar(q)).toArray();G.add(tube([P(.8,0),P(.98,.5),P(1.1,1.3),P(1.08,2.2)],.022,smooth('#c4b49f')))}}
  limbs(G,'#5a4a3a',{w:.85,b:-.82,lx:.28,shoe:'#3d3128'});face(G,b,{y:.08,mood:'angry',cheek:'#c0705a'})},
 mito(G){ // kesit: dış zar, matriks, kristalar
  const cap=(L,H)=>{const q=new T.Shape();q.moveTo(-L,-H);q.lineTo(L,-H);q.absarc(L,0,H,-Math.PI/2,Math.PI/2);q.lineTo(-L,H);q.absarc(-L,0,H,Math.PI/2,Math.PI*1.5);return q};
  const ex=(L,H,d,bv,z,m)=>{const g=new T.ExtrudeGeometry(cap(L,H),{depth:d,bevelEnabled:true,bevelSize:bv,bevelThickness:bv,bevelSegments:12,curveSegments:48});return M(g,m,[0,0,z])};
  G.add(ex(.5,.66,.3,.14,-.3,mat('#f0582e')));const b=ex(.5,.6,.02,.03,.13,mat('#8f2540'));G.add(b);
  const rim=[];for(let i=0;i<120;i++){const p=cap(.5,.7).getPointAt(i/120);rim.push(V(p.x,p.y,.17))}G.add(M(new T.TubeGeometry(new T.CatmullRomCurve3(rim,true),300,.1,20,true),mat('#ff7a45')));
  const fold=k=>{for(let i=0;i<5;i++){const x=-.8+i*.4,L=(i%4==0?.2:.3);G.add(M(new T.CapsuleGeometry(.075,L,12,24),smooth('#ffa36b'),[x,k*(.62-L/2-(i%4==0?.1:0)),.2]))}};fold(1);
  for(const k of[-1,1])G.add(M(new T.CapsuleGeometry(.07,.2,12,24),smooth('#ffa36b'),[k*.72,-.45,.2]));
  limbs(G,'#d9441f',{w:1.2,b:-.72,lx:.4,shoe:'#1fcf94'});face(G,b,{y:-.1,s:.95})},
};
addFoods(C,{T,V,M,S,mat,smooth,shape,tube,tex,rnd,front,face,limbs});
const WORLDS={};addRun(C,WORLDS,{T,V,M,S,mat,smooth,shape,tube,rnd,face});
window.worlds=Object.keys(WORLDS);
window.foods='elma ekmek muz yulaf makarna yumurta yogurt mercimek balik badem zeytinyagi avokado ceviz tereyagi chia'.split(' ');
window.names=Object.keys(C);
window.draw=n=>{const s=new T.Scene();s.environment=env;s.environmentIntensity=.55;
 const G=new T.Group();C[n](G);const H=C[n].h;G.rotation.y=H?.3:-.16;G.rotation.z=H?-.08:-.05;const bx=new T.Box3().setFromObject(G),c=bx.getCenter(V()),d=bx.getSize(V());if(H)G.position.y=.06;else G.position.sub(c);s.add(G);
 const k=new T.DirectionalLight('#fff4e2',2.6);k.position.set(-2.5,4,5);k.castShadow=true;k.shadow.mapSize.set(2048,2048);k.shadow.radius=6;k.shadow.normalBias=.03;s.add(k);
 const r=new T.DirectionalLight('#ffb45a',3.2);r.position.set(-4,1,-3);s.add(r);const q=new T.DirectionalLight('#58e0ff',2.2);q.position.set(4,1,-3);s.add(q);
 const h=H||Math.max(d.x,d.y)/2*1.06,cam=new T.OrthographicCamera(-h,h,h,-h,.1,30);cam.position.set(0,0,10);R.shadowMap.enabled=true;R.setClearColor(0,0);R.render(s,cam);return R.domElement.toDataURL()};
// 1600x900 yatay döşenen koşu arka planı; kamera 35 derece yukarıdan bakar
window.world=n=>{R.setPixelRatio(1);R.setSize(1600,900);const s=new T.Scene();s.environment=env;s.environmentIntensity=.6;s.background=new T.Color('#7a2348');const G=new T.Group();WORLDS[n](G);s.add(G);
 const k=new T.DirectionalLight('#fff0dc',2.4);k.position.set(0,9,7);k.castShadow=true;k.shadow.mapSize.set(2048,2048);Object.assign(k.shadow.camera,{left:-12,right:12,top:12,bottom:-12});k.shadow.radius=5;k.shadow.normalBias=.04;s.add(k);
 const a=35*Math.PI/180,cam=new T.OrthographicCamera(-8,8,4.5,-4.5,.1,80);cam.position.set(0,1.9+20*Math.sin(a),20*Math.cos(a));cam.lookAt(0,1.9,0);R.shadowMap.enabled=true;R.setClearColor(0,1);R.render(s,cam);const u=R.domElement.toDataURL();R.setPixelRatio(2);R.setSize(384,384);return u};
// Besinin koşu karesi; ayaklar her karakterde aynı hizada durur
window.runner=(n,i)=>{const dir=n=='balik'?-1:1;pose={ph:i/8,dir,foot:0};R.setSize(256,256);const s=new T.Scene();s.environment=env;s.environmentIntensity=.55;seed=7;const G=new T.Group();C[n](G);G.rotation.y=.28*dir;G.position.y=-1.42-pose.foot;pose=null;s.add(G);
 for(const[c,p,x]of[['#fff4e2',[-2.5,4,5],2.6],['#ffb45a',[-4,1,-3],3.2],['#58e0ff',[4,1,-3],2.2]]){const l=new T.DirectionalLight(c,x);l.position.set(...p);if(x==2.6){l.castShadow=true;l.shadow.mapSize.set(1024,1024);l.shadow.radius=6;l.shadow.normalBias=.03}s.add(l)}
 const fish=n=='balik',h=fish?1.74:1.65,cam=new T.OrthographicCamera(-h,h,h,-h,.1,30);cam.position.set(fish?.04:0,fish?.077:0,10);R.shadowMap.enabled=true;R.setClearColor(0,0);R.render(s,cam);const u=R.domElement.toDataURL();R.setSize(384,384);return u};
window.ready=1;
