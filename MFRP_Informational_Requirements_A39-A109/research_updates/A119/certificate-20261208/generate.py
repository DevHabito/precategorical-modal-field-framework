"""Generate Bernstein witnesses (not trusted by Lean)."""
import sys
from itertools import product
from pathlib import Path
from math import comb
sys.path.insert(0,str(Path(__file__).parent/'audit'))
from red_audit import CASES,bernstein,polys,original_evaluator,q

HEADER='''import A119.Core

namespace A119
noncomputable section
set_option maxHeartbeats 0
set_option maxRecDepth 10000

'''

def txt(z):
    return str(z.numerator) if z.denominator==1 else f'{z.numerator}/{z.denominator}'

def table(p):
    m,n=p.degrees()
    allc=bernstein(p)
    rows=[]
    for i in range(m+1):
        rows.append('  ['+', '.join(txt(allc[i*(n+1)+j]*comb(m,i)*comb(n,j)) for j in range(n+1))+']')
    return f'{m}',f'{n}','[\n'+',\n'.join(rows)+'\n]'

def branch(p,r,polyQ,polyE):
    cid=f'{p}{r}'
    odd='true' if p=='odd' else 'false'
    out=[]
    for name,poly,expr in [('Q',polyQ,f'xiden {odd} {r} x y'),('E',polyE,f'xinum {odd} {r} x y - (3/2)*xiden {odd} {r} x y')]:
        m,n,data=table(poly)
        ident=f'{cid}{name}'
        out.append(f'''private def {ident} : Table := {data}

private theorem {ident}_ok : tableOK {m} {n} {ident} = true := by
  norm_num [tableOK, rowOK, {ident}, List.all]

private theorem {ident}_eq (x y : ℝ) :
    evalTable {m} {n} {ident} x y = {expr} := by
  norm_num [evalTable, {ident}, blend, xinum, xiden, numer, denom, uNumer, vNumer,
    betaNumer, cNumer, beta, delta, source, alphaAt, aParity, sigma]
  ring

''')
    out.append(f'''theorem {cid}_certificate {{x y : ℝ}}
    (hx : 0 ≤ x) (hx1 : x ≤ 1) (hy : 0 ≤ y) (hy1 : y ≤ 1) :
    0 < xiden {odd} {r} x y ∧ 0 < xinum {odd} {r} x y - (3/2)*xiden {odd} {r} x y := by
  constructor
  · rw [← {cid}Q_eq]
    exact evalTable_pos hx hx1 hy hy1 {cid}Q_ok
  · rw [← {cid}E_eq]
    exact evalTable_pos hx hx1 hy hy1 {cid}E_ok

''')
    return ''.join(out)

evaluator=original_evaluator()
for parity,r in CASES:
    p,Q=polys(evaluator,parity,r)
    e=p-q(3,2)*Q
    dest=Path(__file__).parent/'A119'/f'{parity.capitalize()}{r:02}.lean'
    dest.write_text(HEADER+branch(parity,r,Q,e)+'end\nend A119\n')
