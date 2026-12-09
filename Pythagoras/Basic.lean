import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2

open scoped InnerProductSpace

/-- The Pythagorean theorem for vectors.

If `x` and `y` are orthogonal vectors in a real inner product space,
then the squared length of their sum is the sum of their squared
lengths. In a right triangle, read `x` and `y` as the two legs and
`x + y` as the hypotenuse.
-/
theorem pythagoras {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (x y : E) (h : ⟪x, y⟫_ℝ = 0) :
    ‖x + y‖ ^ 2 = ‖x‖ ^ 2 + ‖y‖ ^ 2 := by
  -- Step 1: expand `⟪x + y, x + y⟫` using linearity of the inner
  -- product in each argument. This gives four terms, the vector
  -- version of `(a + b)^2 = a^2 + ab + ba + b^2`.
  have e1 : ⟪x + y, x + y⟫_ℝ = ⟪x, x + y⟫_ℝ + ⟪y, x + y⟫_ℝ :=
    inner_add_left x y (x + y)
  have e2 : ⟪x, x + y⟫_ℝ = ⟪x, x⟫_ℝ + ⟪x, y⟫_ℝ :=
    inner_add_right x x y
  have e3 : ⟪y, x + y⟫_ℝ = ⟪y, x⟫_ℝ + ⟪y, y⟫_ℝ :=
    inner_add_right y x y
  -- Step 2: rewrite every squared norm as an inner product of the
  -- vector with itself, then substitute the expansion.
  rw [← real_inner_self_eq_norm_sq (x + y), ← real_inner_self_eq_norm_sq x,
    ← real_inner_self_eq_norm_sq y, e1, e2, e3]
  -- Step 3: the two cross terms are equal, by symmetry of the real
  -- inner product (`real_inner_comm x y : ⟪y, x⟫ = ⟪x, y⟫`), and both
  -- are zero by the orthogonality hypothesis.
  rw [real_inner_comm x y, h]
  -- Step 4: only `⟪x, x⟫ + ⟪y, y⟫` is left, which is the goal.
  ring

/-- The Pythagorean theorem in the Euclidean plane.

`EuclideanSpace ℝ (Fin 2)` is the plane of pairs of real numbers with
the usual dot product. Two perpendicular arrows `u` and `v` in the
plane satisfy the same relation: the squared length of the diagonal
`u + v` equals the sum of the squared lengths of the sides.
-/
theorem pythagoras_euclidean_plane
    (u v : EuclideanSpace ℝ (Fin 2)) (h : ⟪u, v⟫_ℝ = 0) :
    ‖u + v‖ ^ 2 = ‖u‖ ^ 2 + ‖v‖ ^ 2 :=
  pythagoras u v h

#print axioms pythagoras
