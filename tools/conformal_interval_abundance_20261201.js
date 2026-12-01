"use strict";

const {randomStream, permutation, matrix, mean, minkowskiOrder} =
  require("./matched_density_intervals_20261201.js");
const {checkSampler, conformalOrder} = require("./conformal_diamond_control_20261201.js");

const config = {endpoints:128, measurement:256, probe:512, size:8, beta:1, parents:1024,
  sampleSeed:71928059, splitSeed:92581743, bootstrapSeed:46531883, bootstrapReplicates:10000};

function countIntervals(order, endpoints, measurement, probe, size) {
  const count = {all:0, low:0, high:0};
  for (let i = 0; i < endpoints.length; i++) for (let j = i+1; j < endpoints.length; j++) {
    const x = endpoints[i], y = endpoints[j];
    if (!order[x][y]) continue;
    let m = 0;
    for (const z of measurement) {
      if (order[x][z] && order[z][y] && ++m > size) break;
    }
    if (m !== size) continue;
    count.all++;
    let p = 0;
    for (const z of probe) if (order[x][z] && order[z][y]) p++;
    if (p <= 1.5*size) count.low++;
    if (p >= 2.5*size) count.high++;
  }
  return {...count, eligible:count.low+count.high};
}

function checkCounting() {
  const chain = matrix(10);
  for (let i = 0; i < 10; i++) for (let j = i+1; j < 10; j++) chain[i][j] = 1;
  const bandCounts = [[],[3,4,5],[3,4,5,6,7]].map(p => countIntervals(chain,[0,9],[1,2],p,2));
  if (!bandCounts.every(x => x.all === 1) || bandCounts[0].low !== 1 ||
      bandCounts[1].low !== 1 || bandCounts[2].high !== 1 ||
      countIntervals(chain,[0,9],[1,2,3],[4],2).all !== 0 ||
      countIntervals(chain,[0,9],[1,2],[3,4,5,6],2).eligible !== 0 ||
      countIntervals(matrix(10),[0,9],[1,2],[3,4],2).all !== 0) {
    throw new Error("counting fixture");
  }
}

function sample(generator, index) {
  const {endpoints, measurement, probe, size, parents} = config;
  const n = endpoints+measurement+probe;
  const random = randomStream(config.sampleSeed+index*10000);
  const splits = randomStream(config.splitSeed+index*10000);
  return Array.from({length:parents}, () => {
    const order = generator(n,random);
    const perm = permutation(n,splits);
    const groups = [perm.slice(0,endpoints),perm.slice(endpoints,endpoints+measurement),
      perm.slice(endpoints+measurement)].map(g => g.sort((a,b) => a-b));
    return countIntervals(order,...groups,size);
  });
}

function summary(rows) {
  const all = mean(rows.map(r => r.all));
  const eligible = mean(rows.map(r => r.eligible));
  return {all, eligible, low:mean(rows.map(r => r.low)), high:mean(rows.map(r => r.high)),
    selectedShare:eligible/all, parentsWithEligible:rows.filter(r => r.eligible > 0).length};
}

function compare(flat, curved) {
  const random = randomStream(config.bootstrapSeed);
  function resample(rows) {
    let total = 0;
    for (let i = 0; i < rows.length; i++) total += rows[Math.floor(random()*rows.length)].eligible;
    return total/rows.length;
  }
  const b = Array.from({length:config.bootstrapReplicates}, () => resample(curved)/resample(flat)-1)
    .sort((x,y) => x-y);
  if (!b.every(Number.isFinite)) throw new Error("empty control bootstrap");
  const flatStats = summary(flat);
  const curvedStats = summary(curved);
  return {flat:flatStats, curved:curvedStats, relative:curvedStats.eligible/flatStats.eligible-1,
    descriptive95:[0.025,0.975].map(p => b[Math.floor(p*(b.length-1))])};
}

checkCounting();
const samplerCheck = checkSampler(config.beta);
const flat = sample(minkowskiOrder,0);
const curved = sample((n,random) => conformalOrder(n,random,config.beta),1);
console.log(JSON.stringify({config,samplerCheck,...compare(flat,curved)},null,2));
