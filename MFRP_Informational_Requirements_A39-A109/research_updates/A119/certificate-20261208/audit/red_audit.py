"""Audit pinned A119 without importing the original Chebyshev checker."""
from __future__ import annotations
import argparse
import ast
import copy
from fractions import Fraction as F
from functools import lru_cache
from hashlib import sha1
from math import comb, factorial
import json
from pathlib import Path

from sympy import QQ
from sympy.polys.fields import field
from sympy.polys.rings import ring

DIR=Path(__file__).resolve().parent
PIN='5d2d3e671ced3348bfe82fd0ca39774faa1af5f6'
W,x,y=field('x,y',QQ)
L,z,w=ring('z,w',QQ)
q=QQ
BETA,DELTA=q(1,8),q(1,1875)
S0,S1=F(129,1000),F(133,1000)
CASES=[(p,r) for p,rs in [('even',range(4,13)),('odd',range(4,20))] for r in rs]

def check(ok, why):
    if not ok: raise ValueError(why)

def f(x):
    return F(int(x.numerator),int(x.denominator))

def strictly_decode(pairs):
    out={}
    for k,v in pairs:
        check(k not in out,f'duplicate field: {k}')
        out[k]=v
    return out

def readjson(path):
    return json.loads(path.read_text(),object_pairs_hook=strictly_decode)

def box(p,r):
    shift=F(1,2) if p=='odd' else F(0)
    return [S0,S1,2*(r+shift),F(21,10)*(r+1+shift)]

def original_evaluator():
    source=(DIR/'baseline/a119_global_critical_xi_positivity_audit.py').read_bytes()
    check(sha1(f'blob {len(source)}\0'.encode()+source).hexdigest()==PIN,'archived source does not match pinned blob')
    tree=ast.parse(source)
    func=next(n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=='xi_hat_interval')
    guards=[n for n in func.body if isinstance(n,ast.If)]
    check(len(guards)==1 and ast.unparse(guards[0].test)=='den.lo <= 0','original interval guard changed')
    func.body.remove(guards[0]) # No ordered intervals in a rational-function field; Q is proved below.
    func.returns=None
    for arg in func.args.args:arg.annotation=None
    class Formal:
        def __init__(self,v): self.v=v.v if isinstance(v,Formal) else W(v)
        def __add__(self,o):return Formal(self.v+Formal(o).v)
        __radd__=__add__
        def __neg__(self):return Formal(-self.v)
        def __sub__(self,o):return self+-Formal(o)
        def __rsub__(self,o):return Formal(o)+-self
        def __mul__(self,o):return Formal(self.v*Formal(o).v)
        __rmul__=__mul__
        def __truediv__(self,o):return Formal(self.v/Formal(o).v)
        def __rtruediv__(self,o):return Formal(o)/self
        def powi(self,i):return Formal(self.v**i)
    mod=ast.Module(body=[func],type_ignores=[])
    env={'BETA':Formal(BETA),'DELTA':Formal(DELTA),'asiv':Formal,'F':lambda *a:Formal(q(*a))}
    exec(compile(mod,'<pinned A119 Xi>','exec'),env)
    return lambda s,t,p,r:env['xi_hat_interval'](Formal(s),Formal(t),p,r).v

def canonical(r):
    check(type(r) is str,'non-string rational')
    z=F(r)
    check(str(z)==r,'noncanonical rational')
    return z

def inputs(rows):
    check(isinstance(rows,list) and len(rows)==25,'wrong case count')
    check(all(isinstance(row,dict) and type(row.get('r')) is int for row in rows),'invalid rows')
    check([(row.get('parity'),row['r']) for row in rows]==CASES,'cases missing, reordered, duplicated or unexpected')

@lru_cache(None)
def mono_laurent(n):
    return {n-2*k:q(comb(n,k),2**n) for k in range(n+1)}

def laurent(poly):
    d={}
    for (i,j),a in poly.items():
        for k,b in mono_laurent(i).items():
            for l,c in mono_laurent(j).items():
                d[k,l]=d.get((k,l),q.zero)+a*b*c
    return d

