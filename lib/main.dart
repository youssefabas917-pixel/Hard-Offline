<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<title>حرب - أوفلاين</title>
<style>
*{margin:0;padding:0;box-sizing:border-box;-webkit-tap-highlight-color:transparent}
body{background:#0f1f0f;color:#fff;font-family:Arial;overflow:hidden}
#menu{position:fixed;inset:0;background:linear-gradient(#1a3a1a,#0a1a0a);display:flex;flex-direction:column;align-items:center;justify-content:center;gap:12px;z-index:10;padding:20px;text-align:center}
#menu h1{font-size:42px;color:#ffcc00;text-shadow:0 0 20px #ffcc00}
#menu p{opacity:.8}
.mapBtn{width:90%;max-width:320px;padding:14px;background:#2a2a2a;border:2px solid #555;border-radius:12px;color:#fff;font-size:18px;cursor:pointer}
.mapBtn.active{border-color:#ffcc00;background:#3a3400}
.weaponRow{display:flex;flex-wrap:wrap;gap:6px;justify-content:center;max-width:340px}
.weaponRow span{background:#222;border:1px solid #444;padding:5px 8px;border-radius:8px;font-size:12px}
#start{padding:16px 50px;background:#ffcc00;color:#000;border:none;border-radius:12px;font-size:22px;font-weight:bold;cursor:pointer;margin-top:10px}
#hud{position:fixed;top:0;left:0;right:0;padding:8px;display:none;justify-content:space-between;z-index:5;font-weight:bold;background:rgba(0,0,0,.5);font-size:14px}
#game{width:100vw;height:100vh;background:#2d5a2d;display:none}
#joy{position:fixed;bottom:20px;right:20px;width:110px;height:110px;background:rgba(255,255,255,.15);border-radius:50%;border:2px solid rgba(255,255,255,.4);display:none;z-index:6}
#knob{position:absolute;width:50px;height:50px;background:#fff;border-radius:50%;left:30px;top:30px}
#fire{position:fixed;bottom:35px;left:25px;width:80px;height:80px;background:#e53935;border-radius:50%;border:none;color:#fff;font-size:18px;font-weight:bold;display:none;z-index:6}
#pick{position:fixed;bottom:130px;left:20px;padding:10px 16px;background:#ffcc00;color:#000;border:none;border-radius:10px;font-weight:bold;display:none;z-index:6}
#msg{position:fixed;top:45%;left:50%;transform:translate(-50%,-50%);font-size:28px;font-weight:bold;text-shadow:0 0 10px #000;display:none;z-index:7;text-align:center}
</style>
</head>
<body>

<div id="menu">
<h1>🔥 حرب أوفلاين 🔥</h1>
<p>نسخة مصغرة من ببجي - بدون نت - بدون اسكنات</p>
<p>اختار الخريطة:</p>
<button class="mapBtn active" onclick="selectMap('erangel',100,this)">🗺️ إرانغل - كبيرة - 100 لاعب</button>
<button class="mapBtn" onclick="selectMap('livik',50,this)">🌲 ليفيك - صغيرة - 50 لاعب</button>
<button class="mapBtn" onclick="selectMap('sanhok',50,this)">🏝️ سانهوك - متوسطة - 50 لاعب</button>
<p>الأسلحة:</p>
<div class="weaponRow"><span>M416</span><span>AKM</span><span>SCAR-L</span><span>M762</span><span>Kar98</span><span>AWM</span><span>M24</span><span>UMP45</span><span>UZI</span><span>S12K</span><span>DP-28</span><span>P92</span></div>
<p>إضافة صديق: العب على نفس الموبايل بالتناوب، أعلى كيلات يكسب</p>
<button id="start" onclick="startGame()">ابدأ الحرب ▶</button>
<p style="font-size:12px">تحرك بالزرار اللي تحت، واضرب بالزرار الأحمر</p>
</div>

<div id="hud"><span id="hp">❤️ 100</span><span id="alive">👥 100</span><span id="weapon">🔫 P92</span><span id="kills">💀 0</span></div>
<canvas id="game"></canvas>
<div id="joy"><div id="knob"></div></div>
<button id="fire" onclick="shoot()">🔥 ضرب</button>
<button id="pick" onclick="pickup()">خد السلاح</button>
<div id="msg"></div>

<script>
let map='erangel', total=100, playing=false;
let canvas=document.getElementById('game'), ctx=canvas.getContext('2d');
let player={x:500,y:500,hp:100,weapon:'P92',dmg:20,range:280,angle:0,kills:0};
let bots=[], loots=[], bullets=[], zone={x:500,y:500,r:800}, zoneTimer=0;
const weapons={P92:{dmg:20,range:280},M416:{dmg:32,range:420},AKM:{dmg:38,range:400},'SCAR-L':{dmg:30,range:410},M762:{dmg:40,range:390},Kar98:{dmg:75,range:600},AWM:{dmg:100,range:700},M24:{dmg:80,range:650},UMP45:{dmg:28,range:320},UZI:{dmg:25,range:280},S12K:{dmg:15,range:200},'DP-28':{dmg:45,range:450}};
function selectMap(m,n,btn){map=m;total=n;document.querySelectorAll('.mapBtn').forEach(b=>b.classList.remove('active'));btn.classList.add('active')}
function startGame(){
 document.getElementById('menu').style.display='none';
 document.getElementById('hud').style.display='flex';
 document.getElementById('joy').style.display='block';
 document.getElementById('fire').style.display='block';
 canvas.style.display='block'; canvas.width=innerWidth; canvas.height=innerHeight;
 bots=[]; loots=[]; bullets=[]; player.hp=100; player.kills=0; player.x=500; player.y=500; player.weapon='P92';
 let names=Object.keys(weapons);
 for(let i=0;i<total-1;i++){ bots.push({x:Math.random()*1200,y:Math.random()*1200,hp:100,weapon:names[Math.floor(Math.random()*names.length)],alive:true})}
 for(let i=0;i<60;i++){ let w=names[Math.floor(Math.random()*names.length)]; loots.push({x:Math.random()*1200,y:Math.random()*1200,weapon:w,taken:false})}
 playing=true; zone={x:600,y:600,r:800}; loop();
}
function loop(){
 if(!playing) return;
 // zone shrink
 zone.r=Math.max(120, zone.r-0.15);
 let dx=player.x-zone.x, dy=player.y-zone.y;
 if(Math.sqrt(dx*dx+dy*dy)>zone.r) player.hp-=0.15;
 // bots move random
 bots.forEach(b=>{ if(!b.alive) return; b.x+=(Math.random()-0.5)*2; b.y+=(Math.random()-0.5)*2;
  let d=Math.hypot(b.x-player.x,b.y-player.y);
  if(d<300 && Math.random()<0.02){ player.hp-=8; }
  if(d<100) b.hp-=2;
  if(b.hp<=0){ b.alive=false; player.kills++; }
 });
 // bullets
 bullets=bullets.filter(b=>{ b.x+=b.vx; b.y+=b.vy; b.life--; return b.life>0 });
 bullets.forEach(b=>{
   bots.forEach(bot=>{ if(bot.alive && Math.hypot(bot.x-b.x,bot.y-b.y)<22){ bot.hp-=player.dmg; if(bot.hp<=0){bot.alive=false; player.kills++; showMsg('قتلت واحد! 💀')} }});
 });
 if(player.hp<=0){ endGame(false); return; }
 let alive=bots.filter(b=>b.alive).length;
 if(alive==0){ endGame(true); return; }
 draw(); updateHUD();
 // nearest loot
 let near=loots.find(l=>!l.taken && Math.hypot(l.x-player.x,l.y-player.y)<35);
 document.getElementById('pick').style.display=near?'block':'none';
 document.getElementById('pick').textContent='خد '+ (near?near.weapon:'');
 requestAnimationFrame(loop);
}
function draw(){
 ctx.fillStyle= map=='livik'?'#2e7d32': map=='sanhok'?'#3a6b3a':'#4a7c3a';
 ctx.fillRect(0,0,canvas.width,canvas.height);
 let ox=canvas.width/2-player.x, oy=canvas.height/2-player.y;
 // zone
 ctx.beginPath(); ctx.arc(zone.x+ox,zone.y+oy,zone.r,0,Math.PI*2); ctx.strokeStyle='#fff'; ctx.lineWidth=3; ctx.stroke();
 ctx.fillStyle='rgba(0,100,255,.15)'; ctx.fill();
 // loots
 loots.forEach(l=>{ if(l.taken) return; ctx.fillStyle='#ffcc00'; ctx.fillRect(l.x+ox-12,l.y+oy-12,24,24); ctx.fillStyle='#000'; ctx.font='10px Arial'; ctx.fillText(l.weapon,l.x+ox-14,l.y+oy+4); });
 // bots
 bots.forEach(b=>{ if(!b.alive) return; ctx.fillStyle='#e53935'; ctx.beginPath(); ctx.arc(b.x+ox,b.y+oy,14,0,Math.PI*2); ctx.fill(); ctx.fillStyle='#fff'; ctx.font='11px Arial'; ctx.fillText(b.weapon,b.x+ox-15,b.y+oy-20); });
 // player
 ctx.fillStyle='#2196f3'; ctx.beginPath(); ctx.arc(canvas.width/2,canvas.height/2,16,0,Math.PI*2); ctx.fill();
 ctx.fillStyle='#fff'; ctx.font='bold 12px Arial'; ctx.fillText('انت',canvas.width/2-10,canvas.height/2-22);
}
function updateHUD(){
 document.getElementById('hp').textContent='❤️ '+Math.max(0,Math.floor(player.hp));
 document.getElementById('alive').textContent='👥 '+(bots.filter(b=>b.alive).length+1);
 document.getElementById('weapon').textContent='🔫 '+player.weapon;
 document.getElementById('kills').textContent='💀 '+player.kills;
}
function showMsg(t){ let m=document.getElementById('msg'); m.textContent=t; m.style.display='block'; setTimeout(()=>m.style.display='none',1200); }
function shoot(){
 let w=weapons[player.weapon]; player.dmg=w.dmg;
 // shoot at nearest bot in range
 let target=null, best=999;
 bots.forEach(b=>{ if(!b.alive) return; let d=Math.hypot(b.x-player.x,b.y-player.y); if(d<w.range && d<best){best=d; target=b;} });
 if(target){ bullets.push({x:player.x,y:player.y,vx:(target.x-player.x)/best*18,vy:(target.y-player.y)/best*18,life:30}); showMsg('طاخ! 🔫'); }
 else showMsg('مفيش حد قريب!');
}
function pickup(){
 let near=loots.find(l=>!l.taken && Math.hypot(l.x-player.x,l.y-player.y)<35);
 if(near){ near.taken=true; player.weapon=near.weapon; showMsg('اخدت '+near.weapon+' ✅'); }
}
function endGame(win){
 playing=false; showMsg(win?'🏆 كسبت الحرب! 🏆':'💀 مت... حاول تاني');
 setTimeout(()=>{ document.getElementById('menu').style.display='flex'; document.getElementById('hud').style.display='none'; document.getElementById('joy').style.display='none'; document.getElementById('fire').style.display='none'; canvas.style.display='none'; },2000);
}
// joystick
let joy=document.getElementById('joy'), knob=document.getElementById('knob'), dragging=false;
joy.addEventListener('touchstart',e=>dragging=true);
joy.addEventListener('touchmove',e=>{
 if(!dragging) return; let t=e.touches[0]; let r=joy.getBoundingClientRect();
 let dx=t.clientX-(r.left+55), dy=t.clientY-(r.top+55);
 dx=Math.max(-30,Math.min(30,dx)); dy=Math.max(-30,Math.min(30,dy));
 knob.style.left=(30+dx)+'px'; knob.style.top=(30+dy)+'px';
 player.x+=dx*1.2; player.y+=dy*1.2;
});
joy.addEventListener('touchend',()=>{dragging=false; knob.style.left='30px'; knob.style.top='30px';});
// keyboard
addEventListener('keydown',e=>{
 if(e.key=='w'||e.key=='W') player.y-=15; if(e.key=='s'||e.key=='S') player.y+=15;
 if(e.key=='a'||e.key=='A') player.x-=15; if(e.key=='d'||e.key=='D') player.x+=15;
 if(e.key==' ') shoot();
});
</script>
</body>
</html>