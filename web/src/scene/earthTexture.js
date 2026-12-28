import * as THREE from 'three';

// Simplified coastline outlines in [longitude, latitude] degrees.
const CONTINENTS = [
  // North America
  [[-168, 65], [-155, 71], [-140, 70], [-125, 70], [-110, 68], [-95, 68], [-82, 63],
   [-78, 55], [-65, 50], [-55, 47], [-60, 43], [-70, 41], [-75, 35], [-81, 25],
   [-83, 29], [-90, 29], [-97, 26], [-97, 18], [-88, 16], [-83, 10], [-78, 8],
   [-82, 15], [-92, 15], [-105, 20], [-110, 24], [-117, 32], [-124, 40],
   [-125, 49], [-135, 57], [-150, 60], [-165, 60]],
  // South America
  [[-78, 9], [-70, 12], [-60, 10], [-50, 2], [-35, -6], [-38, -15], [-43, -23],
   [-48, -28], [-55, -35], [-63, -42], [-68, -55], [-74, -52], [-73, -40],
   [-71, -30], [-70, -18], [-76, -14], [-81, -5], [-80, 3]],
  // Africa
  [[-17, 15], [-10, 30], [0, 35], [10, 37], [20, 32], [32, 31], [35, 25], [43, 12],
   [51, 11], [41, -2], [40, -15], [35, -24], [25, -34], [18, -34], [12, -18],
   [9, -2], [3, 5], [-8, 5], [-16, 12]],
  // Europe
  [[-10, 36], [-9, 43], [-2, 43], [-5, 48], [2, 51], [8, 54], [10, 57], [5, 60],
   [12, 65], [20, 70], [30, 70], [40, 65], [45, 55], [40, 45], [30, 41],
   [24, 38], [16, 40], [12, 44], [5, 43], [-2, 37]],
  // Asia
  [[40, 65], [55, 70], [75, 73], [95, 75], [115, 73], [140, 70], [165, 68],
   [175, 65], [160, 60], [142, 54], [135, 43], [128, 38], [122, 31], [120, 22],
   [110, 20], [105, 10], [100, 5], [95, 15], [88, 22], [80, 8], [72, 20],
   [65, 25], [58, 25], [50, 30], [45, 38], [40, 45], [45, 55]],
  // Australia
  [[113, -22], [122, -17], [131, -12], [142, -11], [153, -25], [150, -37],
   [140, -38], [130, -32], [115, -34]],
  // Greenland
  [[-52, 60], [-42, 60], [-20, 70], [-22, 82], [-45, 83], [-60, 76], [-55, 66]],
];

const CITY_LIGHTS = [
  [-74, 40.7], [-118, 34], [-87, 41.8], [-99, 19.4], [-46.6, -23.5], [-58.4, -34.6],
  [-0.1, 51.5], [2.3, 48.8], [13.4, 52.5], [37.6, 55.7], [28.9, 41], [31.2, 30],
  [3.4, 6.5], [55.3, 25.2], [72.8, 19], [77.2, 28.6], [88.4, 22.5], [103.8, 1.3],
  [116.4, 39.9], [121.5, 31.2], [126.9, 37.5], [139.7, 35.7], [151.2, -33.8],
  [144.9, -37.8], [18.4, -33.9],
];

function project(lon, lat, w, h) {
  return [((lon + 180) / 360) * w, ((90 - lat) / 180) * h];
}

function tracePolygon(ctx, points, w, h) {
  ctx.beginPath();
  points.forEach(([lon, lat], i) => {
    const [x, y] = project(lon, lat, w, h);
    if (i === 0) ctx.moveTo(x, y);
    else ctx.lineTo(x, y);
  });
  ctx.closePath();
}

