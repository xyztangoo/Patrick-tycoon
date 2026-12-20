// Deterministic economy simulation of an average BRAINROT TYCOON player.
// Usage: node tools/econ_sim.js [seeds=15] [hours=10] [--verbose]
'use strict';
const fs = require('fs');
const path = require('path');
const DATA = path.join(__dirname, '..', 'data');
const load = f => JSON.parse(fs.readFileSync(path.join(DATA, f), 'utf8'));
const BR = load('brainrots.json'), UP = load('upgrades.json'), RB = load('rebirth.json'), MU = load('mutations.json');
const RARITY = ['Common', 'Rare', 'Epic', 'Legendary', 'Mythic', 'Secret'];
const TIER_MULT = MU.tierMults;
const mutMult = m => m ? MU.mutations.find(x => x.id === m).mult : 1;
const CFG = {
  startCash: 60, baseInterval: 4.0, minInterval: 1.5, offerWindow: 3.5, sellRatio: 0.5,
  collectEvery: 20, basePedestals: 10, maxPedestals: 36, floorPedestals: 12, vipPedestals: 3, vipMult: 2, gardenMult: 1.10, tick: 0.25, upgradeSaveSeconds: 30, maxSwapPayback: 120,
};
const SNAP_MIN = [1, 3, 5, 10, 15, 30, 45, 60, 90, 120, 180];

function rng(seed) { // mulberry32
  let a = seed >>> 0;
  return () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}
const fmt = v => { if (v < 1000) return v.toFixed(v < 10 ? 1 : 0); const s = ['K', 'M', 'B', 'T', 'Qa', 'Qi', 'Sx']; let i = -1; while (v >= 1000 && i < s.length - 1) { v /= 1000; i++; } return v.toFixed(v < 100 ? 1 : 0) + s[i]; };
const rebirthCost = n => RB.baseCost * Math.pow(RB.growth, n);

