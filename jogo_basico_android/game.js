(()=>{'use strict';
const canvas=document.getElementById('game'),ctx=canvas.getContext('2d'),coinLabel=document.getElementById('coins'),status=document.getElementById('status');
const W=960,H=540;canvas.width=W;canvas.height=H;
const world={floor:460,goal:900};
let player,coins,score,won,keys={left:false,right:false,jump:false},camera=0;
const platforms=[{x:0,y:460,w:960,h:80},{x:210,y:380,w:130,h:18},{x:430,y:315,w:140,h:18},{x:660,y:385,w:120,h:18}];
function reset(){player={x:55,y:390,w:38,h:58,vx:0,vy:0,onGround:false};coins=[{x:270,y:345,taken:false},{x:495,y:280,taken:false},{x:715,y:350,taken:false},{x:850,y:420,taken:false}];score=0;won=false;camera=0;coinLabel.textContent='0';status.textContent='Chegue até a bandeira!';}
function bind(id,key){const el=document.getElementById(id);const down=e=>{e.preventDefault();keys[key]=true};const up=e=>{e.preventDefault();keys[key]=false};el.addEventListener('pointerdown',down);['pointerup','pointercancel','pointerleave'].forEach(t=>el.addEventListener(t,up));}
bind('left','left');bind('right','right');bind('jump','jump');document.getElementById('restart').addEventListener('click',reset);
addEventListener('keydown',e=>{if(['ArrowLeft','a','A'].includes(e.key))keys.left=true;if(['ArrowRight','d','D'].includes(e.key))keys.right=true;if([' ','ArrowUp','w','W'].includes(e.key))keys.jump=true;});
addEventListener('keyup',e=>{if(['ArrowLeft','a','A'].includes(e.key))keys.left=false;if(['ArrowRight','d','D'].includes(e.key))keys.right=false;if([' ','ArrowUp','w','W'].includes(e.key))keys.jump=false;});
function rect(x,y,w,h,c){ctx.fillStyle=c;ctx.fillRect(x-camera,y,w,h)}
function update(){if(!won){player.vx=(keys.right?4.3:0)-(keys.left?4.3:0);if(keys.jump&&player.onGround){player.vy=-12.5;player.onGround=false;}player.vy=Math.min(player.vy+.55,14);player.x=Math.max(0,Math.min(world.goal-player.w,player.x+player.vx));let oldY=player.y;player.y+=player.vy;player.onGround=false;
for(const p of platforms){if(player.x+player.w>p.x&&player.x<p.x+p.w&&oldY+player.h<=p.y&&player.y+player.h>=p.y&&player.vy>=0){player.y=p.y-player.h;player.vy=0;player.onGround=true;}}
if(player.y>H+80)reset();
for(const c of coins){if(!c.taken&&Math.abs((player.x+player.w/2)-c.x)<28&&Math.abs((player.y+player.h/2)-c.y)<35){c.taken=true;score++;coinLabel.textContent=score;}}
if(player.x>world.goal-55){won=true;status.textContent='Você venceu! 🎉';}
camera=Math.max(0,Math.min(world.goal-W+100,player.x-250));}}
function draw(){ctx.clearRect(0,0,W,H);let sky=ctx.createLinearGradient(0,0,0,H);sky.addColorStop(0,'#77caff');sky.addColorStop(1,'#d8f4ff');ctx.fillStyle=sky;ctx.fillRect(0,0,W,H);
ctx.fillStyle='#69b77b';for(let i=0;i<9;i++){let x=i*150-camera*.35;ctx.beginPath();ctx.arc(x+40,390,75,Math.PI,0);ctx.fill();}
for(const p of platforms){rect(p.x,p.y,p.w,p.h,'#80512e');rect(p.x,p.y,p.w,9,'#38a34a');}
for(const c of coins){if(!c.taken){ctx.fillStyle='#ffd83d';ctx.beginPath();ctx.arc(c.x-camera,c.y,13,0,Math.PI*2);ctx.fill();ctx.strokeStyle='#d48a00';ctx.lineWidth=4;ctx.stroke();}}
rect(world.goal,365,9,95,'#f4f4f4');ctx.fillStyle='#ff4b5c';ctx.beginPath();ctx.moveTo(world.goal+9-camera,365);ctx.lineTo(world.goal+75-camera,385);ctx.lineTo(world.goal+9-camera,405);ctx.fill();
rect(player.x,player.y,player.w,player.h,'#1458c8');rect(player.x+7,player.y+8,24,15,'#ffd6a0');rect(player.x+25,player.y+25,8,24,'#a9dcff');rect(player.x+player.w,player.y+25,34,5,'#31aaff');
if(won){ctx.fillStyle='rgba(10,20,40,.72)';ctx.fillRect(0,0,W,H);ctx.fillStyle='white';ctx.textAlign='center';ctx.font='bold 48px system-ui';ctx.fillText('FASE CONCLUÍDA!',W/2,H/2);ctx.font='24px system-ui';ctx.fillText('Toque em Reiniciar para jogar novamente',W/2,H/2+45);}}
function loop(){update();draw();requestAnimationFrame(loop)}reset();loop();
})();