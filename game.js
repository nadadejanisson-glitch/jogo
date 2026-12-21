(()=>{"use strict";
const canvas=document.getElementById("game"),ctx=canvas.getContext("2d");
const W=1800,H=1100,keys=new Set(),held=new Set();
const player={x:250,y:520,hp:100,xp:0,face:{x:1,y:0},cool:0,flash:0};
let enemies=[],potions=[],ended=false,won=false,last=0,toast="Encontre os guardiões!";
const $=id=>document.getElementById(id);
function reset(){Object.assign(player,{x:250,y:520,hp:100,xp:0,face:{x:1,y:0},cool:0,flash:0});enemies=[{x:650,y:500,hp:3},{x:1020,y:320,hp:3},{x:1370,y:720,hp:4},{x:1550,y:420,hp:4}];potions=[{x:520,y:350},{x:1180,y:820},{x:920,y:220}];ended=false;won=false;toast="Encontre os guardiões!";hud();draw()}
function hud(){$("health").textContent=player.hp;$("xp").textContent=player.xp;$("remaining").textContent=enemies.filter(e=>e.hp>0).length;$("status").textContent=toast}
function attack(){if(ended||player.cool>0)return;player.cool=.42;let hit=false;for(const e of enemies){if(e.hp<=0)continue;const dx=e.x-(player.x+player.face.x*45),dy=e.y-(player.y+player.face.y*45);if(Math.hypot(dx,dy)<95){e.hp--;hit=true;if(e.hp<=0){player.xp+=25;toast="Guardião derrotado! +25 XP"}}}if(!hit)toast="Golpe no vazio!";hud()}
function move(dt){let x=(keys.has("ArrowRight")||keys.has("d")||held.has("right")?1:0)-(keys.has("ArrowLeft")||keys.has("a")||held.has("left")?1:0),y=(keys.has("ArrowDown")||keys.has("s")||held.has("down")?1:0)-(keys.has("ArrowUp")||keys.has("w")||held.has("up")?1:0),l=Math.hypot(x,y);if(l){x/=l;y/=l;player.face={x,y};player.x=Math.max(30,Math.min(W-30,player.x+x*235*dt));player.y=Math.max(100,Math.min(H-30,player.y+y*235*dt))}}
function update(dt){if(ended)return;player.cool=Math.max(0,player.cool-dt);player.flash=Math.max(0,player.flash-dt);move(dt);
for(const e of enemies){if(e.hp<=0)continue;let dx=player.x-e.x,dy=player.y-e.y,d=Math.hypot(dx,dy);if(d<350&&d>42){e.x+=dx/d*82*dt;e.y+=dy/d*82*dt}else if(d<=42&&player.flash<=0){player.hp=Math.max(0,player.hp-10);player.flash=.8;toast="Você foi atingido!";hud()}}
for(let i=potions.length-1;i>=0;i--)if(Math.hypot(player.x-potions[i].x,player.y-potions[i].y)<42){player.hp=Math.min(100,player.hp+30);potions.splice(i,1);toast="Poção coletada: +30 vida";hud()}
if(player.hp<=0){ended=true;toast="Fim de jogo — toque em Recomeçar."}if(enemies.every(e=>e.hp<=0)){ended=true;won=true;toast="Vitória! As ruínas estão livres."}hud()}
function draw(){const cx=Math.max(0,Math.min(W-960,player.x-480)),cy=Math.max(0,Math.min(H-540,player.y-270));ctx.clearRect(0,0,960,540);ctx.save();ctx.translate(-cx,-cy);ctx.fillStyle="#263a32";ctx.fillRect(0,0,W,H);
for(let x=0;x<W;x+=64)for(let y=0;y<H;y+=64){ctx.strokeStyle="#34483d";ctx.strokeRect(x,y,64,64)}
for(let i=0;i<18;i++){let x=(i*173+90)%W,y=(i*257+130)%H;ctx.fillStyle="#526056";ctx.fillRect(x,y,38,28);ctx.fillStyle="#718078";ctx.fillRect(x+4,y+4,30,5)}
ctx.fillStyle="#64748b";ctx.fillRect(1690,470,50,90);ctx.fillStyle="#38bdf8";ctx.fillRect(1704,482,22,42);
for(const p of potions){ctx.fillStyle="#22c55e";ctx.beginPath();ctx.arc(p.x,p.y,13,0,Math.PI*2);ctx.fill();ctx.fillStyle="#bbf7d0";ctx.fillRect(p.x-4,p.y-19,8,8)}
for(const e of enemies){if(e.hp<=0)continue;ctx.fillStyle="#991b1b";ctx.beginPath();ctx.arc(e.x,e.y,23,0,Math.PI*2);ctx.fill();ctx.fillStyle="#fecaca";ctx.fillRect(e.x-12,e.y-5,6,5);ctx.fillRect(e.x+6,e.y-5,6,5);ctx.fillStyle="#111827";ctx.fillRect(e.x-20,e.y-34,40,5);ctx.fillStyle="#ef4444";ctx.fillRect(e.x-20,e.y-34,40*e.hp/4,5)}
ctx.fillStyle=player.flash>0?"#fca5a5":"#2563eb";ctx.beginPath();ctx.arc(player.x,player.y,20,0,Math.PI*2);ctx.fill();ctx.fillStyle="#bfdbfe";ctx.fillRect(player.x-9,player.y-27,18,10);ctx.strokeStyle="#e0f2fe";ctx.lineWidth=5;ctx.beginPath();ctx.moveTo(player.x+player.face.x*13,player.y+player.face.y*13);ctx.lineTo(player.x+player.face.x*50,player.y+player.face.y*50);ctx.stroke();ctx.restore();
if(ended){ctx.fillStyle="#07111ddd";ctx.fillRect(0,0,960,540);ctx.textAlign="center";ctx.fillStyle="#fff";ctx.font="bold 34px system-ui";ctx.fillText(won?"VITÓRIA!":"FIM DE JOGO",480,245);ctx.font="20px system-ui";ctx.fillText(won?"Você libertou as ruínas!":"Tente novamente.",480,285);ctx.textAlign="left"}}
function frame(t){if(!last)last=t;let dt=Math.min((t-last)/1000,.04);last=t;update(dt);draw();if(!ended)requestAnimationFrame(frame)}
$("restart").addEventListener("click",()=>{reset();last=0;requestAnimationFrame(frame)});
$("attack").addEventListener("pointerdown",e=>{e.preventDefault();attack()});
window.addEventListener("keydown",e=>{let k=e.key.length===1?e.key.toLowerCase():e.key;if(["ArrowUp","ArrowDown","ArrowLeft","ArrowRight"," "].includes(e.key))e.preventDefault();keys.add(k);if(e.key===" "||k==="j")attack()});
window.addEventListener("keyup",e=>keys.delete(e.key.length===1?e.key.toLowerCase():e.key));
window.addEventListener("blur",()=>{keys.clear();held.clear()});
document.querySelectorAll("[data-dir]").forEach(b=>{const d=b.dataset.dir;b.addEventListener("pointerdown",e=>{e.preventDefault();b.setPointerCapture(e.pointerId);held.add(d)});["pointerup","pointercancel","lostpointercapture"].forEach(ev=>b.addEventListener(ev,()=>held.delete(d)))});
reset();requestAnimationFrame(frame);
})();