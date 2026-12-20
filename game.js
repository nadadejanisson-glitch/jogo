const canvas = document.getElementById("game");
const ctx = canvas.getContext("2d");
const scoreElement = document.getElementById("score");
const overlay = document.getElementById("overlay");
const overlayTitle = document.getElementById("overlay-title");
const overlayMessage = document.getElementById("overlay-message");
const startButton = document.getElementById("start-button");

const world = {
  width: 1800,
  gravity: 0.65,
  platforms: [
    { x: 0, y: 440, w: 430, h: 60 },
    { x: 500, y: 385, w: 220, h: 24 },
    { x: 790, y: 330, w: 210, h: 24 },
    { x: 1080, y: 385, w: 230, h: 24 },
    { x: 1390, y: 440, w: 410, h: 60 }
  ],
  coins: [
    { x: 180, y: 390, taken: false },
    { x: 580, y: 335, taken: false },
    { x: 870, y: 280, taken: false },
    { x: 1160, y: 335, taken: false },
    { x: 1510, y: 390, taken: false }
  ]
};

const player = { x: 55, y: 380, w: 34, h: 48, vx: 0, vy: 0, speed: 4.2, jump: 13, onGround: false };
const keys = { left: false, right: false };
let cameraX = 0;
let score = 0;
let running = false;
let won = false;
let animationId = 0;

function resetGame() {
  player.x = 55; player.y = 380; player.vx = 0; player.vy = 0;
  cameraX = 0; score = 0; won = false;
  world.coins.forEach(coin => coin.taken = false);
  scoreElement.textContent = score;
}

function startGame() {
  cancelAnimationFrame(animationId);
  resetGame();
  running = true;
  overlay.classList.add("hidden");
  loop();
}

function finishGame(success) {
  running = false;
  won = success;
  overlayTitle.textContent = success ? "Você venceu! 🎉" : "Fim de jogo!";
  overlayMessage.textContent = success
    ? "Você chegou à bandeira! Que aventura incrível."
    : "Não desista. Tente novamente e pegue mais moedas!";
  startButton.textContent = "Jogar novamente";
  overlay.classList.remove("hidden");
}

function jump() {
  if (running && player.onGround) {
    player.vy = -player.jump;
    player.onGround = false;
  }
}

function setControl(buttonId, keyName) {
  const button = document.getElementById(buttonId);
  const press = event => { event.preventDefault(); keys[keyName] = true; };
  const release = event => { event.preventDefault(); keys[keyName] = false; };
  button.addEventListener("pointerdown", press);
  button.addEventListener("pointerup", release);
  button.addEventListener("pointerleave", release);
  button.addEventListener("pointercancel", release);
}
setControl("left-button", "left");
setControl("right-button", "right");
document.getElementById("jump-button").addEventListener("pointerdown", event => { event.preventDefault(); jump(); });

window.addEventListener("keydown", event => {
  if (["ArrowLeft", "ArrowRight", "Space"].includes(event.code)) event.preventDefault();
  if (event.code === "ArrowLeft" || event.code === "KeyA") keys.left = true;
  if (event.code === "ArrowRight" || event.code === "KeyD") keys.right = true;
  if (event.code === "Space" || event.code === "ArrowUp" || event.code === "KeyW") jump();
});
window.addEventListener("keyup", event => {
  if (event.code === "ArrowLeft" || event.code === "KeyA") keys.left = false;
  if (event.code === "ArrowRight" || event.code === "KeyD") keys.right = false;
});
window.addEventListener("blur", () => { keys.left = false; keys.right = false; });

function overlaps(a, b) {
  return a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y;
}

function update() {
  player.vx = (keys.right ? player.speed : 0) - (keys.left ? player.speed : 0);
  player.x = Math.max(0, Math.min(world.width - player.w, player.x + player.vx));
  const previousBottom = player.y + player.h;
  player.vy += world.gravity;
  player.y += player.vy;
  player.onGround = false;

  for (const platform of world.platforms) {
    const crossedTop = previousBottom <= platform.y && player.y + player.h >= platform.y;
    const horizontalOverlap = player.x + player.w > platform.x && player.x < platform.x + platform.w;
    if (player.vy >= 0 && crossedTop && horizontalOverlap) {
      player.y = platform.y - player.h;
      player.vy = 0;
      player.onGround = true;
    }
  }

  for (const coin of world.coins) {
    if (!coin.taken && overlaps(player, { x: coin.x - 12, y: coin.y - 12, w: 24, h: 24 })) {
      coin.taken = true;
      score += 1;
      scoreElement.textContent = score;
    }
  }

  cameraX = Math.max(0, Math.min(world.width - canvas.width, player.x - canvas.width * 0.35));
  if (player.y > canvas.height + 100) finishGame(false);
  if (player.x > 1700) finishGame(true);
}

function drawBackground() {
  const sky = ctx.createLinearGradient(0, 0, 0, canvas.height);
  sky.addColorStop(0, "#38bdf8");
  sky.addColorStop(1, "#dbeafe");
  ctx.fillStyle = sky;
  ctx.fillRect(0, 0, canvas.width, canvas.height);

  ctx.fillStyle = "#ffffff88";
  for (let i = 0; i < 6; i++) {
    const x = ((i * 210 - cameraX * 0.25) % 1100 + 1100) % 1100 - 80;
    ctx.beginPath(); ctx.arc(x, 95 + (i % 2) * 45, 24, 0, Math.PI * 2);
    ctx.arc(x + 28, 90 + (i % 2) * 45, 31, 0, Math.PI * 2);
    ctx.arc(x + 60, 98 + (i % 2) * 45, 22, 0, Math.PI * 2); ctx.fill();
  }
}

function draw() {
  drawBackground();
  ctx.save();
  ctx.translate(-cameraX, 0);

  for (const platform of world.platforms) {
    ctx.fillStyle = "#854d0e";
    ctx.fillRect(platform.x, platform.y, platform.w, platform.h);
    ctx.fillStyle = "#22c55e";
    ctx.fillRect(platform.x, platform.y, platform.w, 9);
  }

  for (const coin of world.coins) {
    if (coin.taken) continue;
    ctx.fillStyle = "#facc15";
    ctx.beginPath(); ctx.arc(coin.x, coin.y, 11, 0, Math.PI * 2); ctx.fill();
    ctx.strokeStyle = "#fef3c7"; ctx.lineWidth = 3; ctx.stroke();
  }

  // Bandeira que marca a chegada.
  ctx.fillStyle = "#475569"; ctx.fillRect(1740, 340, 6, 100);
  ctx.fillStyle = "#f43f5e";
  ctx.beginPath(); ctx.moveTo(1746, 342); ctx.lineTo(1790, 355); ctx.lineTo(1746, 370); ctx.fill();

  // Personagem.
  ctx.fillStyle = "#1e40af";
  ctx.fillRect(player.x, player.y + 14, player.w, player.h - 14);
  ctx.fillStyle = "#fbbf24";
  ctx.fillRect(player.x + 5, player.y, player.w - 10, 22);
  ctx.fillStyle = "#0f172a";
  ctx.fillRect(player.x + 22, player.y + 7, 4, 4);

  ctx.restore();
  ctx.fillStyle = "#0f172a";
  ctx.font = "bold 16px system-ui";
  ctx.fillText("CHEGUE ATÉ A BANDEIRA!", 18, 28);
}

function loop() {
  if (!running) return;
  update();
  draw();
  if (running) animationId = requestAnimationFrame(loop);
}

startButton.addEventListener("click", startGame);
draw();