// Koşu bölümünün görselleri: Oksi'nin koşu kareleri, engeller ve toplananlar.
export default function addRun(C,{T,V,M,S,mat,smooth,shape,tube,rnd,face}){
const TAU=Math.PI*2;
function oksi(G,ph){
 const m=smooth('#1fa2ff',{roughness:.12,clearcoat:1,clearcoatRoughness:.05}),b=S(.72,m,[.15,0,.1]);G.add(b,S(.72,m,[-.55,.42,-.55]));
 const h=M(new T.TorusGeometry(.655,.065,16,120),smooth('#ffc91f'),[.15,.32,.1]);h.rotation.x=Math.PI/2-.12;G.add(h);face(G,b,{x:.2,y:.06});
 const lm=smooth('#0f7fd0'),sh=smooth('#ffc91f'),P=(p,a,L)=>[p[0]+Math.sin(a)*L,p[1]-Math.cos(a)*L,p[2]];
 for(const k of[0,1]){const s=ph*TAU+k*Math.PI,a=.9*Math.sin(s),z=k?-.22:.3;
  const hip=[.12,-.5,z],kn=P(hip,a,.42),sa=a-.15-1.15*Math.max(0,Math.cos(s)),ft=P(kn,sa,.36);G.add(tube([hip,kn,ft],.085,lm));
  const f=S(.17,sh,[ft[0]+.07*Math.cos(sa),ft[1]+.07*Math.sin(sa),z+.02],[1.45,.75,1]);f.rotation.z=sa;G.add(f);
  const aa=-.95*Math.sin(s),sd=[k?.72:-.3,-.12,k?-.2:.62],el=P(sd,aa,.3),hd=P(el,aa+1.25,.28);G.add(tube([sd,el,hd],.07,lm),S(.135,sh,hd))}
}
for(let i=0;i<8;i++){C['kos'+i]=G=>oksi(G,i/8);C['kos'+i].h=1.5}
C.hava=G=>{const m=smooth('#7fe3ff',{roughness:.05,clearcoat:1,clearcoatRoughness:.02,emissive:'#1b8fd0',emissiveIntensity:.5});G.add(S(.55,m,[-.36,-.1,.05]),S(.55,m,[.36,.14,-.05]))};
C.mukus=G=>{const m=smooth('#b7d94a',{roughness:.05,clearcoat:1,clearcoatRoughness:.02});G.add(M(shape(v=>{const t=Math.atan2(v.z,v.x),k=1+.1*Math.sin(3*t)+.06*Math.sin(5*t+1);v.set(v.x*1.25*k,Math.max(-.02,v.y)*.42,v.z*.6*k)}),m));for(const[x,y,z,r]of[[-.5,.38,.2,.16],[.2,.45,.1,.22],[.62,.3,.25,.12]])G.add(S(r,m,[x,y,z]));G.rotation.x=.5};
C.kil=G=>{const m=mat('#5a3420'),n=mat('#7a4a2e');for(let i=0;i<9;i++){const a=(i-4)*.17,x=(i-4)*.13;G.add(tube([[x,-1,0],[x+a*.5,-.2,(i%3-1)*.16],[x+a*1.6,.7+.2*Math.cos(i*2),(i%3-1)*.2],[x+a*2.6,1.05+.25*Math.cos(i*2),0]],.075-.002*i,i%2?m:n))}G.add(S(.75,mat('#f0808c'),[0,-1.05,0],[1.2,.35,.7]))};
C.duman=G=>{const cs=['#6d7078','#5a5d66','#84878f'].map(c=>mat(c,{roughness:1,clearcoat:0}));const b=S(.62,cs[0]);G.add(b);for(let i=0;i<24;i++){const a=i*2.39996,r=.45+.5*(i%5)/5;const z=-.15-.3*rnd();G.add(S(.24+rnd()*.16,cs[i%3],[r*1.2*Math.cos(a),.75*r*Math.sin(a),z]))}G.add(tube([[-.2,.75,-.1],[-.35,1,0],[-.1,1.15,0],[-.25,1.4,0]],.07,cs[2]),tube([[.35,.7,-.1],[.2,.95,0],[.45,1.1,0],[.3,1.3,0]],.06,cs[2]));face(G,b,{y:.05,s:.95,mood:'angry',cheek:'#8a5a5a'})};

// --- Sindirim koşusu: engeller ---
C.dis=G=>{const m=smooth('#fffaf0',{roughness:.15,clearcoat:1});G.add(M(shape(v=>{const t=(v.y+1)/2;v.x=Math.sign(v.x)*Math.pow(Math.abs(v.x),.7)*(.62+.18*t);v.z=Math.sign(v.z)*Math.pow(Math.abs(v.z),.7)*(.5+.1*t);v.y=v.y>0?v.y*(.72+.12*Math.cos(v.x*9)):v.y*.9}),m));G.add(S(.8,mat('#ef7484'),[0,-.85,0],[1.15,.35,.8]))};
const puddle=(c,d)=>G=>{const m=smooth(c,{roughness:.05,clearcoat:1,clearcoatRoughness:.02,emissive:d,emissiveIntensity:.35});G.add(M(shape(v=>{const t=Math.atan2(v.z,v.x),k=1+.09*Math.sin(4*t+1)+.06*Math.sin(3*t);v.set(v.x*1.3*k,Math.max(-.02,v.y)*.3,v.z*.6*k)}),m));for(const[x,y,z,r]of[[-.6,.32,.15,.15],[.05,.42,.1,.24],[.55,.3,.2,.17],[.3,.62,0,.1]])G.add(S(r,m,[x,y,z]));G.rotation.x=.5};
C.tukuruk=puddle('#9fe4ff','#2a8fc0');C.asit=puddle('#c8f03a','#6a9a00');
C.balon=G=>{const m=smooth('#b6e83a',{roughness:.03,clearcoat:1,emissive:'#5f9400',emissiveIntensity:.4});G.add(S(.72,m),S(.34,m,[.62,.62,-.1]),S(.22,m,[-.66,.68,.05]),S(.15,m,[.2,1.02,0]),M(shape(v=>v.set(v.x*1.05,Math.max(-.02,v.y)*.3,v.z*.5)),m,[0,-.78,0]));G.add(S(.13,new T.MeshBasicMaterial({color:'#fff'}),[-.26,.32,.62],[1.3,.8,.4]))};
C.villus=G=>{const c=['#ff9a8a','#ff7f7a','#ffb29c'].map(x=>mat(x,{bumpScale:3}));for(const[x,z,L,i]of[[-.62,.1,.75,0],[-.2,-.15,1.25,1],[.25,.05,1,2],[.66,-.05,.7,0],[0,.35,.55,1]])G.add(M(new T.CapsuleGeometry(.21,L,20,32),c[i],[x,-.75+L/2,z]));G.add(S(.95,mat('#e8646a'),[0,-.9,0],[1.1,.25,.65]))};
C.artik=G=>{const c=['#a8743e','#8f5e2e','#bd8a50'].map(x=>mat(x,{bumpScale:4}));for(let i=0;i<13;i++){const a=i*2.4,r=.62*Math.sqrt(i/13);G.add(S(.3+rnd()*.14,c[i%3],[r*1.25*Math.cos(a),r*.85*Math.sin(a),-.2*rnd()]))}for(const[x,y]of[[-.4,.3],[.35,-.1]])G.add(leafy(x,y))};
const leafy=(x,y)=>S(.15,mat('#6fa03a'),[x,y,.35],[1.4,.6,.4]);
C.dalga=G=>{const r=M(new T.TorusGeometry(.92,.2,24,80),mat('#ff6f91'));r.scale.x=.55;G.add(r);const w=smooth('#fff3a8',{emissive:'#d09a00',emissiveIntensity:.5});for(const x of[-.42,-.02,.38])G.add(tube([[x-.14,.34,.3],[x+.16,0,.3],[x-.14,-.34,.3]],.085,w))};
C.parca=G=>{for(const[x,y,c]of[[-.42,-.25,'#ffc83a'],[.42,-.25,'#ff7f6a'],[0,.42,'#b18cff']])G.add(S(.46,smooth(c,{roughness:.12,clearcoat:1,emissive:c,emissiveIntensity:.18}),[x,y,0]))};
// --- Dolaşım koşusu: engeller ve toplananlar ---
C.hucre=G=>{const b=M(shape(v=>{const k=1+.05*Math.sin(5*v.x)+.05*Math.sin(5*v.y+1);v.set(v.x*.98*k,v.y*.9*k,v.z*.62)}),smooth('#ffb9d2',{roughness:.12,clearcoat:1,emissive:'#d0588a',emissiveIntensity:.25}));G.add(b,S(.3,smooth('#9a5fe0',{emissive:'#5a20a0',emissiveIntensity:.4}),[.36,.42,.42]),S(.12,smooth('#ffd166'),[-.5,.4,.45]),S(.1,smooth('#ffd166'),[-.62,-.38,.38]));face(G,b,{y:-.08})};
C.karbon=G=>{const c=smooth('#6b7385',{roughness:.12,clearcoat:1}),o=smooth('#c3cad8',{roughness:.12,clearcoat:1});G.add(S(.42,o,[-.58,-.08,0]),S(.42,o,[.58,.08,0]),S(.5,c,[0,0,.08]))};
C.yag=G=>{const c=['#ffd84f','#ffe27a','#f7c433'].map(x=>smooth(x,{roughness:.18,clearcoat:.8}));for(const[x,y,z,r,i]of[[0,-.35,0,.68,0],[-.6,-.5,.1,.45,1],[.62,-.5,.05,.48,2],[-.25,.3,-.05,.45,1],[.35,.22,.1,.42,0],[.05,.72,0,.3,2]])G.add(S(r,c[i],[x,y,z]));G.add(S(.95,mat('#c4384e'),[0,-.95,0],[1.1,.2,.6]))};
C.kas=G=>{const c=['#d8344a','#c0283f','#ea5262'].map(x=>mat(x,{bumpMap:null}));for(let i=0;i<5;i++)G.add(tube([[(i-2)*.26,-.95,0],[(i-2)*.17+.12,-.3,.25],[(i-2)*.15-.1,.35,.25],[(i-2)*.24,.95,0]],.17,c[i%3]));G.add(S(.85,c[1],[0,-.95,0],[1.1,.25,.6]))};
C.pulcuk=G=>{const m=smooth('#ffb84d',{roughness:.25,clearcoat:.8}),b=M(shape(v=>{const a=Math.atan2(v.y,v.x),k=1+.16*Math.cos(7*a);v.set(v.x*.85*k,v.y*.62*k,v.z*.38)}),m);G.add(b);face(G,b,{mood:'angry',s:.8});for(const[x,y]of[[-.75,-.55],[.75,-.5]])G.add(S(.2,m,[x,y,-.1]))};
}
