"use strict";

const {matrix, randomStream} = require("./matched_density_intervals_20261201.js");

// Volume-uniform in the metric exp(2 beta eta) times the flat metric.
function point(beta, random) {
  const peak = beta > 0 ? Math.max(0, 1 - 3/(4*beta)) : 0;
  const envelope = Math.exp(4*beta*peak)*(1-peak)**3;
  let eta;
  let radius;
  do {
    eta = 2*random()-1;
    radius = 1-Math.abs(eta);
  } while (random()*envelope >= Math.exp(4*beta*eta)*radius**3);
  const r = radius*Math.cbrt(random());
  const vertical = 2*random()-1;
  const azimuth = 2*Math.PI*random();
  const planar = r*Math.sqrt(1-vertical**2);
  return [eta, planar*Math.cos(azimuth), planar*Math.sin(azimuth), r*vertical];
}

function checkSampler(beta) {
  const random = randomStream(773510);
  const n = 100000;
  let time = 0;
  let radialMoment = 0;
  let integral = 0;
  let firstMoment = 0;
  for (let i = 0; i < n; i++) {
    const [eta,x,y,z] = point(beta,random);
    const radialRatio = (x*x+y*y+z*z)/(1-Math.abs(eta))**2;
    if (radialRatio > 1+1e-12) throw new Error("outside parent diamond");
    time += eta;
    radialMoment += radialRatio;
    const t = 2*(i+0.5)/n-1;
    const weight = Math.exp(4*beta*t)*(1-Math.abs(t))**3;
    integral += weight;
    firstMoment += t*weight;
  }
  const checks = {beta, empiricalTimeMean:time/n, quadratureTimeMean:firstMoment/integral,
    empiricalRadialMoment:radialMoment/n, theoreticalRadialMoment:3/5};
  if (Math.abs(checks.empiricalTimeMean-checks.quadratureTimeMean) > 0.004 ||
      Math.abs(checks.empiricalRadialMoment-checks.theoreticalRadialMoment) > 0.004) {
    throw new Error("sampler moments");
  }
  return checks;
}

function conformalOrder(n, random, beta) {
  const points = Array.from({length:n}, () => point(beta,random)).sort((x,y) => x[0]-y[0]);
  const order = matrix(n);
  for (let i = 0; i < n; i++) for (let j = i+1; j < n; j++) {
    const [t,x,y,z] = points[i], [T,X,Y,Z] = points[j];
    order[i][j] = Number((T-t)**2 > (X-x)**2+(Y-y)**2+(Z-z)**2);
  }
  return order;
}

module.exports = {checkSampler, conformalOrder};
