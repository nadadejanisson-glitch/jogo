// Protótipo inicial: plataforma 2D com controles de toque.
const canvas = document.querySelector("#game");
const ctx = canvas.getContext("2d");
const scoreEl = document.querySelector("#score");
const message = document.querySelector("#message");
const W = 800, H = 450;
canvas.width = W; canvas.height = H;
const player = {x:55,y:330,w:30,h:40,vx:0,vy:0,onGround:false};
const platforms = [{x:0,y:400,w:800,h:50},{x:190,y:330,w:130,h:18},{x:390,y:270,w:140,h:18},{x:600,y:330,w:120,h:18}];
const coins = [{x:245,y:295,taken:false},{x:450,y:235,taken:false},{x:650,y:295,taken:false}];
const goal = {x:735,y:340,w:22,h:60};
const keys = {left:false,right:false,jump:false};
let score = 0, won = false;
function bind(id,key){const b=document.getElementById(id);const down=e=>{e.preventDefault();keys[key]=true};const up=e=>{e.preventDefault();keys[key]=false};b.addEventListener("pointerdown",down);["pointerup","pointercancel","pointerleave"].forEach(n=>b.addEventListener(n,up));}
bind("left","left");bind("right","right");bind("jump","jump");
addEventListener("keydown",e=>{if(e.key==="ArrowLeft"||e.key==="a")keys.left=true;if(e.key==="ArrowRight"||e.key==="d")keys.right=true;if(e.key===" "||e.key==="ArrowUp")keys.jump=true;});
addEventListener("keyup",e=>{if(e.key==="ArrowLeft"||e.key==="a")keys.left=false;if(e.key==="ArrowRight"||e.key==="d")keys.right=false;if(e.key===" "||e.key==="ArrowUp")keys.jump=false;});
function update(){
 if(!won){player.vx=(keys.right?4:0)-(keys.left?4:0);if(keys.jump&&player.onGround){player.vy=-11;player.onGround=false;}player.vy=Math.min(player.vy+0.55,12);player.x=Math.max(0,Math.min(W-player.w,player.x+player.vx));const oldY=player.y;player.y+=player.vy;player.onGround=false;
 for(const p of platforms){if(player.vy>=0&&oldY+player.h<=p.y&&player.y+player.h>=p.y&&player.x+player.w>p.x&&player.x<p.x+p.w){player.y=p.y-player.h;player.vy=0;player.onGround=true;}}
 for(const c of coins){if(!c.taken&&Math.hypot(player.x+15-c.x,player.y+20-c.y)<27){c.taken=true;score++;scoreEl.textContent="Moedas: "+score;}}
 if(player.y>H){player.x=55;player.y=330;player.vy=0;}
 if(player.x+player.w>goal.x&&player.y+player.h>goal.y){won=true;message.textContent="Você venceu! Moedas: "+score;}
 }
}
function draw(){ctx.clearRect(0,0,W,H);ctx.fillStyle="#8ed6ff";ctx.fillRect(0,0,W,H);ctx.fillStyle="#55a85b";for(const p of platforms)ctx.fillRect(p.x,p.y,p.w,p.h);ctx.fillStyle="#ffd84a";for(const c of coins){if(!c.taken){ctx.beginPath();ctx.arc(c.x,c.y,10,0,Math.PI*2);ctx.fill();}}ctx.fillStyle="#e94f64";ctx.fillRect(goal.x,goal.y,goal.w,goal.h);ctx.fillStyle="#fff";ctx.fillRect(goal.x+goal.w,goal.y,28,18);ctx.fillStyle="#244";ctx.fillRect(player.x,player.y,player.w,player.h);ctx.fillStyle="#fff";ctx.fillRect(player.x+18,player.y+9,5,5);}
function loop(){update();draw();requestAnimationFrame(loop)}loop();