def cheb_laurent(coeffs):
    d={}
    for i,j,c in coeffs:
        a={0} if i==0 else {i,-i}
        b={0} if j==0 else {j,-j}
        for k in a:
            for l in b:d[k,l]=q(c)/(len(a)*len(b))
    return d

def residual(p,coeffs):
    e={(0,0):q.one}
    for (i,j),a in laurent(p).items():
        for (k,l),b in cheb_laurent(coeffs).items():
            e[i+k,j+l]=e.get((i+k,j+l),q.zero)-a*b
    return f(sum(map(abs,e.values()),q.zero))

def unit_coeffs(poly):
    # Change from [-1,1]^2 to [0,1]^2 in a separate polynomial ring.
    return L.from_dict(dict(poly)).compose([(z,2*z-1),(w,2*w-1)])

def bernstein(poly):
    poly=unit_coeffs(poly)
    m,n=poly.degrees()
    if not poly:return [F(0)]
    return [f(sum((c*q(comb(i,k),comb(m,k))*q(comb(j,l),comb(n,l))
                   for (k,l),c in poly.items() if k<=i and l<=j),q.zero))
            for i in range(m+1) for j in range(n+1)]

def polys(evaluator,parity,r):
    lo,hi,al,ah=box(parity,r)
    s=q((lo+hi)/2)+q((hi-lo)/2)*x
    t=q((al+ah)/2)+q((ah-al)/2)*y
    a=(1+s)/2 if parity=='odd' else W.one
    B=BETA/s+2*DELTA
    A=a*(1-B)
    D=s**(2-r)-a*B
    Q=s**(r-1)*(A+t*D)
    P=evaluator(s,t,parity,r)*Q
    check(P.denom.degrees()==(0,0) and Q.denom.degrees()==(0,0),f'rational functions did not clear: {P.denom}, {Q.denom}')
    return P.numer/P.denom[(0,0)], Q.numer/Q.denom[(0,0)]

def verify(rows, polys_by_case):
    inputs(rows)
    results=[]
    for row in rows:
        p,r=row['parity'],row['r']
        P,Q=polys_by_case[p,r]
        check([canonical(a) for a in row['rectangle']]==box(p,r),'rectangle mismatch')
        check(row['P_degrees']==list(P.degrees()),'P degree mismatch')
        center=f(P.get((0,0),q.zero))
        check(center>0 and center==canonical(row['P_center']),'invalid center')
        qmin=min(bernstein(Q))
        check(0<canonical(row['Q_lower'])<=qmin,'invalid Q bound')
        coeffs=[]
        seen=set()
        for i,j,a in row['reciprocal']:
            check(type(i) is int and type(j) is int and 0<=i<=32 and 0<=j<=32,'invalid Chebyshev index')
            check((i,j) not in seen,'repeated Chebyshev index')
            seen.add((i,j))
            c=canonical(a)
            check(c!=0,'zero coefficient in sparse witness')
            coeffs.append((i,j,c))
        check(coeffs and row['R_degrees']==[max(i for i,j,c in coeffs),max(j for i,j,c in coeffs)],'invalid R degrees')
        norm=residual(P,coeffs)
        check(norm<1 and norm==canonical(row['residual_L1']),'unproven residual')
        pmin=min(bernstein(P))
        ratio_floor_candidate=F(3,2)
        shifted_min=min(bernstein(P-q(ratio_floor_candidate)*Q))
        results.append({'parity':p,'r':r,'residual_L1':str(norm),'min_Bernstein_P':str(pmin),
             'min_Bernstein_Q':str(qmin),'min_Bernstein_P_minus_3over2_Q':str(shifted_min)})
    return results

def inherited_checks():
    def exp_part(x,n):return sum((x**k/factorial(k) for k in range(n+1)),F(0))
    n=10
    exp2_hi=exp_part(F(2),n)+F(2)**(n+1)/factorial(n+1)/(1-F(2,n+2))
    exp21_lo=exp_part(F(21,10),n)
    check(exp2_hi<1/S1 and exp21_lo>1/S0,'log enclosure')
    check(F(359,1000)**2<S0 and S1<F(365,1000)**2,'square-root enclosure')
    for parity,n,rootlo,roothi,a in [('even',14,F(1),F(1),F(1)),('odd',F(43,2),F(359,1000),F(365,1000),F(567,1000))]:
        neg=(a*(1-F(1,8)/S1-F(4,1875))+
             a*n*F(21,10)*(F(1,8)/S0+F(2,1875))*S1**int(n)*roothi)
        pos=2*n*S0**3*rootlo
        check(pos>neg and (1+1/F(n))*S1<1,'deep cutoff '+parity)

