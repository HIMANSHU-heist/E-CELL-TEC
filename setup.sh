#!/usr/bin/env bash
set -e
mkdir -p public
cat > public/index.html <<'__ECELL_END__'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<title>E-Cell | Build your first venture</title>
<meta name="description" content="College Entrepreneurship Cell: events, registrations, mentorship and startup resources.">
<link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@500;700&family=Plus+Jakarta+Sans:wght@400;600&display=swap" rel="stylesheet">
<script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/html5-qrcode/2.3.8/html5-qrcode.min.js"></script>
<style>
:root{--bg:#0d0b1f;--card:#1a1736;--tx:#f1efff;--mu:#aaa5cf;--ln:#332e5e;--g:linear-gradient(100deg,#4f46e5,#7c3aed,#0891b2)}
.light{--bg:#f6f6ff;--card:#fff;--tx:#17143a;--mu:#57527d;--ln:#dcd9f3}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--tx);font:16px/1.6 'Plus Jakarta Sans',system-ui,sans-serif;overflow-wrap:anywhere}
h1,h2,h3{font-family:'Space Grotesk',sans-serif;line-height:1.15;margin:.3em 0}h1{font-size:clamp(2.4rem,9vw,5.5rem)}h2{font-size:1.8rem;margin-top:2em}
nav{position:sticky;top:0;z-index:5;display:flex;gap:4px;overflow-x:auto;padding:8px 16px;background:var(--bg);border-bottom:1px solid var(--ln)}
a{color:inherit}nav a,button,.btn{min-height:44px;display:inline-flex;align-items:center;white-space:nowrap;padding:0 14px;border-radius:10px;text-decoration:none;font:600 15px 'Plus Jakarta Sans',sans-serif}
button,.btn{border:0;background:var(--g);color:#fff;cursor:pointer}.alt{background:none;border:1px solid var(--ln);color:var(--tx)}
main{max-width:1100px;margin:auto;padding:16px 16px 60px}
.hero{background:var(--g);color:#fff;border-radius:28px;padding:clamp(24px,7vw,72px)}.hero .btn{background:#fff;color:#312e81}
.grid{display:grid;gap:14px;grid-template-columns:repeat(auto-fill,minmax(min(100%,260px),1fr))}
.card,details{background:var(--card);border:1px solid var(--ln);border-radius:16px;padding:16px}details{margin:8px 0}summary{cursor:pointer;font-weight:600;min-height:32px}
.card img{width:100%;aspect-ratio:16/9;object-fit:cover;border-radius:10px}
.row{display:flex;gap:14px;overflow-x:auto;scroll-snap-type:x mandatory}.row>*{flex:0 0 220px;scroll-snap-align:start;text-align:center}.row img{width:96px;height:96px;border-radius:50%;aspect-ratio:1}
input,select,textarea{width:100%;min-height:44px;margin:4px 0 10px;padding:8px 12px;border-radius:10px;border:1px solid var(--ln);background:var(--bg);color:var(--tx);font:inherit}
.qr{background:#fff;padding:14px;width:max-content;border-radius:12px;margin:10px 0}.mu{color:var(--mu)}
#toast{position:fixed;bottom:16px;left:16px;right:16px;margin:auto;max-width:420px;background:var(--card);border:2px solid #7c3aed;border-radius:12px;padding:12px}#toast:empty{display:none}
</style>
</head>
<body>
<nav><a href="#home"><b>E-Cell</b></a><a href="#events">Events</a><a href="#hub">Startup Hub</a><a href="#contact">Contact</a><a href="#admin" id="adm" hidden>Admin</a><button class="alt" id="theme" aria-label="Toggle theme">◐</button><button id="auth">Sign in</button></nav>
<main id="app">Loading…</main><div id="toast" role="status"></div>
<script type="module">
import {initializeApp} from "https://www.gstatic.com/firebasejs/10.12.5/firebase-app.js";
import * as A from "https://www.gstatic.com/firebasejs/10.12.5/firebase-auth.js";
import * as F from "https://www.gstatic.com/firebasejs/10.12.5/firebase-firestore.js";

// Firebase web config
const firebaseConfig={apiKey:"AIzaSyBQF0ibEFL4D1ltnRr-V11VIIhn07OiXNE",authDomain:"e-cell-tec.firebaseapp.com",projectId:"e-cell-tec",storageBucket:"e-cell-tec.firebasestorage.app",messagingSenderId:"839546506910",appId:"1:839546506910:web:60b30dccb2ff5282faf58f",measurementId:"G-HL745577M2"};

const $=s=>document.querySelector(s), app=$('#app');
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>`&#${c.charCodeAt(0)};`);
const img=u=>/^https:\/\//.test(u||'')?`<img loading="lazy" alt="" src="${esc(u)}">`:'';
const toast=m=>{$('#toast').textContent=m;setTimeout(()=>$('#toast').textContent='',4000)};
$('#theme').onclick=()=>document.documentElement.classList.toggle('light');
if(firebaseConfig.apiKey==='PASTE'){app.textContent='index.html madhe firebaseConfig paste kara.';throw 0}
const fb=initializeApp(firebaseConfig),auth=A.getAuth(fb),db=F.getFirestore(fb);
let user=null,role=null,cam=null;
const C=(...p)=>F.collection(db,...p), D=(...p)=>F.doc(db,...p);
const list=async q=>(await F.getDocs(q)).docs.map(d=>({id:d.id,...d.data()}));
const events=()=>list(role?C('events'):F.query(C('events'),F.where('status','in',['upcoming','past'])));
const login=()=>A.signInWithPopup(auth,new A.GoogleAuthProvider()).catch(e=>toast(e.message));
$('#auth').onclick=()=>user?A.signOut(auth):login();
const field=(n,l,type='text',req=true)=>`<label>${l}<input name="${n}" type="${type}" maxlength="500" ${req?'required':''}></label>`;
const onSubmit=(id,fn)=>$(id).onsubmit=async e=>{e.preventDefault();try{await fn(Object.fromEntries(new FormData(e.target)),e.target)}catch(x){toast(x.message)}};
const eventCard=e=>`<a class="card" style="text-decoration:none" href="#event/${esc(e.id)}">${img(e.banner)}<h3>${esc(e.title)}</h3><div class="mu">${esc(e.date?.replace('T',' '))}<br>${esc(e.venue)}</div></a>`;
const cards=(a,empty)=>a.length?`<div class="grid">${a.map(eventCard).join('')}</div>`:`<p class="mu">${empty}</p>`;
const info=a=>a.map(([t,d,u])=>`<details><summary>${t}</summary><p>${d}</p>${u?`<a href="${u}" target="_blank" rel="noopener">Official website</a>`:''}</details>`).join('');

const pages={
async home(){
 const [ev,team]=await Promise.all([events(),list(C('team'))]);
 app.innerHTML=`<section class="hero"><h1>Your first venture starts on campus.</h1><p>Workshops, pitch nights, hackathons and mentors for students who want to build.</p><a class="btn" href="#events">Explore events</a></section>
 <h2>What we do</h2><div class="grid">${[['Events and workshops','Learn by building with founders.'],['Mentorship','Get honest feedback on your idea.'],['Incubation and funding','Find the right programme and prepare your pitch.']].map(x=>`<div class="card"><h3>${x[0]}</h3><p class="mu">${x[1]}</p></div>`).join('')}</div>
 <h2>Upcoming events</h2>${cards(ev.filter(e=>e.status==='upcoming'),'New events will appear here soon.')}
 <h2>Team</h2><div class="row">${team.sort((a,b)=>a.order-b.order).map(m=>`<div class="card">${img(m.photo)}<h3>${esc(m.name)}</h3><div class="mu">${esc(m.role)}</div></div>`).join('')||'<p class="mu">Team coming soon.</p>'}</div>`;
},
async events(){
 const ev=await events();
 app.innerHTML=`<h2>Events</h2><input id="q" placeholder="Search events" aria-label="Search events"><div id="l"></div>`;
 const draw=()=>{const m=ev.filter(e=>e.title.toLowerCase().includes($('#q').value.toLowerCase()));
  $('#l').innerHTML=['upcoming','past'].map(s=>`<h2>${s==='past'?'Past':'Upcoming'}</h2>${cards(m.filter(e=>e.status===s),'No events found.')}`).join('')};
 $('#q').oninput=draw;draw();
},
async event(id){
 const s=await F.getDoc(D('events',id)),e=s.data();if(!e)return app.textContent='Event not found.';
 const r=user?(await F.getDoc(D('events',id,'regs',user.uid))).data():null;
 app.innerHTML=`<div class="card">${img(e.banner)}<h1>${esc(e.title)}</h1><p>${esc(e.date?.replace('T',' '))} at ${esc(e.venue)}</p><p style="white-space:pre-line">${esc(e.desc)}</p></div><h2>${r?'Your ticket':'Register'}</h2><div id="box"></div><h3>Share this event</h3><div class="qr" id="share"></div>`;
 new QRCode($('#share'),{text:location.href,width:140,height:140});
 const box=$('#box');
 if(r){box.innerHTML=`<p>${esc(r.name)}, show this QR at the entry.</p><div class="qr" id="t"></div><p class="mu">Code: ${esc(id)}/${esc(user.uid)}</p>`;new QRCode($('#t'),{text:`${id}/${user.uid}`,width:200,height:200})}
 else if(e.status!=='upcoming')box.textContent='Registration is closed.';
 else if(!user){box.innerHTML='<button id="in">Sign in with Google to register</button>';$('#in').onclick=login}
 else{box.innerHTML=`<form id="f">${field('name','Name')}${field('phone','Phone','tel')}${field('college','College')}${field('year','Year')}${field('branch','Branch')}${field('why','Why do you want to attend?')}<button>Register</button></form>`;
  onSubmit('#f',async d=>{await F.setDoc(D('events',id,'regs',user.uid),{...d,uid:user.uid,email:user.email,checkedIn:false,at:F.serverTimestamp()});toast('Registered');render()})}
},
async hub(){
 app.innerHTML=`<h2>Funding guide</h2>${info([['Bootstrapping','Your own savings or revenue. You keep full ownership but grow slower.'],['Grants','Non-equity money with eligibility rules and reporting. Good for prototypes.'],['Angel investors','Individuals who invest early for equity. Bring a prototype and early users.'],['Venture capital','Large equity rounds for businesses that can scale fast.'],['Incubators and competitions','Mentors, space, prizes or seed support. A good first step for students.']])}
 <h2>Government schemes</h2><p class="mu">Check current eligibility on the official site before applying.</p>${info([['Startup India DPIIT recognition','Recognition that opens access to several startup benefits.','https://www.startupindia.gov.in'],['Startup India Seed Fund','Seed support through selected incubators.','https://seedfund.startupindia.gov.in'],['PM MUDRA Yojana','Loans for micro and small businesses.','https://www.mudra.org.in'],['Atal Innovation Mission','Incubation centres and innovation programmes.','https://aim.gov.in'],['Udyam registration','Official MSME registration.','https://udyamregistration.gov.in'],['Maharashtra State Innovation Society','State startup programmes.','https://msins.in']])}
 <h2>Incubators</h2>${info([['SINE, IIT Bombay','Technology business incubator in Mumbai.','https://sineiitb.org'],['Venture Center, Pune','Science and technology incubator.','https://www.venturecenter.co.in'],['T-Hub, Hyderabad','Startup innovation hub.','https://t-hub.co']])}`;
},
async contact(){
 app.innerHTML=`<h2>Contact us</h2>${user?`<form id="f">${field('name','Name')}${field('msg','Message')}<button>Send message</button></form>`:'<p>Sign in to send a message.</p>'}`;
 if(user)onSubmit('#f',async(d,f)=>{await F.addDoc(C('messages'),{...d,email:user.email,at:F.serverTimestamp()});f.reset();toast('Message sent')});
},
async admin(){
 if(!role)return app.innerHTML='<h1>403</h1><p>Only admins can open this page.</p>';
 const [ev,team,msgs]=await Promise.all([events(),list(C('team')),list(C('messages'))]);
 const opts=a=>a.map(x=>`<option value="${esc(x.id)}">${esc(x.title||x.name)}</option>`).join('');
 app.innerHTML=`<h2>Add or edit event</h2><form id="ef" class="card"><select name="id"><option value="">New event</option>${opts(ev)}</select>${field('title','Title')}${field('date','Date and time','datetime-local')}${field('venue','Venue')}${field('banner','Banner image link (https)','url',false)}<label>Description<textarea name="desc" rows="4"></textarea></label><select name="status"><option>draft</option><option>upcoming</option><option>past</option></select><button>Save event</button> <button type="button" class="alt" id="de">Delete</button></form>
 <h2>Registrations</h2><select id="rs"><option value="">Choose event</option>${opts(ev)}</select><button id="csv">Download CSV</button><div id="rl"></div>
 <h2>Check-in</h2><button id="scan">Start camera</button><div id="reader" style="max-width:360px"></div><form id="cf">${field('code','Or type ticket code')}<button>Check in</button></form>
 <h2>Team</h2><form id="tf" class="card">${field('name','Name')}${field('role','Role')}${field('photo','Photo link (https)','url',false)}${field('order','Order','number')}<button>Add member</button></form><select id="ts"><option value="">Choose member to remove</option>${opts(team)}</select>
 <h2>Messages</h2>${msgs.map(m=>`<div class="card"><b>${esc(m.name)}</b> ${esc(m.email)}<br>${esc(m.msg)}</div>`).join('')||'<p class="mu">No messages yet.</p>'}
 ${role==='superadmin'?`<h2>Manage access</h2><form id="af">${field('email','Gmail address','email')}<select name="role"><option>admin</option><option>superadmin</option></select><button>Give access</button> <button type="button" class="alt" id="rv">Revoke</button></form><button id="seed">Add demo data</button>`:''}`;
 const ef=$('#ef');
 ef.elements.id.onchange=()=>{const e=ev.find(x=>x.id===ef.elements.id.value)||{};['title','date','venue','banner','desc','status'].forEach(k=>ef.elements[k].value=e[k]||(k==='status'?'draft':''))};
 onSubmit('#ef',async({id,...d})=>{await(id?F.setDoc(D('events',id),d):F.addDoc(C('events'),d));toast('Saved');render()});
 $('#de').onclick=async()=>{const id=ef.elements.id.value;if(id&&$('#de').dataset.ok){await F.deleteDoc(D('events',id));render()}else if(id){$('#de').dataset.ok=1;$('#de').textContent='Tap again to delete'}};
 let regs=[];
 $('#rs').onchange=async e=>{regs=e.target.value?await list(C('events',e.target.value,'regs')):[];
  $('#rl').innerHTML=`<p>${regs.length} registered, ${regs.filter(r=>r.checkedIn).length} checked in</p>`+regs.map(r=>`<div class="card">${esc(r.name)} (${esc(r.email)}) ${esc(r.phone)} ${r.checkedIn?'✅':''}</div>`).join('')};
 $('#csv').onclick=()=>{const k=['name','email','phone','college','year','branch','why','checkedIn'];
  const q=v=>{let s=String(v??'');if(/^[=+\-@]/.test(s))s="'"+s;return `"${s.replace(/"/g,'""')}"`};
  const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([[k,...regs.map(r=>k.map(x=>r[x]))].map(r=>r.map(q).join(',')).join('\n')]));a.download='registrations.csv';a.click()};
 const check=async code=>{const [e,u]=code.trim().split('/');if(!e||!u)return toast('❌ Invalid ticket');
  const ref=D('events',e,'regs',u),r=(await F.getDoc(ref)).data();
  if(!r)return toast('❌ Invalid ticket');if(r.checkedIn)return toast('⛔ Already used: '+r.name);
  await F.updateDoc(ref,{checkedIn:true,checkedInAt:F.serverTimestamp()});toast('✅ Welcome '+r.name)};
 let last='';
 $('#scan').onclick=()=>{if(cam)return;cam=new Html5Qrcode('reader');cam.start({facingMode:'environment'},{fps:8,qrbox:220},t=>{if(t!==last){last=t;check(t)}}).catch(x=>{cam=null;toast(String(x))})};
 onSubmit('#cf',d=>check(d.code));
 onSubmit('#tf',async d=>{await F.addDoc(C('team'),{...d,order:+d.order});render()});
 $('#ts').onchange=async e=>{if(e.target.value){await F.deleteDoc(D('team',e.target.value));toast('Member removed');render()}};
 if(role==='superadmin'){
  onSubmit('#af',async d=>{await F.setDoc(D('adminEmails',d.email.toLowerCase()),{role:d.role,addedBy:user.email});toast('Access given')});
  $('#rv').onclick=async()=>{const m=$('#af').elements.email.value.toLowerCase();if(!m||m===user.email)return toast('Enter another admin’s email');await F.deleteDoc(D('adminEmails',m));toast('Access revoked')};
  $('#seed').onclick=async()=>{const w=F.writeBatch(db);
   ['Idea validation workshop','Pitch competition','24-hour hackathon','Founder speaker session','Networking night','Startup bootcamp'].forEach((t,i)=>w.set(D('events','demo'+i),{title:t,date:`2027-0${i+2}-15T10:00`,venue:'College auditorium',desc:'Demo event. Edit it from the Admin page.',banner:'',status:'upcoming'}));
   [['Himanshu Bendale','Technical Head'],['Kunal Jarwal','Secretary'],['To be announced','President']].forEach((m,i)=>w.set(D('team','demo'+i),{name:m[0],role:m[1],photo:'',order:i}));
   await w.commit();toast('Demo data added');render()};
 }
}};
async function render(){
 if(cam){cam.stop().catch(()=>{});cam=null}
 const [p,id]=location.hash.slice(1).split('/');
 try{await (pages[p]||pages.home)(id)}catch(e){app.textContent='Could not load: '+e.message}
}
addEventListener('hashchange',render);
A.onAuthStateChanged(auth,async u=>{user=u;role=null;
 if(u)try{role=(await F.getDoc(D('adminEmails',u.email.toLowerCase()))).data()?.role||null}catch{}
 $('#auth').textContent=u?'Sign out':'Sign in';$('#adm').hidden=!role;render()});
</script>
</body>
</html>
__ECELL_END__
cat > firestore.rules <<'__ECELL_END__'
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function signed() { return request.auth != null && request.auth.token.email_verified == true; }
    function me() { return /databases/$(database)/documents/adminEmails/$(request.auth.token.email); }
    function admin() { return signed() && exists(me()); }
    function superadmin() { return admin() && get(me()).data.role == 'superadmin'; }
    match /adminEmails/{email} {
      allow get: if signed() && (request.auth.token.email == email || superadmin());
      allow list, write: if superadmin();
    }
    match /events/{id} {
      allow read: if resource.data.status in ['upcoming', 'past'] || admin();
      allow write: if admin();
      match /regs/{uid} {
        allow get: if (signed() && request.auth.uid == uid) || admin();
        allow list, update, delete: if admin();
        allow create: if signed() && request.auth.uid == uid
          && get(/databases/$(database)/documents/events/$(id)).data.status == 'upcoming'
          && request.resource.data.keys().hasOnly(['name','phone','college','year','branch','why','uid','email','checkedIn','at'])
          && request.resource.data.uid == uid
          && request.resource.data.email == request.auth.token.email
          && request.resource.data.checkedIn == false;
      }
    }
    match /team/{id} { allow read: if true; allow write: if admin(); }
    match /messages/{id} {
      allow create: if signed() && request.resource.data.email == request.auth.token.email
        && request.resource.data.keys().hasOnly(['name','msg','email','at'])
        && request.resource.data.msg.size() <= 500;
      allow read, delete: if admin();
    }
  }
}
__ECELL_END__
cat > firebase.json <<'__ECELL_END__'
{ "hosting": { "public": "public" }, "firestore": { "rules": "firestore.rules" } }
__ECELL_END__
cat > .firebaserc <<'__ECELL_END__'
{ "projects": { "default": "e-cell-tec" } }
__ECELL_END__
cat > .gitignore <<'__ECELL_END__'
*.zip
.firebase/
*.log
node_modules/
__ECELL_END__
cat > deploy.sh <<'__ECELL_END__'
#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
echo "== 1/4 GitHub push"
git add -A
git diff --cached --quiet || git commit -m "E-Cell website"
git push -u origin HEAD
echo "== 2/4 Firebase tools install"
command -v firebase >/dev/null || npm install -g firebase-tools
echo "== 3/4 Firebase login"
firebase login --no-localhost
echo "== 4/4 Deploy"
firebase deploy --only hosting,firestore:rules --project e-cell-tec
echo "Zala! https://e-cell-tec.web.app"
__ECELL_END__
cat > README.md <<'__ECELL_END__'
# E-Cell website

Live: https://e-cell-tec.web.app

## Console madhe ekdach (console.firebase.google.com/project/e-cell-tec)
1. Authentication → Get started → Google → Enable.
2. Firestore Database → Create database → `asia-south1` → production mode.
3. Firestore → Start collection `adminEmails` → Document ID = tumcha Gmail (lowercase) → field `role` = `superadmin`.

## Deploy (GitHub Codespaces)
Zip repo madhe upload kara, mg:

    unzip -o ecell-final.zip && bash deploy.sh

Login veli link ughda, Google account nivda, code terminal madhe paste kara.

## Pudhe badal kelyavar
    bash deploy.sh

## Site ughadlyavar
Sign in → Admin → Add demo data.
__ECELL_END__
echo "Files tayar zalya"
