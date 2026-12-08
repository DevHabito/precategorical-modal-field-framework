import A119.Core

namespace A119
noncomputable section
set_option maxHeartbeats 0
set_option maxRecDepth 10000

private def even4Q : Table := [
  [317314048683/312500000000, 1665873648477/1250000000000],
  [961641138223/312500000000, 5048513123487/1250000000000],
  [971336421821/312500000000, 5099384196599/1250000000000],
  [327009352089/312500000000, 5150234401823/3750000000000]
]

private theorem even4Q_ok : tableOK 3 1 even4Q = true := by
  norm_num [tableOK, rowOK, even4Q, List.all]

private theorem even4Q_eq (x y : ℝ) :
    evalTable 3 1 even4Q x y = xiden false 4 x y := by
  norm_num [evalTable, even4Q, blend, xinum, xiden, numer, denom, uNumer, vNumer,
    betaNumer, cNumer, beta, delta, source, alphaAt, aParity, sigma]
  ring

private def even4E : Table := [
  [29361805773685363/48828125000000000, 618614739767226661/195312500000000000, 987798030788862891/195312500000000000, 992743015915635489/390625000000000000],
  [336551181685580731/73242187500000000, 2067097683541624019/97656250000000000, 3048407478759751439/97656250000000000, 11637768242750217699/781250000000000000],
  [124119558561843553/12207031250000000, 2170945396686074591/48828125000000000, 18531520137939539951/292968750000000000, 22984147487151724597/781250000000000000],
  [1967857977711818647/219726562500000000, 33477492009908006309/878906250000000000, 46662520575175002179/878906250000000000, 56990844087612918763/2343750000000000000],
  [1222462676472188897/439453125000000000, 20441175258582925559/1757812500000000000, 9372357504772140893/585937500000000000, 5665082727154812773/781250000000000000]
]

private theorem even4E_ok : tableOK 4 3 even4E = true := by
  norm_num [tableOK, rowOK, even4E, List.all]

private theorem even4E_eq (x y : ℝ) :
    evalTable 4 3 even4E x y = xinum false 4 x y - (3/2)*xiden false 4 x y := by
  norm_num [evalTable, even4E, blend, xinum, xiden, numer, denom, uNumer, vNumer,
    betaNumer, cNumer, beta, delta, source, alphaAt, aParity, sigma]
  ring

theorem even4_certificate {x y : ℝ}
    (hx : 0 ≤ x) (hx1 : x ≤ 1) (hy : 0 ≤ y) (hy1 : y ≤ 1) :
    0 < xiden false 4 x y ∧ 0 < xinum false 4 x y - (3/2)*xiden false 4 x y := by
  constructor
  · rw [← even4Q_eq]
    exact evalTable_pos hx hx1 hy hy1 even4Q_ok
  · rw [← even4E_eq]
    exact evalTable_pos hx hx1 hy hy1 even4E_ok

end
end A119
