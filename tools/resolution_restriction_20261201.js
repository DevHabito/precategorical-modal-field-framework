"use strict";

const {
  randomStream, pairs, triples, mean, matrix, permutation, generatedOrder,
  minkowskiOrder, motifCounts, inspectIntervals,
} = require("./matched_density_intervals_20261201.js");
const calibration = require("../docs/physics_bridge/MATCHED_DENSITY_INTERVAL_RESULTS_20261201.json");

const config = {
  parentSize: 512, retainedSizes: [128, 256], intervals: [8, 16, 32],
  parents: 64, bootstrapReplicates: 2000,
  parentSeed: 6612397, selectionSeed: 5728301, freshSeed: 4084183, bootstrapSeed: 9976531,
};

function check(condition, message) {
  if (!condition) throw new Error(message);
}

function closure(bonds) {
  const result = bonds.map(row => row.slice());
  for (let j = 0; j < result.length; j++) {
    for (let i = 0; i < j; i++) {
      if (!result[i][j]) continue;
      for (let k = j + 1; k < result.length; k++) result[i][k] |= result[j][k];
    }
  }
  return result;
}

function restrict(order, vertices) {
  return vertices.map(i => Uint8Array.from(vertices, j => order[i][j]));
}

function lostPairs(inherited, reconstructed) {
  let lost = 0;
  for (let i = 0; i < inherited.length; i++) {
    for (let j = i + 1; j < inherited.length; j++) {
      const difference = inherited[i][j] - reconstructed[i][j];
      check(difference >= 0, "closure added a relation absent from the parent");
      lost += difference;
    }
  }
  return lost;
}

function checkClosure() {
  const path = matrix(3);
  path[0][1] = 1;
  path[1][2] = 1;
  check(lostPairs(restrict(closure(path), [0, 2]), closure(restrict(path, [0, 2]))) === 1,
    "three-node path witness");
}

function summary(order) {
  const n = order.length;
  const [pairCount, tripleCount] = motifCounts(order, Array.from({length: n}, (_, i) => i), n);
  const {bins, distribution} = inspectIntervals(order, config.intervals);
  check(distribution.reduce((sum, count) => sum + count, 0) === pairCount, "interval count identity");
  return {pairCount, pairFraction: pairCount / pairs(n), tripleFraction: tripleCount / triples(n),
    intervalCounts: config.intervals.map(k => bins[k].count)};
}

function average(rows) {
  return {
    pairFraction: mean(rows.map(x => x.pairFraction)),
    tripleFraction: mean(rows.map(x => x.tripleFraction)),
    meanIntervalCounts: config.intervals.map((_, i) => mean(rows.map(x => x.intervalCounts[i]))),
  };
}

function bootstrap(values, random) {
  const draws = Array.from({length: config.bootstrapReplicates}, () => {
    let sum = 0;
    for (let i = 0; i < values.length; i++) sum += values[Math.floor(random() * values.length)];
    return sum / values.length;
  }).sort((a, b) => a - b);
  return [0.025, 0.975].map(p => draws[Math.floor(p * (draws.length - 1))]);
}

function run() {
  checkClosure();
  const calibrated = calibration.results.find(result => result.n === config.parentSize).models;
  const specifications = [
    {name: "minkowski"},
    {name: "fullRankings", generator: "rankings", p: 1},
    ...["percolation", "rankings"].map(name => ({
      name, generator: name, p: calibrated.find(model => model.model === name).calibration.p,
    })),
  ];
  return specifications.flatMap(({name, generator, p}, index) => {
    const parents = randomStream(config.parentSeed + 10000 * index);
    const selections = config.retainedSizes.map(n => randomStream(config.selectionSeed + n + 10000 * index));
    const results = config.retainedSizes.map(() => []);
    const generate = (n, random, bonds) =>
      generator ? generatedOrder(n, generator, p, random, bonds) : minkowskiOrder(n, random);
    for (let sample = 0; sample < config.parents; sample++) {
      let bonds = generator ? matrix(config.parentSize) : null;
      const parent = generate(config.parentSize, parents, bonds);
      if (!bonds) bonds = parent;
      else check(lostPairs(parent, closure(bonds)) === 0, "recorded parent closure disagrees");
      for (const [i, n] of config.retainedSizes.entries()) {
        const vertices = permutation(config.parentSize, selections[i]).slice(0, n).sort((a, b) => a - b);
        const inherited = restrict(parent, vertices);
        const reconstructed = closure(restrict(bonds, vertices));
        const lost = lostPairs(inherited, reconstructed);
        if (name === "minkowski" || name === "fullRankings") {
          check(lost === 0, "a transitive control lost surviving relations");
        }
        results[i].push({inherited: summary(inherited), reconstructed: summary(reconstructed), lost});
      }
    }
    return config.retainedSizes.map((n, i) => {
      const rows = results[i];
      const freshRandom = randomStream(config.freshSeed + n + 10000 * index);
      const fresh = Array.from({length: config.parents}, () => summary(generate(n, freshRandom, null)));
      const totalInherited = rows.reduce((sum, row) => sum + row.inherited.pairCount, 0);
      const totalLost = rows.reduce((sum, row) => sum + row.lost, 0);
      const differences = rows.map(row => row.lost / pairs(n));
      return {model: name, n, p: p ?? null, inherited: average(rows.map(r => r.inherited)),
        reconstructed: average(rows.map(r => r.reconstructed)), fresh: average(fresh),
        totalInherited, totalLost, pooledLostFraction: totalLost / totalInherited,
        pairFractionGap: mean(differences),
        pairFractionGapDescriptive95: bootstrap(differences, randomStream(config.bootstrapSeed + n + 10000 * index))};
    });
  });
}

console.log(JSON.stringify({config, results: run()}, null, 2));
