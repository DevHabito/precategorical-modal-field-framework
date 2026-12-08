"""Exact A119 Chebyshev reciprocal certificates; generation is optional."""
import argparse
import json
from collections import defaultdict
from fractions import Fraction as F
from functools import lru_cache
from pathlib import Path

import sympy as sp
from sympy.polys.rings import ring

HERE = Path(__file__).resolve().parent
K, x, y = ring('x,y', sp.QQ)
beta, delta = K.domain(1,8), K.domain(1,1875)
s0,s1 = F(129,1000),F(133,1000)
cases = [(p,r) for p,hi in [('even',12),('odd',19)] for r in range(4,hi+1)]
one = {(0,0):F(1)}

def bounds(parity,r):
    sig = F(0) if parity == 'even' else F(1,2)
    return (s0,s1,2*(r+sig),F(21,10)*(r+1+sig))

def formula(s,t,parity,r):
    sig = K.domain(0) if parity == 'even' else K.domain(1,2)
    a = K.one if parity == 'even' else (1+s)/2
    bn = beta+2*delta*s  # s*B
    cn = s-beta-4*delta*s  # s*C
    u = s**(r-3)*a*cn  # s**(r-2)*a*C
    v = s**(r-3)*a*(s-bn)+t*(1-s**(r-3)*a*bn) # s**(r-2)*(A+t*D)
    T = 1-2*delta
    h = t*t+2*sig*t
    k = t*t+2*t*(sig+r-1)
    b1n = 2*sig*t*s*bn-2*a*t*beta
    g2 = 2*t*(1+(1-s)*(t+2-sig-r))
    numerator = ((1-s)*t*a*cn*h
        + u*(a*bn*g2-(1-s)*(t+1)*(b1n+a*bn*k))
        + v*((1-s)*(b1n-s*(2*sig*t*s*T-2*a*t))-2*t*s*a*(bn-s*T))
        + s*u*((1-s)*a*h-2*t*s*a))
    return numerator,s*v

def denominator_bound(parity,r):
    # B <= B(s0) < 1, 0 < a <= 1, so A > 0.
    # D >= s1**(2-r) - B(s0) > 0; alpha >= amin > 0.
    _,_,amin,_ = bounds(parity,r)
    bmax = F(1,8)/s0 + F(2,1875)
    amin_a = F(1) if parity == 'even' else (1+s0)/2
    lower_D = s1**(2-r)-bmax
    assert bmax < 1 and 0<amin_a<=1 and s1<1 and lower_D>0 and amin>0
    return s0**(r-1)*(amin_a*(1-bmax)+amin*lower_D)

def scaled(parity,r):
    lo,hi,al,ah = bounds(parity,r)
    s = K.domain((lo+hi)/2)+K.domain((hi-lo)/2)*x
    t = K.domain((al+ah)/2)+K.domain((ah-al)/2)*y
    return formula(s,t,parity,r)

@lru_cache(None)
def power_to_cheb(n):
    if n==0:
        return {0:F(1)}
    out=defaultdict(F)
    for k,c in power_to_cheb(n-1).items():
        if k==0:
            out[1]+=c
        else:
            out[k-1]+=c/2
            out[k+1]+=c/2
    return dict(out)

def to_cheb(p):
    out=defaultdict(F)
    for (i,j),c in p.items():
        f=F(int(c.numerator),int(c.denominator))
        for a,d in power_to_cheb(i).items():
            for b,e in power_to_cheb(j).items():
                out[a,b]+=f*d*e
    return {k:v for k,v in out.items() if v}

def times(p,q):
    # T_i T_j = (T_(i+j) + T_|i-j|)/2; duplicates sum for T_0.
    out=defaultdict(F)
    for (a,b),v in p.items():
        for (c,d),w in q.items():
            z=v*w/4
            for i in (a+c,abs(a-c)):
                for j in (b+d,abs(b-d)):
                    out[i,j]+=z
    return dict(out)

