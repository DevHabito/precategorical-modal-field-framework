"use strict";

const {randomStream, matrix, pairs, permutation, motifCounts, minkowskiOrder} =
  require("./matched_density_intervals_20261201.js");
const {uniformMax: a} = require("../docs/physics_bridge/PROJECTIVE_MARK_RULES_RESULTS_20261201.json");
const curved = process.argv.includes("--curved");
const beta = 1;
const conformal = curved ? require("./conformal_diamond_control_20261201.js") : null;
const config = Object.freeze({endpoints:128, measurement:256, probe:512, parents:128,
  targetSizes:[8,16], seed:6094101, splitSeed:7569801, bootstrapSeed:3998151, replicates:4000,
  ...(process.argv.includes("--replicate") ? {parents:2048, targetSizes:[8],
    seed:15177001, splitSeed:23459003, bootstrapSeed:33410201, replicates:10000} : {}),
  ...(curved ? {parents:2048, targetSizes:[8], seed:56337733, splitSeed:84037621,
    bootstrapSeed:66733169, replicates:10000, beta} : {})});

function markOrder(n, random) {
  const events = Array.from({length:n}, () => Array.from({length:4}, () => {
    const start = random();
    return {start, end:start+a*random()};
  })).sort((x,y) => x[0].start-y[0].start);
  const order = matrix(n);
  for (let i = 0; i < n; i++) for (let j = i+1; j < n; j++) {
    order[i][j] = Number(events[i].every((mark,k) => mark.end < events[j][k].start));
  }
  return order;
}

function inspect(order, endpoints, measurement, probe, sizes) {
  const bins = Object.fromEntries(sizes.map(m => [m, [{n:0,pairs:0},{n:0,pairs:0}]]));
  const indices = new Uint16Array(measurement.length);
  for (let i = 0; i < endpoints.length; i++) for (let j = i+1; j < endpoints.length; j++) {
    const x = endpoints[i], y = endpoints[j];
    if (!order[x][y]) continue;
    let m = 0;
    for (const z of measurement) if (order[x][z] && order[z][y]) indices[m++] = z;
    if (!bins[m]) continue;
    let p = 0;
    for (const z of probe) if (order[x][z] && order[z][y]) p++;
    const band = p <= 1.5*m ? 0 : (p >= 2.5*m ? 1 : -1);
    if (band < 0) continue;
    bins[m][band].n++;
    bins[m][band].pairs += motifCounts(order, indices, m)[0];
  }
  return bins;
}

function check() {
  const n = 9;
  const chain = Array.from({length:n}, (_,i) => Uint8Array.from({length:n}, (_,j) => Number(i<j)));
  const high = inspect(chain, [0,8], [1,2], [3,4,5,6,7], [2]);
  const low = inspect(chain, [0,8], [1,2], [3], [2]);
  if (!(high[2][1].n === 1 && high[2][1].pairs === 1 && high[2][0].n === 0 &&
        low[2][0].n === 1 && low[2][0].pairs === 1 && low[2][1].n === 0)) {
    throw new Error("chain bands");
  }
  const random = randomStream(91);
  const order = markOrder(32, random);
  const reversed = Array.from({length:32}, (_,i) =>
    Uint8Array.from({length:32}, (_,j) => order[31-j][31-i]));
  const perm = permutation(32, random);
  const groups = [perm.slice(0,8), perm.slice(8,20), perm.slice(20)].map(g => g.sort((a,b) => a-b));
  const flipped = groups.map(g => g.map(x => 31-x).sort((a,b) => a-b));
  const sizes = [2,3,4];
  if (JSON.stringify(inspect(order,...groups,sizes)) !== JSON.stringify(inspect(reversed,...flipped,sizes))) {
    throw new Error("order reversal");
  }
}

function simulate(generator, index) {
  const {endpoints:e, measurement:m, probe:p} = config;
  const n = e+m+p;
  const random = randomStream(config.seed + index*10000);
  const splitRandom = randomStream(config.splitSeed + index*10000);
  return Array.from({length:config.parents}, () => {
    const order = generator(n, random);
    const perm = permutation(n, splitRandom);
    const groups = [perm.slice(0,e),perm.slice(e,e+m),perm.slice(e+m)].map(g => g.sort((a,b) => a-b));
    return inspect(order,...groups,config.targetSizes);
  });
}

function summarize(rows, size, resample = null) {
  const totals = [{n:0,pairs:0,parents:0},{n:0,pairs:0,parents:0}];
  for (let i = 0; i < rows.length; i++) {
    const row = rows[resample ? Math.floor(resample()*rows.length) : i][size];
    for (let j = 0; j < 2; j++) {
      totals[j].n += row[j].n;
      totals[j].pairs += row[j].pairs;
      totals[j].parents += Number(row[j].n > 0);
    }
  }
  return totals.map(t => ({...t, fraction:t.pairs/(pairs(size)*t.n)}));
}

function contrast(lowHigh) {
  return lowHigh[1].fraction-lowHigh[0].fraction;
}

function bounds(values) {
  if (!values.every(Number.isFinite)) throw new Error("empty bootstrap band");
  values.sort((x,y) => x-y);
  return [0.025,0.975].map(p => values[Math.floor(p*(values.length-1))]);
}

check();
const control = simulate(minkowskiOrder,0);
const samplerCheck = curved ? conformal.checkSampler(beta) : null;
const candidate = simulate(curved ? (n,random) => conformal.conformalOrder(n,random,beta) : markOrder,1);
const results = config.targetSizes.map(size => {
  const controlSummary = summarize(control,size);
  const candidateSummary = summarize(candidate,size);
  const random = randomStream(config.bootstrapSeed+size);
  const samples = Array.from({length:config.replicates}, () => {
    const m = contrast(summarize(control,size,random));
    const q = contrast(summarize(candidate,size,random));
    return [m,q,q-m];
  });
  return {size, control:controlSummary, candidate:candidateSummary,
    controlContrast:contrast(controlSummary), candidateContrast:contrast(candidateSummary),
    differenceOfContrasts:contrast(candidateSummary)-contrast(controlSummary),
    descriptive95:[0,1,2].map(i => bounds(samples.map(s => s[i])))};
});
console.log(JSON.stringify(curved ? {config,samplerCheck,results} : {config,a,results},null,2));
