const canvas = document.getElementById('stadium-confetti-canvas');
const ctx = canvas.getContext('2d');

let particles = [];
const colors = ['#FFDF00', '#F59E0B', '#38BDF8', '#10B981', '#FFFFFF', '#EF4444'];

function handleResize() {
  canvas.width = window.innerWidth;
  canvas.height = window.innerHeight;
}
window.addEventListener('resize', handleResize);
handleResize();

class ConfettiPiece {
  constructor(burst = false) {
    this.reset(burst);
  }
  reset(burst = false) {
    this.x = burst ? canvas.width * (0.2 + Math.random() * 0.6) : Math.random() * canvas.width;
    this.y = burst ? canvas.height * (0.3 + Math.random() * 0.4) : Math.random() * -60;
    this.size = Math.random() * 9 + 4;
    this.speedY = burst ? (Math.random() - 0.5) * 12 - 4 : Math.random() * 2 + 1;
    this.speedX = (Math.random() - 0.5) * (burst ? 10 : 2);
    this.color = colors[Math.floor(Math.random() * colors.length)];
    this.rotation = Math.random() * 360;
    this.rotationSpeed = (Math.random() - 0.5) * 5;
    this.gravity = burst ? 0.25 : 0;
  }
  update() {
    this.y += this.speedY;
    this.x += this.speedX;
    this.speedY += this.gravity;
    this.rotation += this.rotationSpeed;
    if (this.y > canvas.height + 20) {
      this.reset(false);
      this.gravity = 0;
    }
  }
  draw() {
    ctx.save();
    ctx.translate(this.x, this.y);
    ctx.rotate((this.rotation * Math.PI) / 180);
    ctx.fillStyle = this.color;
    ctx.fillRect(-this.size / 2, -this.size / 2, this.size, this.size * 0.65);
    ctx.restore();
  }
}

// Gentle ambient stadium flakes
for (let i = 0; i < 40; i++) {
  particles.push(new ConfettiPiece(false));
}

function animate() {
  ctx.clearRect(0, 0, canvas.width, canvas.height);
  particles.forEach(p => {
    p.update();
    p.draw();
  });
  requestAnimationFrame(animate);
}
animate();

// Trigger celebration explosion on interactive buttons
function triggerStadionConfettiExplosion() {
  for (let i = 0; i < 45; i++) {
    particles.push(new ConfettiPiece(true));
  }
  // Remove excess particles after 4 seconds
  setTimeout(() => {
    if (particles.length > 50) {
      particles.splice(40);
    }
  }, 4000);
}
