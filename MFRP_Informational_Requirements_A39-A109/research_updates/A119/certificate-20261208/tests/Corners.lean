import A119

-- Lower-left corner of the first even rectangle.
example :
    (3/2 : ℝ) < A119.xiRaw (129/1000) 8 (A119.aParity false (129/1000))
      (A119.sigma false) 4 (1/((129/1000)*(129/1000)^(4-3 : ℕ))) := by
  apply A119.finite_rectangles_lower_bound (odd := false) (r := 4) <;>
    norm_num [A119.sigma]

-- Upper-right corner of the last odd rectangle.
example :
    (3/2 : ℝ) < A119.xiRaw (133/1000) (861/20) (A119.aParity true (133/1000))
      (A119.sigma true) 19 (1/((133/1000)*(133/1000)^(19-3 : ℕ))) := by
  apply A119.finite_rectangles_lower_bound (odd := true) (r := 19) <;>
    norm_num [A119.sigma]
