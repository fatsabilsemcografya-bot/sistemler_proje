// Koşu bölümünün görselleri: Oksi'nin koşu kareleri, engeller ve yatayda kesintisiz döşenen dünyalar.
export default function addRun(C,W,{T,V,M,S,mat,smooth,shape,tube,rnd,face}){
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

// --- Dünyalar: 16 birimlik parça; her nesne x±16 kopyasıyla çizilir ---
const N=16;
const put=(G,f)=>{for(const d of[-N,0,N]){const o=f();o.position.x+=d;G.add(o)}};
const wob=(x,k)=>Math.sin(x*TAU/N*k);
function ground(G,c,line){ // zemin ve şerit çizgileri; tüm dalgalar 16 birimde tekrarlar
 const g=new T.PlaneGeometry(N*3,9,360,60);g.rotateX(-Math.PI/2);const p=g.attributes.position;for(let i=0;i<p.count;i++){const x=p.getX(i),z=p.getZ(i);p.setY(i,.05*wob(x,3)*Math.sin(z*1.7)+.04*wob(x+2*z,5))}g.computeVertexNormals();const f=M(g,mat(c,{bumpMap:null,roughness:.5}),[0,0,.4]);G.add(f);
 for(const z of[-1.05,1.12])for(let i=0;i<8;i++)put(G,()=>S(.09,smooth(line),[-7+i*2,.06,z],[7,.45,1]))}
function lumps(G,cols,z,y,n,r0,r1){for(let i=0;i<n;i++){const x=-8+N*(i+.5)/n+(rnd()-.5)*.4,r=r0+rnd()*(r1-r0),yy=y+(rnd()-.5)*.3,m=cols[i%cols.length],q=.8+rnd()*.3;put(G,()=>S(r,m,[x,yy,z],[1,q,1]))}}
W.burun=G=>{ground(G,'#f58a92','#ffc0c0');const c=['#e8606e','#d94f63','#f0747d'].map(x=>mat(x,{bumpMap:null}));
 lumps(G,c,-4.6,.3,13,.9,1.3);lumps(G,c,-5.4,2.2,11,1.2,1.7);lumps(G,c,-6.3,4.4,10,1.4,1.9);lumps(G,c,-7,7,9,1.6,2.1);lumps(G,c,4.9,.1,14,.7,.95);
 const h=[mat('#5a3420'),mat('#74452a')];for(let i=0;i<22;i++){const x=-8+N*(i+rnd()*.6)/22,L=1.3+rnd()*1.6,b=(rnd()-.5)*1.4,y=1.2+rnd()*.9;put(G,()=>tube([[0,0,0],[b*.2,L*.5,.5],[b,L,.7]].map(q=>[q[0]+x,q[1]+y,q[2]-3.9]),.075,h[i%2]))}
 const mu=smooth('#cfe86a',{roughness:.05,clearcoat:1});for(let i=0;i<7;i++){const x=-7+i*2.3+rnd()*.5,L=.7+rnd()*.9;put(G,()=>{const g=new T.Group();g.add(tube([[0,5.2,-3.9],[0,5.2-L,-3.7]],.13,mu),S(.23,mu,[0,5.1-L,-3.7],[1,1.25,1]));g.position.x=x;return g})}};
W.soluk=G=>{ground(G,'#f7a08f','#ffd9c4');const back=mat('#d9626a',{bumpMap:null});put(G,()=>M(new T.PlaneGeometry(N,14),back,[0,5,-4.6]));
 const ring=smooth('#ffe3d3',{roughness:.35}),gap=mat('#ef8480',{bumpMap:null});for(let i=0;i<8;i++){const x=-7+i*2;put(G,()=>M(new T.CapsuleGeometry(.52,8,16,40),ring,[x,4.2,-4.3]));put(G,()=>M(new T.CapsuleGeometry(.42,9,16,32),gap,[x+1,4.4,-4.6]))}
 const ci=[smooth('#ffd0dc'),smooth('#ffb3c7')];for(let i=0;i<72;i++){const x=-8+N*i/72,k=.16*Math.sin(i/72*TAU*6),L=.7+.15*Math.sin(i*2.1);put(G,()=>tube([[x,0,-3.4],[x+k*.5,L*.6,-3.3],[x+.2+k,L,-3.2]],.055,ci[i%2]))}
 const c=['#e8707a','#f08a88'].map(x=>mat(x,{bumpMap:null}));lumps(G,c,4.9,.05,16,.6,.8);for(let i=0;i<72;i++){const x=-8+N*i/72,k=.16*Math.sin(i/72*TAU*6);put(G,()=>tube([[x,.4,4.4],[x+k*.5,.85,4.4],[x+.18+k,1.1,4.4]],.05,ci[i%2]))}};
W.akciger=G=>{ground(G,'#ff9db0','#ffe0e6');const c=['#ff8fa8','#ff7a98','#ffa9b8'].map(x=>smooth(x,{roughness:.25,clearcoat:.6}));put(G,()=>M(new T.PlaneGeometry(N,16),mat('#8c2f5c',{bumpMap:null}),[0,5,-8]));
 for(let j=0;j<5;j++){const cx=-6.4+j*3.2,cy=2.3+(j%2)*1.7,z=-5;put(G,()=>{const g=new T.Group();for(let i=0;i<20;i++){const y=1-2*(i+.5)/20,r=Math.sqrt(1-y*y),a=i*2.39996;g.add(S(.62,c[i%3],[1.05*r*Math.cos(a),1.05*y,.8*r*Math.sin(a)]))}
   for(const s of[-1,1]){const v=smooth(s>0?'#e0203c':'#3f6fe0',{roughness:.3});g.add(tube([[s*1.5,-1.5,.9],[s*.9,-.6,1.5],[s*.45,.2,1.62],[s*.9,.9,1.3],[s*.3,1.5,.8]],.09,v),tube([[s*.45,.2,1.62],[-s*.1,-.3,1.7],[-s*.5,-.9,1.35]],.06,v))}
   g.add(tube([[0,1.2,0],[.2,3,-.4],[0,6,-1]],.34,smooth('#ffd0c8')));g.position.set(cx,cy,z);return g})}
 lumps(G,c,-3.9,.1,18,.45,.65);lumps(G,c,4.9,0,16,.6,.8);for(const[z,y,co]of[[-3.35,.25,'#e0203c'],[4.35,.35,'#3f6fe0']])G.add(tube([...Array(97)].map((_,i)=>{const x=-24+i*.5;return[x,y+.12*wob(x,4),z]}),.11,smooth(co)))};
}
