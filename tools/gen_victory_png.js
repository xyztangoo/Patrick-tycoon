// Generuje teksturę ekranu wygranej PILARS: niebieski gradient + korona na chmurce (obrys czarny + biały).
// Bez zależności: własny enkoder PNG (zlib z Node). Użycie: node gen_victory_png.js <wyjście.png> [szer] [wys] [tryb]
// tryb: "full" (gradient + logo) | "logo" (samo logo na przezroczystym tle)
'use strict';
const fs = require('fs');
const zlib = require('zlib');

const OUT = process.argv[2] || 'T_VictoryScreen.png';
const W = Number(process.argv[3] || 1024);
const H = Number(process.argv[4] || 576);
const MODE = process.argv[5] || 'full';

const S = Math.min(W / 1024, H / 576) * (MODE === 'logo' ? 1.6 : 1); // skala logo
const CYOFF = Number(process.argv[6] || 10); // przesunięcie korony w dół (jednostki logo)
const CX = W / 2, CY = H / 2 + (MODE === 'logo' ? 0 : CYOFF * S);

// ---------- kształty (współrzędne względem środka, y w dół, jednostki "logo") ----------
const crown = [[-118, 45], [118, 45], [138, -62], [64, -8], [0, -112], [-64, -8], [-138, -62]];
const crownTips = [[-138, -62, 15], [0, -112, 17], [138, -62, 15]]; // kulki na czubkach
const cloud = [[-128, 62, 50], [-62, 78, 58], [12, 70, 64], [84, 80, 56], [140, 62, 44], [40, 100, 46], [-30, 104, 44], [-96, 98, 38], [112, 98, 36]];

function segDist(px, py, ax, ay, bx, by) {
  const dx = bx - ax, dy = by - ay;
  const t = Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)));
  return Math.hypot(px - (ax + t * dx), py - (ay + t * dy));
}
function polySD(px, py, P) { // ujemne wewnątrz
  let d = Infinity, inside = false;
  for (let i = 0, j = P.length - 1; i < P.length; j = i++) {
    d = Math.min(d, segDist(px, py, P[j][0], P[j][1], P[i][0], P[i][1]));
    if (((P[i][1] > py) !== (P[j][1] > py)) && (px < (P[j][0] - P[i][0]) * (py - P[i][1]) / (P[j][1] - P[i][1]) + P[i][0])) inside = !inside;
  }
  return inside ? -d : d;
}
function circlesSD(px, py, C) {
  let d = Infinity;
  for (const [x, y, r] of C) d = Math.min(d, Math.hypot(px - x, py - y) - r);
  return d;
}
function crownSD(px, py) {
  let d = polySD(px, py, crown);
  d = Math.min(d, circlesSD(px, py, crownTips));
  return d;
}
const sm = (e0, e1, x) => { const t = Math.max(0, Math.min(1, (x - e0) / (e1 - e0))); return t * t * (3 - 2 * t); };
const mix = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t];

const BLACK = [10, 10, 14], WHITE = [255, 255, 255];
const YELLOW = [255, 212, 30], ORANGE = [247, 128, 30], GOLD_D = [235, 170, 20];
const CLOUD_W = [255, 255, 255], CLOUD_B = [168, 214, 255];
const TOP = [24, 160, 236], BOT = [6, 96, 255];

const px = Buffer.alloc(W * H * 4);
const AA = 1.2;
for (let y = 0; y < H; y++) {
  for (let x = 0; x < W; x++) {
    let col, alpha;
    if (MODE === 'full') { col = mix(TOP, BOT, y / (H - 1)); alpha = 255; }
    else { col = [0, 0, 0]; alpha = 0; }

    const lx = (x + 0.5 - CX) / S, ly = (y + 0.5 - CY) / S;
    const dCr = crownSD(lx, ly), dCl = circlesSD(lx, ly, cloud);
    const dAll = Math.min(dCr, dCl);
    const aa = AA / S;

    // zewnętrzny biały obrys (8) i czarny obrys (9)
    const outerWhite = 1 - sm(17 - aa, 17 + aa, dAll);
    const outerBlack = 1 - sm(9 - aa, 9 + aa, dAll);
    if (outerWhite > 0) {
      col = mix(col, WHITE, outerWhite);
      alpha = Math.max(alpha, Math.round(255 * outerWhite));
    }
    if (outerBlack > 0) col = mix(col, BLACK, outerBlack);

    // korona (za chmurą)
    const inCr = 1 - sm(-aa, aa, dCr);
    if (inCr > 0) {
      // cieniowanie: pomarańczowy pas po bokach i u dołu
      let c = YELLOW;
      const side = sm(70, 125, Math.abs(lx)) * sm(-60, 20, ly);
      c = mix(c, ORANGE, 0.75 * side);
      c = mix(c, GOLD_D, 0.5 * sm(10, 45, ly));
      const edge = sm(-7 - aa, -7 + aa, dCr); // czarna linia konturu wewnątrz
      col = mix(col, mix(c, BLACK, edge), inCr);
    }
    // chmura (z przodu)
    const inCl = 1 - sm(-aa, aa, dCl);
    if (inCl > 0) {
      let c = mix(CLOUD_W, CLOUD_B, sm(70, 135, ly));
      const edge = sm(-7 - aa, -7 + aa, dCl);
      col = mix(col, mix(c, BLACK, edge), inCl);
    }
    const i = (y * W + x) * 4;
    px[i] = Math.round(col[0]); px[i + 1] = Math.round(col[1]); px[i + 2] = Math.round(col[2]); px[i + 3] = alpha;
  }
}

// ---------- PNG ----------
const crcT = new Int32Array(256).map((_, n) => { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; return c; });
const crc = b => { let c = -1; for (const v of b) c = crcT[(c ^ v) & 255] ^ (c >>> 8); return (c ^ -1) >>> 0; };
const chunk = (t, d) => { const len = Buffer.alloc(4); len.writeUInt32BE(d.length); const td = Buffer.concat([Buffer.from(t), d]); const c = Buffer.alloc(4); c.writeUInt32BE(crc(td)); return Buffer.concat([len, td, c]); };
const raw = Buffer.alloc((W * 4 + 1) * H);
for (let y = 0; y < H; y++) { raw[y * (W * 4 + 1)] = 0; px.copy(raw, y * (W * 4 + 1) + 1, y * W * 4, (y + 1) * W * 4); }
const ihdr = Buffer.alloc(13); ihdr.writeUInt32BE(W, 0); ihdr.writeUInt32BE(H, 4); ihdr[8] = 8; ihdr[9] = 6; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
fs.writeFileSync(OUT, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ihdr), chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]));
console.log(`OK ${OUT} ${W}x${H} (${MODE})`);
