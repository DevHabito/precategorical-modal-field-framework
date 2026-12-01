"use strict";

const {randomStream, matrix, pairs, triples, motifCounts, mean} =
  require("./matched_density_intervals_20261201.js");
const {uniformMax: a} = require("../docs/physics_bridge/PROJECTIVE_MARK_RULES_RESULTS_20261201.json");
const config = {n: 512, parents: 64, sizes: [8, 16, 32], trials: 200000,
  widthMultipliers: [0.5, 2, 8], conditionalSeed: 916701, parentSeed: 946335};

const factorial = [1, 1, 2, 6, 24, 120, 720];
const positive = x => Math.max(0, x);
function area(w) {
  const cap = Math.min(a, w);
  return cap * (w - cap / 2);
}

function specifiedChain(w, k) {
  const coefficients = k === 2 ? [1, -2, 1] : [1, -3, 3, -1];
  const volume = coefficients.reduce((sum, coefficient, j) =>
    sum + coefficient * positive(w - j*a)**(2*k), 0) / factorial[2*k];
  return volume / area(w)**k;
}

function conditionalDraw(w, random) {
  while (true) {
    const start = random()*w;
    const length = random()*Math.min(a, w);
    if (start + length <= w) return [start, start + length];
  }
}

function conditionalExperiment() {
  const random = randomStream(config.conditionalSeed);
  return config.widthMultipliers.flatMap(scale => [2,3].map(k => {
    const w = scale*a;
    let success = 0;
    for (let trial = 0; trial < config.trials; trial++) {
      const draws = Array.from({length:k}, () => conditionalDraw(w, random));
      if (draws.every((draw, i) => i === 0 || draws[i-1][1] < draw[0])) success++;
    }
    const predicted = specifiedChain(w, k);
    const observed = success/config.trials;
    return {scale, k, predicted, observed, success,
      standardError: Math.sqrt(predicted*(1-predicted)/config.trials)};
  }));
}

function binomialMass(n, k, p) {
  let choose = 1;
  for (let j = 1; j <= k; j++) choose *= (n-j+1)/j;
  return choose * p**k * (1-p)**(n-k);
}

function sampleParent(random) {
  const {n, sizes} = config;
  const events = Array.from({length:n}, () => Array.from({length:4}, () => {
    const start = random();
    return {start, end: start + a*random()};
  })).sort((x,y) => x[0].start - y[0].start);
  const order = matrix(n);
  for (let i = 0; i < n; i++) for (let j = i+1; j < n; j++) {
    order[i][j] = Number(events[i].every((mark, k) => mark.end < events[j][k].start));
  }
  const bins = Object.fromEntries(sizes.map(size => [size,
    {count:0, predictedCount:0, pair:0, predictedPair:0, triple:0, predictedTriple:0}]));
  const vertices = new Uint16Array(n);
  for (let i = 0; i < n; i++) for (let j = i+1; j < n; j++) {
    if (!order[i][j]) continue;
    const widths = events[j].map((mark, k) => mark.start-events[i][k].end);
    const inside = widths.reduce((p,w) => p * area(w)/a, 1);
    for (const size of sizes) bins[size].predictedCount += binomialMass(n-2, size, inside);
    let m = 0;
    for (let k = i+1; k < j; k++) if (order[i][k] && order[k][j]) vertices[m++] = k;
    if (!bins[m]) continue;
    const bin = bins[m];
    const [p,t] = motifCounts(order, vertices, m);
    bin.count++;
    bin.pair += p/pairs(m);
    bin.triple += t/triples(m);
    bin.predictedPair += widths.reduce((value,w) => value*specifiedChain(w,2), 2);
    bin.predictedTriple += widths.reduce((value,w) => value*specifiedChain(w,3), 6);
  }
  return bins;
}

function parentExperiment() {
  const random = randomStream(config.parentSeed);
  const parents = Array.from({length:config.parents}, () => sampleParent(random));
  return config.sizes.map(size => {
    const bins = parents.map(parent => parent[size]);
    const count = mean(bins.map(bin => bin.count));
    const measure = (actual, predicted, denominator) => {
      const residuals = bins.map(bin => bin[actual]-bin[predicted]);
      const residual = mean(residuals);
      const se = Math.sqrt(residuals.reduce((s,x) => s+(x-residual)**2, 0) /
        ((residuals.length-1)*residuals.length));
      return {actual:mean(bins.map(b => b[actual]))/denominator,
        predicted:mean(bins.map(b => b[predicted]))/denominator,
        meanResidualTotal:residual, standardErrorTotal:se};
    };
    return {size, count:measure("count","predictedCount",1),
      pairs:measure("pair","predictedPair",count), triples:measure("triple","predictedTriple",count)};
  });
}

const narrowPairs = 2*specifiedChain(a/2,2)**4;
const narrowTriples = 6*specifiedChain(a/2,3)**4;
if (Math.abs(narrowPairs-1/648) > 1e-14 || Math.abs(narrowTriples-1/10935000) > 1e-14) {
  throw new Error("narrow-width identity");
}
console.log(JSON.stringify({config, a, narrowPairs, narrowTriples,
  conditioned: conditionalExperiment(), parents: parentExperiment()}, null, 2));