def verify(p,q,anchor):
    products=times(p,q)
    products[0,0]=products.get((0,0),F(0))-1
    norm=sum(map(abs,products.values()),F(0))
    return norm,norm<1 and anchor>0

def search(p,anchor):
    import numpy as np
    from numpy.polynomial.chebyshev import chebvander
    limit=32
    theta=np.pi*(np.arange(limit)+0.5)/limit
    v=chebvander(np.cos(theta),limit-1)
    max_i=max(i for i,j in p); max_j=max(j for i,j in p)
    arr=np.zeros((max_i+1,max_j+1))
    for ij,c in p.items(): arr[ij]=float(c)
    grid=v[:,:max_i+1] @ arr @ v[:,:max_j+1].T
    if (grid==0).any(): raise ValueError('zero at a generator node')
    c=v.T @ (1/grid) @ v
    c*=4/limit**2
    c[0,:]/=2
    c[:,0]/=2
    attempts=[]
    for d in [0,1,2,3,4,6,8,12]:
        q={(i,j):F(float(c[i,j])).limit_denominator(10**9)
           for i in range(d+1) for j in range(d+1)}
        q={ij:z for ij,z in q.items() if z}
        margin,passed=verify(p,q,anchor)
        attempts.append((d,float(margin)))
        if passed:
            return q,attempts
    raise RuntimeError(attempts)

def controls():
    test = [
        ('positive constant',one,one,F(1),(F(0),True)),
        ('zero on boundary',{(0,0):F(1),(1,0):F(1)},one,F(1),(F(1),False)),
        ('zero in interior',{(0,0):F(1,2),(2,0):F(1,2)},one,F(1),(F(1),False)),
        ('negative constant',{(0,0):F(-1)},{(0,0):F(-1)},F(-1),(F(0),False)),
        ('poor reciprocal',one,{(0,0):F(3)},F(1),(F(2),False)),
        ('zero reciprocal',one,{},F(1),(F(1),False)),
    ]
    for title,p,q,a,expected in test:
        assert verify(p,q,a)==expected,title
    return [t[0] for t in test]

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--generate',action='store_true',help='Use NumPy to find candidates before exact verification')
    args=parser.parse_args()
    names=controls()
    results=[]
    target=HERE/'certificates.json'
    reference=json.loads(target.read_text()) if not args.generate else None
    if reference is not None:
        assert [(item['parity'],item['r']) for item in reference]==cases
    for index,(parity,r) in enumerate(cases):
        pn,qd=scaled(parity,r)
        p=to_cheb(pn)
        at_center=pn.get((0,0),0)
        anchor=F(int(at_center.numerator),int(at_center.denominator))
        lower=denominator_bound(parity,r)
        if args.generate:
            q,attempts=search(p,anchor)
        else:
            data=reference[index]
            q={(i,j):F(c) for i,j,c in data['reciprocal']}
            assert len(q)==len(data['reciprocal'])
            attempts=data['generator_attempts']
        norm,passed=verify(p,q,anchor)
        assert passed,(parity,r,norm)
        rec={'parity':parity,'r':r,'rectangle':list(map(str,bounds(parity,r))),
             'P_center':str(anchor),'Q_lower':str(lower),'P_degrees':list(pn.degrees()),
             'R_degrees':[max(ij[z] for ij in q) for z in (0,1)],'residual_L1':str(norm),
             'reciprocal':[[i,j,str(c)] for (i,j),c in sorted(q.items())],
             'generator_attempts':attempts}
        if reference is not None: assert rec==reference[index]
        results.append(rec)
        print(f'{parity:4} r={r:2} | deg R={rec["R_degrees"]} | residual <= {float(norm):.12f}')
    if args.generate:
        target.write_text(json.dumps(results,indent=2)+'\n')
    print(f'PASS: {len(results)} exact rectangles; {len(names)} controls')
if __name__=='__main__': main()