def corruptions(rows, polynomials):
    instructions=[
      ('missing case',lambda v:v.pop()),
      ('duplicate case',lambda v:v.__setitem__(1,copy.deepcopy(v[0]))),
      ('parity',lambda v:v[0].__setitem__('parity','odd')),
      ('bool instead of integer',lambda v:v[0].__setitem__('r',True)),
      ('smaller domain',lambda v:v[0]['rectangle'].__setitem__(1,'33/250')),
      ('incorrect center',lambda v:v[0].__setitem__('P_center','1')),
      ('nonpositive denominator claim',lambda v:v[0].__setitem__('Q_lower','0')),
      ('fabricated denominator bound',lambda v:v[0].__setitem__('Q_lower','1000000')),
      ('fabricated residual',lambda v:v[0].__setitem__('residual_L1','0')),
      ('all-zero reciprocal',lambda v:v[0].__setitem__('reciprocal',[])),
      ('negative degree',lambda v:v[0]['reciprocal'][0].__setitem__(0,-1)),
      ('duplicate term',lambda v:v[0]['reciprocal'].append(v[0]['reciprocal'][0][:])),
      ('mis-scaled coefficient',lambda v:v[0]['reciprocal'][0].__setitem__(2,'1000000')),
      ('invalid rational',lambda v:v[0]['reciprocal'][0].__setitem__(2,'1/0')),
      ('incorrect R degree',lambda v:v[0].__setitem__('R_degrees',[0,0])),
    ]
    passed=[]
    for title, mutate in instructions:
        v=copy.deepcopy(rows)
        mutate(v)
        try:verify(v,polynomials)
        except (ValueError,ZeroDivisionError) as err:passed.append((title,str(err)))
        else:raise RuntimeError(f'accepted invalid case: {title}')
    try:json.loads('{"r":4,"r":5}',object_pairs_hook=strictly_decode)
    except ValueError as err:passed.append(('duplicate JSON field',str(err)))
    else:raise RuntimeError('accepted duplicate JSON field')
    return passed

def main():
    cli=argparse.ArgumentParser()
    cli.add_argument('--output',type=Path)
    args=cli.parse_args()
    rows=readjson(DIR/'certificates.json')
    evaluator=original_evaluator()
    polynomials={(p,r):polys(evaluator,p,r) for p,r in CASES}
    results=verify(rows,polynomials)
    inherited_checks()
    mutations=corruptions(rows,polynomials)
    for rec in results:
        check(F(rec['min_Bernstein_P_minus_3over2_Q'])>0, 'quantitative floor not certified')
    check(residual(W.ring.one,[(0,0,F(1))])==0,'constant witness')
    check(residual(W.ring.one+W.ring.gens[0],[(0,0,F(1))])==1,'boundary zero must not pass')
    check(min(bernstein(W.ring.one+W.ring.gens[0]))==0,'strict Bernstein test must reject the boundary zero')
    check(min(bernstein(W.ring.gens[0]**2))<0,'interior zero must not pass at native degree')
    print('PASS: original-source extraction; 25 independent Laurent residuals and denominators')
    print('PASS: exact logarithm/square-root enclosures and analytic cutoff inequalities')
    print(f'PASS: {len(mutations)} invalid-data variants rejected; 4 algebra sanity checks')
    for key in ('min_Bernstein_P','min_Bernstein_Q','min_Bernstein_P_minus_3over2_Q'):
        minval,p,r=min((F(rec[key]),rec['parity'],rec['r']) for rec in results)
        print(f'{key}: {float(minval):.12g} at {p} r={r}; positives={sum(F(row[key])>0 for row in results)}/25')
    if args.output:args.output.write_text(json.dumps({'cases':results,'rejected':mutations},indent=2)+'\n')

if __name__=='__main__':main()
