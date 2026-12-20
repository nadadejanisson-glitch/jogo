// Jogo plataforma 2D: lê o cenário produzido pela fábrica automática.
const canvas = document.querySelector("#game");
const ctx = canvas.getContext("2d");
const scoreEl = document.querySelector("#score");
const message = document.querySelector("#message");
const W = 800, H = 450;
canvas.width = W; canvas.height = H;
const level = window.LEVEL_DATA || {name:"Vale Verde",platforms:[[0,400,800,50],[190,330,130,18],[390,270,140,18],[600,330,120,18]],coins:[[245,295],[450,235],[650,295]],sky:"#8ed6ff",ground:"#55a85b"};
const platforms = level.platforms.map(([x,y,w,h])=>({x,y,w,h}));
const coins = level.coins.map(([x,y])=>({x,y,taken:false}));
const player = {x:55,y:330,w:30,h:40,vx:0,vy:0,onGround:false};
const goal = {x:735,y:340,w:22,h:60};
const keys = {left:false,right:false,jump:false};
let score=0, won=false;
message.textContent = "Fase: "+level.name+" — alcance a bandeira!";
function bind(id,key){const b=document.getElementById(id);const down=e=>{e.preventDefault();keys[key]=true};const up=e=>{e.preventDefault();keys[key]=false};b.addEventListener("pointerdown",down);["pointerup","pointercancel","pointerleave"].forEach(n=>b.addEventListener(n,up));}
bind("left","left");bind("right","right");bind("jump","jump");
addEventListener("keydown",e=>{if(["ArrowLeft","a","ArrowRight","d"," ","ArrowUp"].includes(e.key))e.preventDefault();if(e.key==="ArrowLeft"||e.key==="a")keys.left=true;if(e.key==="ArrowRight"||e.key==="d")keys.right=true;if(e.key===" "||e.key==="ArrowUp")keys.jump=true;});
addEventListener("keyup",e=>{if(e.key==="ArrowLeft"||e.key==="a")keys.left=false;if(e.key==="ArrowRight"||e.key==="d")keys.right=false;if(e.key===" "||e.key==="ArrowUp")keys.jump=false;});
function update(){
 if(won)return;
 player.vx=(keys.right?4:0)-(keys.left?4:0);
 if(keys.jump&&player.onGround){player.vy=-11;player.onGround=false;}
 player.vy=Math.min(player.vy+0.55,12);
 player.x=Math.max(0,Math.min(W-player.w,player.x+player.vx));
 const oldY=player.y;player.y+=player.vy;player.onGround=false;
 for(const p of platforms){if(player.vy>=0&&oldY+player.h<=p.y&&player.y+player.h>=p.y&&player.x+player.w>p.x&&player.x<p.x+p.w){player.y=p.y-player.h;player.vy=0;player.onGround=true;}}
 for(const c of coins){if(!c.taken&&Math.hypot(player.x+15-c.x,player.y+20-c.y)<27){c.taken=true;score++;scoreEl.textContent="Moedas: "+score;}}
 if(player.y>H){player.x=55;player.y=330;player.vy=0;}
 if(player.x+player.w>goal.x&&player.y+player.h>goal.y){won=true;message.textContent="Você venceu "+level.name+"! Moedas: "+score;}
}
function draw(){
 ctx.clearRect(0,0,W,H);ctx.fillStyle=level.sky;ctx.fillRect(0,0,W,H);
 ctx.fillStyle=level.ground;for(const p of platforms)ctx.fillRect(p.x,p.y,p.w,p.h);
 ctx.fillStyle="#ffd84a";for(const c of coins){if(!c.taken){ctx.beginPath();ctx.arc(c.x,c.y,10,0,Math.PI*2);ctx.fill();}}
 ctx.fillStyle="#e94f64";ctx.fillRect(goal.x,goal.y,goal.w,goal.h);ctx.fillStyle="#fff";ctx.fillRect(goal.x+goal.w,goal.y,28,18);
 ctx.fillStyle="#244";ctx.fillRect(player.x,player.y,player.w,player.h);ctx.fillStyle="#fff";ctx.fillRect(player.x+18,player.y+9,5,5);
}
function loop(){update();draw();requestAnimationFrame(loop)}loop();
