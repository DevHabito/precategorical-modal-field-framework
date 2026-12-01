"use strict";

// Post-test diagnostic. This uses latent marks and is not the order-only test.
const {randomStream, mean} = require("./matched_density_intervals_20261201.js");
const {uniformMax: a} = require("../docs/physics_bridge/PROJECTIVE_MARK_RULES_RESULTS_20261201.json");
const config = {measurement:256, probe:512, sizes:[8,16], batches:32, draws:65536, seed:989583};
const positive = x => Math.max(0,x);
const choose = (n,k) => {
  let c = 1;
  for (let i = 1; i <= k; i++) c *= (n-i+1)/i;
  return c;
};

function probeCDF(p, k) {
  let term = (1-p)**config.probe;
  let sum = term;
  for (let i = 1; i <= k; i++) {
    term *= (config.probe-i+1)*p/(i*(1-p));
    sum += term;
  }
  return Math.min(1,Math.max(0,sum));
}

function runBatch(random) {
  const totals = config.sizes.map(() => ({low:0,high:0,lowPairs:0,highPairs:0}));
  for (let i = 0; i < config.draws; i++) {
    let mass = 1;
    let motif = 2;
    for (let j = 0; j < 4; j++) {
      const w = random()-random()-a*random();
      if (w <= 0) { mass = 0; break; }
      const cap = Math.min(a,w);
      const area = cap*(w-cap/2);
      mass *= area/a;
      motif *= (w**4-2*positive(w-a)**4+positive(w-2*a)**4)/(24*area**2);
    }
    if (mass === 0) continue;
    for (let j = 0; j < config.sizes.length; j++) {
      const m = config.sizes[j];
      const weight = choose(config.measurement,m)*mass**m*(1-mass)**(config.measurement-m);
      const low = weight*probeCDF(mass,1.5*m);
      const high = weight*(1-probeCDF(mass,2.5*m-1));
      totals[j].low += low;
      totals[j].high += high;
      totals[j].lowPairs += low*motif;
      totals[j].highPairs += high*motif;
    }
  }
  return totals;
}

const random = randomStream(config.seed);
const batches = Array.from({length:config.batches}, () => runBatch(random));
const results = config.sizes.map((size,j) => {
  const t = batches.map(b => b[j]);
  const low = mean(t.map(x => x.lowPairs))/mean(t.map(x => x.low));
  const high = mean(t.map(x => x.highPairs))/mean(t.map(x => x.high));
  const difference = high-low;
  const influence = t.map(x =>
    (x.highPairs-high*x.high)/mean(t.map(y => y.high)) -
    (x.lowPairs-low*x.low)/mean(t.map(y => y.low)));
  const simulationSE = Math.sqrt(influence.reduce((s,x) => s+x*x,0) /
    ((t.length-1)*t.length));
  return {size,low,high,difference,simulationSE};
});
console.log(JSON.stringify({config,results},null,2));