export function createEarthTexture() {
  const w = 2048;
  const h = 1024;
  const canvas = document.createElement('canvas');
  canvas.width = w;
  canvas.height = h;
  const ctx = canvas.getContext('2d');

  // Deep ocean gradient
  const ocean = ctx.createLinearGradient(0, 0, 0, h);
  ocean.addColorStop(0, '#07182e');
  ocean.addColorStop(0.5, '#08223c');
  ocean.addColorStop(1, '#07182e');
  ctx.fillStyle = ocean;
  ctx.fillRect(0, 0, w, h);

  // Subtle ocean latitude bands
  for (let i = 0; i < 60; i++) {
    const y = (i / 60) * h;
    ctx.fillStyle = `rgba(0, 229, 255, ${0.008 + Math.sin(i * 0.7) * 0.005})`;
    ctx.fillRect(0, y, w, 3);
  }

  // Lat / lon wireframe grid
  ctx.lineWidth = 1.2;
  ctx.strokeStyle = 'rgba(0, 229, 255, 0.13)';
  for (let lon = -180; lon <= 180; lon += 15) {
    const [x] = project(lon, 0, w, h);
    ctx.beginPath();
    ctx.moveTo(x, 0);
    ctx.lineTo(x, h);
    ctx.stroke();
  }
  for (let lat = -75; lat <= 75; lat += 15) {
    const [, y] = project(0, lat, w, h);
    ctx.beginPath();
    ctx.moveTo(0, y);
    ctx.lineTo(w, y);
    ctx.stroke();
  }

  // Continents with cyan neon coastline glow
  for (const poly of CONTINENTS) {
    ctx.save();
    tracePolygon(ctx, poly, w, h);
    const grad = ctx.createLinearGradient(0, 0, w, h);
    grad.addColorStop(0, 'rgba(0, 229, 255, 0.34)');
    grad.addColorStop(0.5, 'rgba(20, 130, 175, 0.42)');
    grad.addColorStop(1, 'rgba(139, 92, 246, 0.34)');
    ctx.fillStyle = grad;
    ctx.fill();
    ctx.shadowColor = '#00E5FF';
    ctx.shadowBlur = 18;
    ctx.strokeStyle = 'rgba(0, 229, 255, 0.9)';
    ctx.lineWidth = 3;
    ctx.stroke();
    ctx.restore();
  }

  // Antarctica ice band
  ctx.save();
  const [, antY] = project(0, -70, w, h);
  ctx.fillStyle = 'rgba(120, 220, 255, 0.22)';
  ctx.fillRect(0, antY, w, h - antY);
  ctx.strokeStyle = 'rgba(0, 229, 255, 0.6)';
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.moveTo(0, antY);
  ctx.lineTo(w, antY);
  ctx.stroke();
  ctx.restore();

  // Glowing city lights
  for (const [lon, lat] of CITY_LIGHTS) {
    const [x, y] = project(lon, lat, w, h);
    const glow = ctx.createRadialGradient(x, y, 0, x, y, 12);
    glow.addColorStop(0, 'rgba(255, 255, 255, 0.95)');
    glow.addColorStop(0.25, 'rgba(0, 229, 255, 0.6)');
    glow.addColorStop(1, 'rgba(0, 229, 255, 0)');
    ctx.fillStyle = glow;
    ctx.beginPath();
    ctx.arc(x, y, 12, 0, Math.PI * 2);
    ctx.fill();
  }

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  texture.anisotropy = 8;
  return texture;
}

export function createCloudTexture() {
  const w = 1024;
  const h = 512;
  const canvas = document.createElement('canvas');
  canvas.width = w;
  canvas.height = h;
  const ctx = canvas.getContext('2d');
  ctx.clearRect(0, 0, w, h);

  for (let i = 0; i < 160; i++) {
    const x = Math.random() * w;
    const y = 40 + Math.random() * (h - 80);
    const r = 14 + Math.random() * 52;
    const grad = ctx.createRadialGradient(x, y, 0, x, y, r);
    grad.addColorStop(0, 'rgba(220, 250, 255, 0.28)');
    grad.addColorStop(0.5, 'rgba(180, 235, 255, 0.10)');
    grad.addColorStop(1, 'rgba(180, 235, 255, 0)');
    ctx.fillStyle = grad;
    ctx.beginPath();
    ctx.ellipse(x, y, r * 1.8, r * 0.65, 0, 0, Math.PI * 2);
    ctx.fill();
  }

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  return texture;
}
