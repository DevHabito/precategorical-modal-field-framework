"use strict";

const config = Object.freeze({
  sizes: [256, 512],
  interiors: [8, 16, 32],
  calibrationParents: 24,
  testParents: 64,
  bisectionSteps: 17,
  target: 0.1,
  densityTolerance: 0.01,
  bootstrapReplicates: 2000,
  calibrationSeed: 717301,
  testSeed: 511053,
  bootstrapSeed: 365641,
});

function randomStream(seed) {
  return () => {
    seed = (seed + 0x6D2B79F5) | 0;
    let value = seed;
    value = Math.imul(value ^ (value >>> 15), value | 1);
    value ^= value + Math.imul(value ^ (value >>> 7), value | 61);
    return ((value ^ (value >>> 14)) >>> 0) / 4294967296;
  };
}

const pairs = n => n * (n - 1) / 2;
const triples = n => n * (n - 1) * (n - 2) / 6;
const mean = values => values.length ? values.reduce((sum, v) => sum + v, 0) / values.length : null;
const matrix = n => Array.from({length: n}, () => new Uint8Array(n));

function permutation(n, random) {
  const values = Array.from({length: n}, (_, index) => index);
  for (let i = n - 1; i > 0; i--) {
    const j = Math.floor(random() * (i + 1));
    [values[i], values[j]] = [values[j], values[i]];
  }
  return values;
}

function generatedOrder(n, model, p, random, directBonds = null) {
  const ranks = model === "rankings" ? Array.from({length: 3}, () => permutation(n, random)) : [];
  const order = matrix(n);
  for (let i = n - 2; i >= 0; i--) {
    for (let j = i + 1; j < n; j++) {
      // Draw even when a link is incompatible or implied, so calibration
      // reuses the same uniforms at all probabilities.
      const retained = random() < p;
      if (!retained || !ranks.every(rank => rank[i] < rank[j])) continue;
      if (directBonds) directBonds[i][j] = 1;
      if (order[i][j]) continue;
      order[i][j] = 1;
      for (let k = j + 1; k < n; k++) order[i][k] |= order[j][k];
    }
  }
  return order;
}

function minkowskiOrder(n, random) {
  const points = [];
  while (points.length < n) {
    const [t, x, y, z] = Array.from({length: 4}, () => 2 * random() - 1);
    if (x*x + y*y + z*z < (1 - Math.abs(t))**2) points.push([t, x, y, z]);
  }
  points.sort((a, b) => a[0] - b[0]);
  const order = matrix(n);
  for (let i = 0; i < n; i++) {
    const [t, x, y, z] = points[i];
    for (let j = i + 1; j < n; j++) {
      const [T, X, Y, Z] = points[j];
      order[i][j] = Number((T-t)**2 > (X-x)**2 + (Y-y)**2 + (Z-z)**2);
    }
  }
  return order;
}

function density(order) {
  let count = 0;
  for (const row of order) for (const value of row) count += value;
  return count / pairs(order.length);
}

function motifCounts(order, vertices, count) {
  let pairCount = 0;
  let tripleCount = 0;
  for (let j = 0; j < count; j++) {
    let before = 0;
    let after = 0;
    for (let i = 0; i < j; i++) before += order[vertices[i]][vertices[j]];
    for (let k = j + 1; k < count; k++) after += order[vertices[j]][vertices[k]];
    pairCount += before;
    tripleCount += before * after;
  }
  return [pairCount, tripleCount];
}

function inspectIntervals(order, sizes) {
  const bins = Object.fromEntries(sizes.map(m => [m, {count: 0, pairSum: 0, tripleSum: 0}]));
  const distribution = Array(order.length - 1).fill(0);
  const vertices = new Uint16Array(order.length);
  for (let i = 0; i < order.length - 1; i++) {
    for (let j = i + 1; j < order.length; j++) {
      if (!order[i][j]) continue;
      let count = 0;
      for (let k = i + 1; k < j; k++) if (order[i][k] && order[k][j]) vertices[count++] = k;
      distribution[count]++;
      const bin = bins[count];
      if (!bin) continue;
      const [pairCount, tripleCount] = motifCounts(order, vertices, count);
      bin.count++;
      bin.pairSum += pairCount / pairs(count);
      bin.tripleSum += tripleCount / triples(count);
    }
  }
  return {bins, distribution};
}

function requireCheck(condition, description) {
  if (!condition) throw new Error(description);
}