function simulate(seed, hours) {
  const rand = rng(seed);
  const end = hours * 3600;
  let t = 0, cash = CFG.startCash, bank = 0, earned = 0, rebirths = 0, nextUp = 0;
  let upgrades = []; // owned upgrade ids this run
  let ped = []; // {def, tier, mut, paid}
  const dex = new Set(); // survives rebirth
  let nextOffer = 0, nextCollect = CFG.collectEvery;
  let bestRarity = -1, bestEver = -1;
  const ms = {}; // milestones in minutes
  const snaps = {};
  const stats = { offers: 0 };
  const upById = new Map(UP.map(u => [u.id, u]));
  const owned = new Set();

  const eff = () => {
    let slots = CFG.basePedestals, interval = CFG.baseInterval, luck = 1, bm = 1, extra = 0, vip = 0;
    for (const id of owned) {
      const u = upById.get(id);
      if (u.type === 'pedestals') slots += u.value;
      else if (u.type === 'portal_speed') interval *= u.value;
      else if (u.type === 'portal_luck') luck *= u.value;
      else if (u.type === 'bank_mult') bm *= u.value;
      else if (u.type === 'zone' && u.value === 1) bm *= CFG.gardenMult;
      else if (u.type === 'zone' && u.value === 2) extra += CFG.floorPedestals;
      else if (u.type === 'zone' && u.value === 3) vip = CFG.vipPedestals;
    }
    return { slots: Math.min(slots, CFG.maxPedestals) + extra, interval: Math.max(interval, CFG.minInterval), luck, bm, vip };
  };
  let E = eff();
  const rebMult = () => Math.pow(RB.multiplier, rebirths);
  const pedIncome = p => p.def.income * TIER_MULT[p.tier] * mutMult(p.mut);
  // VIP pedestals: the best Mythic/Secret brainrots earn vipMult (only rarity >= 4 may stand there).
  const vipBonus = () => { if (!E.vip) return 0; const v = ped.filter(p => p.def.rarity >= 4).map(pedIncome).sort((a, b) => b - a).slice(0, E.vip); return v.reduce((a, b) => a + b, 0) * (CFG.vipMult - 1); };
  const income = () => (ped.reduce((s, p) => s + pedIncome(p), 0) + vipBonus()) * E.bm * rebMult() * (1 + MU.dexBonusPerEntry * dex.size);
  const pedPrice = p => p.paid;
  let inc = 0;

  const mark = (k) => { if (ms[k] === undefined) ms[k] = t / 60; };
  const merge = () => {
    let again = true;
    while (again) {
      again = false;
      for (let tier = 0; tier < 2 && !again; tier++) {
        const groups = new Map();
        for (const p of ped) if (p.tier === tier) { if (!groups.has(p.def.id)) groups.set(p.def.id, []); groups.get(p.def.id).push(p); }
        for (const [, g] of groups) if (g.length >= 3) {
          const rem = new Set(g.slice(0, 3));
          ped = ped.filter(p => !rem.has(p));
          ped.push({ def: g[0].def, tier: tier + 1, mut: [...rem].reduce((b, p) => mutMult(p.mut) > mutMult(b) ? p.mut : b, 0), paid: [...rem].reduce((a, p) => a + p.paid, 0) });
          mark('merge' + (tier + 1) + 'Min');
          again = true; break;
        }
      }
    }
  };
  const world = () => { let w = 1; RB.worldRebirths.forEach((n, i) => { if (rebirths >= n) w = i + 1; }); return w; };
  const rollOffer = () => {
    const pool = BR.filter(b => b.world <= world());
    let tot = 0; const w = pool.map(b => { const x = b.weight * (b.rarity >= 1 ? E.luck : 1); tot += x; return x; });
    let r = rand() * tot;
    let def = pool[pool.length - 1];
    for (let i = 0; i < pool.length; i++) { r -= w[i]; if (r <= 0) { def = pool[i]; break; } }
    let m = rand(), mut = 0;
    for (const x of MU.mutations) { if (m < x.chance) { mut = x.id; break; } m -= x.chance; }
    return { def, mut };
  };
  const tryBuy = offer => {
    const def = offer.def, mm = mutMult(offer.mut), price = def.price * mm, gain = def.income * mm;
    // VIP pedestals only take Mythic/Secret (rarity >= 4), like FirstFreeSlot in Verse.
    const myth = ped.filter(p => p.def.rarity >= 4).length + (def.rarity >= 4 ? 1 : 0);
    const cap = E.slots + Math.min(E.vip, myth);
    if (ped.length < cap) { if (cash < price) return; }
    else {
      let wi = 0; for (let i = 1; i < ped.length; i++) if (pedIncome(ped[i]) < pedIncome(ped[wi])) wi = i;
      const worst = ped[wi];
      if (pedIncome(worst) >= gain) return;
      if (cash + CFG.sellRatio * pedPrice(worst) < price) return;
      // sensible player: skip swaps that pay back slower than 2 minutes
      if ((price - CFG.sellRatio * pedPrice(worst)) / (gain - pedIncome(worst)) > CFG.maxSwapPayback) return;
      cash += CFG.sellRatio * pedPrice(worst);
      ped.splice(wi, 1);
    }
    cash -= price; ped.push({ def, tier: 0, mut: offer.mut, paid: price }); dex.add(def.id);
    bestRarity = Math.max(bestRarity, def.rarity);
    if (def.rarity > bestEver) { bestEver = def.rarity; }
    mark('r' + def.rarity); if (def.world > 1) mark('w' + def.world + 'r' + def.rarity);
    merge();
  };
  const doRebirth = () => {
    rebirths++; mark('rebirth' + rebirths); if (world() >= 2) mark('world2'); if (world() >= 3) mark('world3');
    cash = CFG.startCash; bank = 0; earned = 0; ped = []; owned.clear(); nextUp = 0; E = eff();
  };

  let snapIdx = 0;
  while (t < end) {
    if (t >= nextOffer) { // portal offer
      stats.offers++;
      tryBuy(rollOffer());
      nextOffer = t + E.interval;
    }
    inc = income();
    bank += inc * CFG.tick;
    if (t >= nextCollect) {
      nextCollect += CFG.collectEvery;
      cash += bank; earned += bank; bank = 0;
      // upgrades: greedy, buy next in chain if affordable and cost <= 60 s of income (or nothing else to save for)
      for (;;) {
        const u = UP[nextUp];
        if (!u || cash < u.cost || u.cost > CFG.upgradeSaveSeconds * Math.max(income(), 1)) break;
        cash -= u.cost; owned.add(u.id); nextUp++; E = eff();
      }
      if (earned >= rebirthCost(rebirths)) doRebirth();
    }
    t += CFG.tick;
    while (snapIdx < SNAP_MIN.length && t >= SNAP_MIN[snapIdx] * 60) {
      snaps[SNAP_MIN[snapIdx]] = { cash, inc: income(), ped: ped.length, slots: E.slots, best: bestRarity, rebirths };
      snapIdx++;
    }
  }
  // expected time to first Secret from the end state (luck-adjusted)
  let tot = 0, sec = 0; for (const b of BR) { const x = b.weight * (b.rarity >= 1 ? E.luck : 1); tot += x; if (b.rarity === 5) sec += x; }
  const pSecretOffer = sec / tot;
  const secretHours = (1 / pSecretOffer) * E.interval / 3600;
  return { ms, snaps, secretHours, pSecretOffer, finalInterval: E.interval, finalLuck: E.luck, rebirths };
}

