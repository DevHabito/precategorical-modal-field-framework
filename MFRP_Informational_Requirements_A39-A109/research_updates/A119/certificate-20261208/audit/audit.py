"""Independent symbolic original-formula and monomial-residual audit."""
import json
from collections import defaultdict
from fractions import Fraction as F
from functools import lru_cache
from math import comb

import sympy as sp
from sympy.polys.fields import field
from certify import HERE, K, x, y, bounds, cases, scaled, denominator_bound
from baseline.a119_global_critical_xi_positivity_audit import Iv, xi_hat_interval, deep_cell_cutoff_certificate

W,s,t=field('s,t',sp.QQ)
Wq=W.domain

def original(parity,r):
    """Transcription of xi_hat_interval into the exact rational-function field."""
    beta,delta=Wq(1,8),Wq(1,1875)
    sig=Wq(0) if parity=='even' else Wq(1,2)
    a=W.one if parity=='even' else (1+s)/2
    b=beta/s+2*delta
    c=1-beta/s-4*delta
    ar=a*(1-b)
    dr=s**(2-r)-a*b
    q=a*c/(ar+t*dr)
    T=1-2*delta
    S=1-q-2*delta
    h=t*t+2*sig*t
    k=t*t+2*t*(sig+r-1)
    b1=2*sig*t*s*b-2*a*t*beta/s
    s1=2*sig*t*s*T-2*a*t-a*q*h
    g=2*t*(1+(1-s)*(t+2-sig-r))
    return ((1-s)*t*s**(2-r)*q*h
        +q*(a*b*g-(1-s)*(t+1)*(b1+a*b*k))
        +(1-s)*(b1-s1)-2*t*s*a*(b-S))

def rational(value):
    return F(int(value.numerator),int(value.denominator))

def pull_back(p,rectangle):
    lo,hi,al,ah=rectangle
    u=(2*s-Wq(lo+hi))/Wq(hi-lo)
    v=(2*t-Wq(al+ah))/Wq(ah-al)
    return sum((c*u**i*v**j for (i,j),c in p.items()),W.zero)

@lru_cache(None)
def monomial_coeffs(n):
    # Pair z and 1/z terms in ((z+z^-1)/2)^n.
    out={}
    for j in range(n//2+1):
        k=n-2*j
        out[k]=F((2 if k else 1)*comb(n,j),2**n)
    return out

@lru_cache(None)
def cheb(n,var):
    if n==0:return K.one
    if n==1:return var
    return 2*var*cheb(n-1,var)-cheb(n-2,var)

def exact_norm_via_monomials(poly,q):
    approx=sum((K.domain(F(c))*cheb(i,x)*cheb(j,y) for i,j,c in q),K.zero)
    e=1-poly*approx
    out=defaultdict(F)
    for (i,j),value in e.items():
        c=rational(value)
        for a,f in monomial_coeffs(i).items():
            for b,g in monomial_coeffs(j).items(): out[a,b]+=c*f*g
    return sum(map(abs,out.values()),F(0))

def main():
    reference=json.loads((HERE/'certificates.json').read_text())
    baseline=json.loads((HERE/'baseline/reference.json').read_text())
    assert deep_cell_cutoff_certificate()==baseline['deep_cell_cutoff']
    assert [(rec['parity'],rec['r']) for rec in reference]==cases
    anchor_tests=0
    worst=None
    for rec in reference:
        p,r=rec['parity'],rec['r']
        b=bounds(p,r)
        lo,hi,al,ah=b
        pn,qd=scaled(p,r)
        # Formal equality in the rational-function field, not a point sample.
        assert pull_back(pn,b)/pull_back(qd,b)==original(p,r),(p,r)
        assert str(denominator_bound(p,r))==rec['Q_lower']
        norm=exact_norm_via_monomials(pn,rec['reciprocal'])
        assert norm==F(rec['residual_L1']) and norm<1,(p,r,norm)
        if worst is None or norm>worst[0]:worst=(norm,p,r)
        # Cross-check against the original executable on exact points.
        for u in [-1,0,1]:
            for v in [-1,0,1]:
                spt=(lo+hi)/2+F(u)*(hi-lo)/2
                apt=(al+ah)/2+F(v)*(ah-al)/2
                oracle=xi_hat_interval(Iv(spt,spt),Iv(apt,apt),p,r)
                num=rational(pn.evaluate([(x,u),(y,v)]))
                den=rational(qd.evaluate([(x,u),(y,v)]))
                assert den>=F(rec['Q_lower'])>0
                assert num/den==oracle.lo==oracle.hi>0,(p,r,u,v)
                if u==v==0: assert num==F(rec['P_center'])
                anchor_tests+=1
    # Perturb a passing real certificate: wrong sign, zero and large scale.
    example=reference[0]
    poly,_=scaled(example['parity'],example['r'])
    for factor in (-1,0,10):
        altered=[[i,j,str(F(c)*factor)] for i,j,c in example['reciprocal']]
        assert exact_norm_via_monomials(poly,altered)>=1
    print('PASS: 25 symbolic identities and 25 independently recomputed residual bounds')
    print(f'PASS: {anchor_tests} exact point cross-checks against the original program')
    print('PASS: deep-cell cutoffs match reference; 3 corrupt certificates rejected')
    print(f'Maximum residual bound: {float(worst[0]):.12f} ({worst[1]} r={worst[2]})')

if __name__=='__main__':main()
