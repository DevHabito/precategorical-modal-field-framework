import Std

set_option autoImplicit false
set_option warningAsError true

namespace PrecategoryFormal.A118NegativeExponentConstants

private def factorial : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * factorial n

private def expSevenPartialSum (terms : Nat) : Rat :=
  (List.range terms).foldl (fun sum k => sum + (7 : Rat)^k / (factorial k : Rat)) 0

theorem log_cubic_coefficient_lt :
    (8 : Rat) * 45^4 / (91/100) + (8/3) * (37/2) * 45^3 < 41000000 := by
  decide +kernel

theorem log_linear_remainder_coefficient_lt :
    (4/3 : Rat) * 45^3 + 2 * (37/2) * 45^2 + 41000000/1000 < 238000 := by
  decide +kernel

theorem collision_exponent_ceiling_lt :
    (-8 : Rat) * (1 - (45 + 37)/1000) + 238000/1000^2 < -7 := by
  decide +kernel

theorem exp_seven_degree_eleven_partial_sum_gt :
    1000 < expSevenPartialSum 12 := by
  decide +kernel

theorem collision_power_remainder_coefficient :
    (238000 : Rat)/1000 + 3690^2/2000 = 140921/20 := by
  decide +kernel

theorem collision_power_remainder_coefficient_lt : (140921/20 : Rat) < 7047 := by
  decide +kernel

end PrecategoryFormal.A118NegativeExponentConstants
