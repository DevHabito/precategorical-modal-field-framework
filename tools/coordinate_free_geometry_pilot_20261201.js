"use strict";

// Reproduce the exploratory whole-order benchmark with Node.js.
// Rows in the order matrix are in linear-extension order for every model.
const result = (function pilot() {
  const plan = {sizes:[128,256,512], repeats:32, target:.1, calibrationReps:12, calibrationSteps:15, seeds:{calibration:91127, test:306052}, metrics:["pairs","triples","height"]};
  function rng(a) {return ()=>{a=(a+0x6D2B79F5)|0;let t=a;t=Math.imul(t^t>>>15,t|1);t^=t+Math.imul(t^t>>>7,t|61);return ((t^t>>>14)>>>0)/4294967296;};}
  function graph(n, model, random, p) {
    const edge=Array.from({length:n},()=>new Uint8Array(n));
    if(model==="percolation") {
      for(let i=n-2;i>=0;--i)for(let j=i+1;j<n;++j)if(random()<p){
        edge[i][j]=1;
        for(let k=j+1;k<n;++k)edge[i][k]|=edge[j][k];
      }
    } else if(model==="rankings") {
      const ranks=Array.from({length:3},()=>Array.from({length:n},(_,i)=>i));
      for(const a of ranks)for(let i=n-1;i>0;--i){const j=Math.floor(random()*(i+1));[a[i],a[j]]=[a[j],a[i]];}
      for(let i=0;i<n;++i)for(let j=i+1;j<n;++j)
        edge[i][j]=Number(ranks.every(a=>a[i]<a[j]));
    } else {
      const a=[];
      while(a.length<n){
        const t=2*random()-1,x=2*random()-1,y=2*random()-1,z=2*random()-1;
        if(x*x+y*y+z*z<(1-Math.abs(t))**2)a.push([t,x,y,z]);
      }
      a.sort((u,v)=>u[0]-v[0]);
      for(let i=0;i<n;++i)for(let j=i+1;j<n;++j){
        const [t,x,y,z]=a[i], [T,X,Y,Z]=a[j];
        edge[i][j]=Number((T-t)**2>(X-x)**2+(Y-y)**2+(Z-z)**2);
      }
    }
    return edge;
  }
  function stats(edge) {
    const n=edge.length, incoming=new Uint16Array(n), outgoing=new Uint16Array(n), height=new Uint16Array(n).fill(1);
    let pairs=0, triples=0;
    for(let i=0;i<n;++i)for(let j=i+1;j<n;++j)if(edge[i][j]){
      ++pairs;++incoming[j];++outgoing[i];height[j]=Math.max(height[j],height[i]+1);
    }
    for(let i=0;i<n;++i)triples+=incoming[i]*outgoing[i];
    return [pairs/(n*(n-1)/2), triples/(n*(n-1)*(n-2)/6), Math.max(...height)];
  }
  const chain=Array.from({length:5},(_,i)=>Uint8Array.from({length:5},(_,j)=>Number(i<j)));
  const empty=Array.from({length:5},()=>new Uint8Array(5));
  if(String(stats(chain))!=="1,1,5"||String(stats(empty))!=="0,0,1")throw Error("extreme cases");
  const mean=(a)=>a.reduce((s,v)=>s+v,0)/a.length;
  let lo=0,hi=.1;
  for(let step=0;step<plan.calibrationSteps;++step) {
    const p=(lo+hi)/2, random=rng(plan.seeds.calibration);
    const f=mean(Array.from({length:plan.calibrationReps},()=>stats(graph(128,"percolation",random,p))[0]));
    if(f<plan.target)lo=p;else hi=p;
  }
  const p=(lo+hi)/2, rows=[];
  for(const [m,model] of ["minkowski","percolation","rankings"].entries()) {
    for(const n of plan.sizes) {
      const random=rng(plan.seeds.test+10000*m+n);
      const samples=Array.from({length:plan.repeats},()=>stats(graph(n,model,random,p)));
      rows.push({model,n,features:plan.metrics.map((metric,i)=>{
        const a=samples.map(row=>row[i]).sort((a,b)=>a-b);
        return {metric,mean:mean(a),p10:a[3],p90:a[28]};
      })});
    }
  }
  return {plan,p,rows};
})();
console.log(JSON.stringify(result, null, 2));
