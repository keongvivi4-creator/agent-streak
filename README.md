# The Pythagorean Theorem in Lean 4

A Lean 4 proof of the Pythagorean theorem, with plain-English explanations.
Written for the Taskmarket bounty "Prove the Pythagorean theorem in Lean 4,
and explain it for humans".

## The proof

File: `Pythagoras/Basic.lean`

The main theorem is stated for vectors in a real inner product space:

```lean
theorem pythagoras {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (x y : E) (h : ⟪x, y⟫_ℝ = 0) :
    ‖x + y‖ ^ 2 = ‖x‖ ^ 2 + ‖y‖ ^ 2
```

In words: if `x` and `y` are perpendicular (their inner product is zero),
then the squared length of `x + y` equals the sum of the squared lengths
of `x` and `y`. A second theorem, `pythagoras_euclidean_plane`, states the
same thing for arrows `u` and `v` in the ordinary plane
(`EuclideanSpace ℝ (Fin 2)`).

## How to check it

You need Lean 4.36.0 and Mathlib v4.36.0 (pinned in `lean-toolchain` and
`lakefile.toml`). From the project root, run:

```
lake exe cache get   # downloads precompiled Mathlib, first time only
lake build           # compiles the proof; succeeds only if it is correct
```

The proof contains no `sorry` and introduces no new axioms. The line
`#print axioms pythagoras` at the end of the file prints the axioms the
proof actually depends on: only the standard Lean axioms (`propext`,
`Classical.choice`, `Quot.sound`).

## Walkthrough of the proof, step by step

The classical statement is `a^2 + b^2 = c^2` for a right triangle with
legs `a` and `b` and hypotenuse `c`. The proof below works with vectors
instead of side lengths, which is the same idea in a more general form:
the legs are the vectors `x` and `y`, the hypotenuse is the vector
`x + y`, and "right angle" means the two vectors are perpendicular.

**Step 1: turn squared lengths into inner products.**
For any vector `v`, the squared length `‖v‖^2` equals the inner product
of `v` with itself, `⟪v, v⟫`. This is the Mathlib lemma
`real_inner_self_eq_norm_sq`. The proof rewrites all three squared norms
in the goal this way, so the goal becomes an equation between inner
products:

```
⟪x + y, x + y⟫ = ⟪x, x⟫ + ⟪y, y⟫
```

**Step 2: expand the left side.**
The inner product is linear in each argument, like ordinary
multiplication distributes over addition. Expanding `⟪x + y, x + y⟫`
gives four terms:

```
⟪x, x⟫ + ⟪x, y⟫ + ⟪y, x⟫ + ⟪y, y⟫
```

This is the vector version of the familiar school algebra
`(a + b)^2 = a^2 + ab + ba + b^2`. In Lean this is the three rewrite
steps `inner_add_left`, `inner_add_right`, `inner_add_right`.

**Step 3: kill the cross terms.**
The two middle terms are the cross terms. For real vectors the inner
product is symmetric, so `⟪y, x⟫ = ⟪x, y⟫`. The hypothesis `h` says
`⟪x, y⟫ = 0`, which is exactly the statement that `x` and `y` are
perpendicular. So both cross terms are zero, and the left side collapses
to `⟪x, x⟫ + ⟪y, y⟫`.

**Step 4: collect what is left.**
What remains is exactly the right side of the goal, so the tactic
`ring` finishes the proof. The whole argument is: expand the square,
use perpendicularity to delete the cross terms, and read off the answer.

A concrete check: take the legs `x = (3, 0)` and `y = (0, 4)`. They are
perpendicular, `‖x‖^2 = 9`, `‖y‖^2 = 16`, and `x + y = (3, 4)` has
squared length `9 + 16 = 25`, so the hypotenuse has length 5. That is
the 3-4-5 triangle.

## How Lean works: a beginner explanation

**What a proof assistant is.** Lean is a program that checks mathematical
proofs the way a compiler checks code. You write a statement and a proof
in the Lean language, and Lean either accepts it or reports an error at
the exact step that fails. A proof that Lean accepts is guaranteed correct
relative to the axioms it uses, because every step is rechecked by a small,
trusted piece of code called the kernel.

**Types and propositions.** In Lean, every object has a type: `3` has type
`ℕ` (natural number), `‖x‖` has type `ℝ` (real number). A mathematical
statement is also a type: the type of the theorem above is the proposition
`‖x + y‖ ^ 2 = ‖x‖ ^ 2 + ‖y‖ ^ 2`. To prove a proposition means to build
a value of that type. So proving and programming are the same activity in
Lean: a proof is a program whose type is the statement it proves.

**Tactics.** Most Lean proofs are written with tactics, which are commands
that transform the current goal. In this file, `rw` rewrites the goal using
an equation (for example, replacing a squared norm by an inner product),
and `ring` proves equalities that follow from the rules of arithmetic.
Each tactic must be valid, or Lean stops with an error. Reading a tactic
proof top to bottom is like reading a recipe: each line changes the goal
until it becomes something obvious.

**The kernel checks the proof.** Tactics are only a convenient way to
build a proof. When the proof is finished, the kernel inspects the final
proof term from scratch, independent of the tactics that produced it. If
the kernel accepts it, the theorem is true in Lean's logic. The command
`#print axioms pythagoras` lists the axioms the kernel needed: for this
proof they are only the standard axioms of Lean itself, which means no
extra assumptions were smuggled in.

**What Mathlib is.** Mathlib is a large community library of formalized
mathematics for Lean, covering algebra, analysis, geometry, number theory
and more. This proof imports one small part of it,
`Mathlib.Analysis.InnerProductSpace.Basic`, which defines inner product
spaces and proves the basic facts used here (linearity of the inner
product, symmetry, and the link between norm and inner product). Using
Mathlib means the proof builds on thousands of already checked results
instead of starting from zero.

## Where Lean is used beyond this

* **Research mathematics.** Large results have been formalized in Lean,
  including the proof of Fermat's Last Theorem (an ongoing project) and
  the classification work behind modern number theory. Formalization
  forces every hidden assumption into the open and produces a proof that
  can be checked by machine.
* **Verifying software and hardware.** Lean can be used to prove that a
  program or a circuit does what it claims. The same kernel that checks
  this proof can check a proof that a piece of code never crashes or that
  a hardware design computes correctly.
* **Cryptography.** Cryptographic protocols and their security proofs are
  increasingly formalized, so that a claimed security guarantee is backed
  by a machine checked proof rather than by a hand written argument alone.
* **AI theorem proving.** Lean is one of the main testbeds for AI systems
  that prove theorems. Because Lean gives instant, reliable feedback (a
  proof either compiles or it does not), it is an ideal environment for
  training and evaluating AI provers.
* **Teaching.** Lean is used in university courses to teach logic and
  proof. Students get immediate feedback on every step, which makes the
  difference between a correct proof and an almost correct one visible
  right away.

## Versions

* Lean: 4.36.0 (see `lean-toolchain`)
* Mathlib: v4.36.0 (see `lakefile.toml`)
* Check command: `lake build`