function checkMetrics() {
  const chain = matrix(6);
  for (let i = 0; i < 6; i++) for (let j = i + 1; j < 6; j++) chain[i][j] = 1;
  const {bins, distribution} = inspectIntervals(chain, [3]);
  requireCheck(density(chain) === 1 && distribution.join() === "5,4,3,2,1", "chain intervals");
  requireCheck(bins[3].count === 2 && bins[3].pairSum === 2 && bins[3].tripleSum === 2, "chain motifs");
  requireCheck(inspectIntervals(matrix(6), [3]).bins[3].count === 0, "antichain coverage");
  // A diamond with two incomparable interior vertices and one successor.
  const order = matrix(5);
  order[0].set([0, 1, 1, 1, 1]);
  order[1].set([0, 0, 0, 1, 1]);
  order[2].set([0, 0, 0, 1, 1]);
  order[3][4] = 1;
  const diamond = inspectIntervals(order, [3]).bins[3];
  requireCheck(diamond.count === 1 && diamond.pairSum === 2/3 && diamond.tripleSum === 0, "non-chain interior");
  for (const model of ["percolation", "rankings"]) {
    const low = generatedOrder(48, model, 0.2, randomStream(71));
    const high = generatedOrder(48, model, 0.8, randomStream(71));
    for (let i = 0; i < 48; i++) for (let j = i+1; j < 48; j++) {
      requireCheck(!low[i][j] || high[i][j], "monotone calibration");
      if (high[i][j]) for (let k = j+1; k < 48; k++) {
        requireCheck(!high[j][k] || high[i][k], "transitive closure");
      }
    }
  }
}

function calibrate(n, model, seed) {
  function evaluate(p) {
    const random = randomStream(seed);
    return mean(Array.from({length: config.calibrationParents},
      () => density(generatedOrder(n, model, p, random))));
  }
  requireCheck(evaluate(0) <= config.target && config.target <= evaluate(1), "calibration target outside bracket");
  let low = 0;
  let high = 1;
  for (let i = 0; i < config.bisectionSteps; i++) {
    const middle = (low + high) / 2;
    if (evaluate(middle) < config.target) low = middle;
    else high = middle;
  }
  const p = (low + high) / 2;
  return {p, calibrationDensity: evaluate(p)};
}

function contrast(test, reference, random) {
  if (!test.length || !reference.length) return null;
  function resample(values) {
    let total = 0;
    for (let i = 0; i < values.length; i++) total += values[Math.floor(random() * values.length)];
    return total / values.length;
  }
  const samples = Array.from({length: config.bootstrapReplicates}, () => resample(test) - resample(reference));
  samples.sort((a, b) => a - b);
  const quantile = p => samples[Math.floor(p * (samples.length - 1))];
  return {difference: mean(test) - mean(reference), descriptive95: [quantile(0.025), quantile(0.975)]};
}

function run() {
  checkMetrics();
  return config.sizes.map(n => {
    const models = ["minkowski", "percolation", "rankings"].map((model, index) => {
      const calibration = index ? calibrate(n, model, config.calibrationSeed + n + index * 10000) : null;
      const random = randomStream(config.testSeed + n + index * 10000);
      const parents = Array.from({length: config.testParents}, () => {
        const order = index ? generatedOrder(n, model, calibration.p, random) : minkowskiOrder(n, random);
        return {density: density(order), ...inspectIntervals(order, config.interiors)};
      });
      const globalDensity = mean(parents.map(parent => parent.density));
      const intervals = config.interiors.map(size => {
        const counts = parents.map(parent => parent.bins[size].count);
        const eligible = parents.map(parent => parent.bins[size]).filter(bin => bin.count > 0);
        const pairMeans = eligible.map(bin => bin.pairSum / bin.count);
        const tripleMeans = eligible.map(bin => bin.tripleSum / bin.count);
        return {size, parents: eligible.length, meanCount: mean(counts),
          pairFraction: mean(pairMeans), tripleFraction: mean(tripleMeans), pairMeans, tripleMeans};
      });
      const intervalHistogram = Array.from({length: n - 1}, (_, size) =>
        parents.reduce((total, parent) => total + parent.distribution[size], 0));
      return {model, calibration, globalDensity, intervals, intervalHistogram};
    });
    const [reference, ...candidates] = models;
    const random = randomStream(config.bootstrapSeed + n);
    for (const candidate of candidates) {
      candidate.densityMatched = Math.abs(candidate.globalDensity - reference.globalDensity) <= config.densityTolerance;
      for (const [i, bin] of candidate.intervals.entries()) {
        const control = reference.intervals[i];
        bin.coverageFlag = Math.min(bin.parents, control.parents) < 32 || bin.meanCount < control.meanCount / 2;
        bin.pairContrast = contrast(bin.pairMeans, control.pairMeans, random);
        bin.tripleContrast = contrast(bin.tripleMeans, control.tripleMeans, random);
      }
    }
    for (const model of models) for (const bin of model.intervals) {
      delete bin.pairMeans;
      delete bin.tripleMeans;
    }
    return {n, models};
  });
}

if (require.main === module) console.log(JSON.stringify({config, results: run()}, null, 2));

module.exports = {
  randomStream, pairs, triples, mean, matrix, permutation,
  generatedOrder, minkowskiOrder, motifCounts, inspectIntervals,
};