const median = a => { const s = a.filter(x => x !== undefined).sort((x, y) => x - y); return s.length ? s[Math.floor(s.length / 2)] : undefined; };
const args = process.argv.slice(2).filter(a => !a.startsWith('--'));
const seeds = parseInt(args[0] || '15', 10), hours = parseFloat(args[1] || '10');
const runs = []; for (let s = 1; s <= seeds; s++) runs.push(simulate(s * 7919, hours));

console.log(`BRAINROT TYCOON economy sim: ${seeds} seeds, ${hours} h, median values\n`);
console.log('min   cash      income/s   pedestals  best rarity   rebirths');
for (const m of SNAP_MIN) {
  const r = runs.map(x => x.snaps[m]).filter(Boolean);
  if (!r.length) continue;
  const med = k => median(r.map(x => x[k]));
  const b = med('best');
  console.log(String(m).padEnd(5), fmt(med('cash')).padEnd(9), fmt(med('inc')).padEnd(10), String(med('slots')).padEnd(10), (b < 0 ? '-' : RARITY[b]).padEnd(13), med('rebirths'));
}
const fm = v => v === undefined ? `not in ${hours} h` : (v >= 120 ? (v / 60).toFixed(2) + ' h' : v.toFixed(1) + ' min');
const mil = (label, key, target) => {
  const vals = runs.map(r => r.ms[key]);
  const found = vals.filter(v => v !== undefined).length;
  console.log(label.padEnd(18), fm(median(vals)).padEnd(14), `(${found}/${seeds} seeds)`.padEnd(14), target ? 'target ' + target : '');
};
console.log('\nMilestones (median):');
mil('first Rare', 'r1'); mil('first Epic', 'r2', '3-5 min'); mil('first Legendary', 'r3', '12-18 min');
mil('first Mythic', 'r4', '2-3 h'); mil('first Secret', 'r5', 'weeks');
mil('first Gold merge', 'merge1Min'); mil('first Diamond', 'merge2Min');
mil('WORLD 2 reached', 'world2', '3-5 h'); mil('WORLD 3 reached', 'world3', '8-15 h'); mil('first W2 Mythic', 'w2r4'); mil('first W3 Mythic', 'w3r4');
for (let i = 1; i <= 9; i++) mil('rebirth ' + i, 'rebirth' + i, i === 1 ? '45-60 min' : '');
const sh = median(runs.map(r => r.secretHours));
const r0 = runs[0];
console.log(`\nSecret: p per offer at end state = ${(median(runs.map(r => r.pSecretOffer)) * 100).toExponential(2)} %, interval ${r0.finalInterval.toFixed(2)} s, luck x${r0.finalLuck.toFixed(2)}`);
console.log(`Expected play time to first Secret offer: ${sh.toFixed(1)} h (= ${(sh / 1).toFixed(0)} h; at 1 h/day = ${(sh / 7).toFixed(1)} weeks)`);
