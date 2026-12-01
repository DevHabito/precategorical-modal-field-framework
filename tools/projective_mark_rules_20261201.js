"use strict";

const {
  randomStream, pairs, triples, mean, matrix, permutation,
  minkowskiOrder, motifCounts, inspectIntervals,
} = require("./matched_density_intervals_20261201.js");

const config = {sizes: [256, 512], interiors: [8, 16, 32], parents: 64, seed: 5187193};
const momentTarget = 0.8 ** (1 / 4);
const fixedGap = 1 - Math.sqrt(momentTarget);
const uniformMax = (3 - Math.sqrt(12 * momentTarget - 3)) / 2;
const models = [
  {name: "minkowski", length: null},
  {name: "fixedGap", length: () => fixedGap, moment: (1 - fixedGap)**2},
  {name: "uniformLength", length: random => uniformMax * random(),
    moment: 1 - uniformMax + uniformMax**2 / 3},
];

function check(condition, description) {
  if (!condition) throw new Error(description);
}

function marks(n, random, length) {
  return Array.from({length: n}, () => Array.from({length: 4}, () => {
    const start = random();
    return {start, end: start + length(random)};
  })).sort((a, b) => a[0].start - b[0].start);
}

function orderFromMarks(events) {
  const order = matrix(events.length);
  for (let i = 0; i < events.length; i++) for (let j = i + 1; j < events.length; j++) {
    order[i][j] = Number(events[i].every((axis, k) => axis.end < events[j][k].start));
  }
  return order;
}

function checkMarkRule(model) {
  check(Math.abs(model.moment**4 / 8 - 0.1) < 1e-14, "analytic pair target");
  const random = randomStream(728591);
  const events = marks(64, random, model.length);
  const full = orderFromMarks(events);
  const retained = permutation(events.length, random).slice(0, 32).sort((a,b) => a-b);
  const reduced = orderFromMarks(retained.map(i => events[i]));
  for (let i = 0; i < full.length; i++) for (let j = i + 1; j < full.length; j++) {
    if (full[i][j]) for (let k = j + 1; k < full.length; k++) {
      check(!full[j][k] || full[i][k], "mark transitivity");
    }
  }
  for (let i = 0; i < retained.length; i++) for (let j = i + 1; j < retained.length; j++) {
    check(reduced[i][j] === full[retained[i]][retained[j]], "mark restriction consistency");
  }
}

function measure(order) {
  const n = order.length;
  const [pairCount, tripleCount] = motifCounts(order, Array.from({length:n}, (_, i) => i), n);
  const heights = new Uint16Array(n).fill(1);
  for (let i = 0; i < n; i++) for (let j = i + 1; j < n; j++) {
    if (order[i][j]) heights[j] = Math.max(heights[j], heights[i] + 1);
  }
  const {bins, distribution} = inspectIntervals(order, config.interiors);
  check(distribution.reduce((sum, value) => sum + value, 0) === pairCount, "interval count identity");
  return {pairs: pairCount / pairs(n), triples: tripleCount / triples(n), height: Math.max(...heights), bins};
}

function run() {
  for (const model of models) if (model.length) checkMarkRule(model);
  return config.sizes.flatMap(n => models.map((model, i) => {
    const random = randomStream(config.seed + 10000 * i + n);
    const parents = Array.from({length: config.parents}, () =>
      measure(model.length ? orderFromMarks(marks(n, random, model.length)) : minkowskiOrder(n, random)));
    if (model.name === "fixedGap") {
      check(parents.every(parent => parent.height <= Math.ceil(1 / fixedGap)), "fixed-gap chain bound");
    }
    return {n, model: model.name, pairFraction: mean(parents.map(p => p.pairs)),
      tripleFraction: mean(parents.map(p => p.triples)), meanHeight: mean(parents.map(p => p.height)),
      bins: config.interiors.map(size => {
        const all = parents.map(p => p.bins[size]);
        const eligible = all.filter(b => b.count > 0);
        return {size, eligible: eligible.length, meanCount: mean(all.map(b => b.count)),
          pairFraction: mean(eligible.map(b => b.pairSum / b.count)),
          tripleFraction: mean(eligible.map(b => b.tripleSum / b.count))};
      })};
  }));
}

console.log(JSON.stringify({config, fixedGap, uniformMax, results: run()}, null, 2));
