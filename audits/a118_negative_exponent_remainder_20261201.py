"""Verify the rational bounds used in the A118 negative-exponent proof."""

from fractions import Fraction
from math import factorial


def main():
    x_max = Fraction(1, 1000)
    alpha_min, alpha_max = 8, 45
    b_max = Fraction(37, 2)
    z_max = 2 * alpha_max * x_max
    assert 0 <= 2 * b_max * x_max < 1
    assert 1 - z_max == Fraction(91, 100)

    cubic_log_ceiling = (
        8 * alpha_max**4 / (1 - z_max)
        + Fraction(8, 3) * b_max * alpha_max**3
    )
    quadratic_coefficient_ceiling = (
        Fraction(4, 3) * alpha_max**3 + 2 * b_max * alpha_max**2
    )
    assert cubic_log_ceiling < 41_000_000
    assert quadratic_coefficient_ceiling == 196_425
    assert quadratic_coefficient_ceiling + 41_000_000 * x_max < 238_000

    linear_coefficient_ceiling = alpha_max * (alpha_max + 2 * b_max)
    assert linear_coefficient_ceiling == 3690
    linear_exponent_ceiling = -alpha_min * (1 - (alpha_max + 2 * b_max) * x_max)
    exponent_ceiling = linear_exponent_ceiling + 238_000 * x_max**2
    assert linear_exponent_ceiling == -Fraction(918, 125)
    assert exponent_ceiling == -Fraction(3553, 500) < -7

    exp7_partial = sum(Fraction(7**k, factorial(k)) for k in range(11))
    assert exp7_partial < 1000 < exp7_partial + Fraction(7**11, factorial(11))
    power_remainder_ceiling = Fraction(238_000, 1000) + Fraction(linear_coefficient_ceiling**2, 2000)
    assert power_remainder_ceiling == Fraction(140921, 20) < 7047

    h = 8**18
    bracket_ceiling = 10**10 + 7047 * (46 * h + 768)
    assert bracket_ceiling < 510_000_000_000 * h
    print(f"PASS: exponent ceiling {exponent_ceiling}; power remainder ceiling {power_remainder_ceiling}.")
    print("PASS: exact comparisons for the logarithm, exp(7) series, and source bracket.")


if __name__ == "__main__":
    main()
