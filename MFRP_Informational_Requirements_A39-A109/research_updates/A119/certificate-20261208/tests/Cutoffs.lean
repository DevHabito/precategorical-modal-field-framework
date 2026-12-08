import A119.Global

open A119

-- Equality at each right endpoint is allowed by the theorem.
example : 0 < phase false 13 sLo (rightEdge false 13 sLo) :=
  deep_edge_pos (by decide) le_rfl (by norm_num [sLo,sHi])

example : 0 < phase true 20 sHi (rightEdge true 20 sHi) :=
  deep_edge_pos (by decide) (by norm_num [sLo,sHi]) le_rfl

-- A distant index is covered without a search and even at the other endpoint.
example : 0 < phase false 10000 sHi (leftEdge false 10000 sHi) := by
  refine deep_no_critical (by decide) (by norm_num [sLo,sHi]) le_rfl le_rfl ?_
  have hl := (log_window (by norm_num [sLo,sHi] : sLo ≤ sHi) (le_refl sHi)).1
  unfold leftEdge rightEdge
  norm_num [sigma]
  linarith
