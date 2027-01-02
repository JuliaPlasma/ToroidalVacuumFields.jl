# The field of closed polygons

This page belongs to [`BiotSavartField`](@ref) and
[`magnetic_field`](@ref ToroidalVacuumFields.magnetic_field). Labels such as `prop:segment` name the
statements of a note on the theory of MHD equilibria, which is not public. The page proves what it uses.

## The problem

Let the current ``I`` flow along a curve ``C``. We have ``μ_0 = 1``, so ``I`` stands for the current times
``μ_0``. For the point ``\mathbf x`` and a point ``\mathbf x'`` of the curve, let

```math
\mathbf r = \mathbf x - \mathbf x', \qquad G = \frac{1}{4π|\mathbf r|}, \qquad
∇'G = \frac{\mathbf r}{4π|\mathbf r|^3} = -∇G,
```

where ``∇'`` acts on ``\mathbf x'``. The vector ``\mathbf r`` points from the current to the point. The field
of the current (`def:biot`) is

```math
\mathbf B(\mathbf x) = I\int_C \frac{d\mathbf l'×\mathbf r}{4π|\mathbf r|^3}, \qquad \mathbf x ∉ C .
```

We look for its value for a closed polygon, for a proof that it is a vacuum field with the right
current, and for its difference from the field of a smooth coil.

## Divergence and curl

These statements are the part of `prop:biot` on line currents. Let ``C`` be piecewise smooth and bounded,
and run from ``\mathbf a`` to ``\mathbf b``. Away from ``C`` the integrands are smooth, so derivatives go under
the integral. With

```math
\mathbf A = I\int_C G\,d\mathbf l'
```

we get ``∇×\mathbf A = I\int_C ∇G×d\mathbf l' = I\int_C d\mathbf l'×∇'G = \mathbf B``. The divergence of a curl is
zero:

```math
∇·\mathbf B = 0 .
```

For the curl, use ``∇×∇×\mathbf A = ∇(∇·\mathbf A) - Δ\mathbf A``. The function ``G`` is harmonic for
``\mathbf x ≠ \mathbf x'``, so ``Δ\mathbf A = 0``. The divergence is the integral of a gradient along the curve,

```math
∇·\mathbf A = I\int_C ∇G·d\mathbf l' = -I\int_C ∇'G·d\mathbf l'
 = I\,\bigl(G(\mathbf x-\mathbf a) - G(\mathbf x-\mathbf b)\bigr),
```

with ``G(\mathbf r) = 1/4π|\mathbf r|``, and therefore

```math
∇×\mathbf B = I\,∇\bigl(G(\mathbf x-\mathbf a) - G(\mathbf x-\mathbf b)\bigr).
```

**Why every polygon is closed.** The right-hand side is zero for all ``\mathbf x`` only if
``\mathbf a = \mathbf b``. The field of an open polygon has a curl in all of space, where no current flows,
so it is no vacuum field. In a closed polygon the terms of neighbouring sides cancel at each corner, and

```math
∇×\mathbf B = 0 \quad\text{away from the wires.}
```

## The field of a segment

Let ``C`` be the segment from ``\mathbf a`` to ``\mathbf b`` with the length ``L > 0`` and the unit tangent
``\mathbf t = (\mathbf b-\mathbf a)/L``. Let

```math
\mathbf r_a = \mathbf x-\mathbf a, \quad \mathbf r_b = \mathbf x-\mathbf b, \quad
R_a = |\mathbf r_a|, \quad R_b = |\mathbf r_b|, \quad p = R_aR_b, \quad q = \mathbf r_a·\mathbf r_b .
```

**The integral.** On the segment ``\mathbf x' = \mathbf a + s\mathbf t``, so ``\mathbf r = \mathbf r_a - s\mathbf t`` and
``d\mathbf l'×\mathbf r = \mathbf t×\mathbf r_a\,ds``. Let ``d = |\mathbf t×\mathbf r_a|`` be the distance from the
line, ``d > 0``, and ``s_0 = \mathbf t·\mathbf r_a`` the position of the foot point. Then
``|\mathbf r|^2 = d^2 + (s-s_0)^2``, and

```math
\mathbf B = \frac{I}{4π}\,\mathbf t×\mathbf r_a\int_0^L \frac{ds}{(d^2+(s-s_0)^2)^{3/2}}
 = \frac{I}{4πd^2}\,\mathbf t×\mathbf r_a\left[\frac{s-s_0}{\sqrt{d^2+(s-s_0)^2}}\right]_0^L
 = \frac{I}{4πd^2}\,\mathbf t×\mathbf r_a
   \left(\frac{\mathbf t·\mathbf r_a}{R_a} - \frac{\mathbf t·\mathbf r_b}{R_b}\right),
```

because ``L - s_0 = -\mathbf t·\mathbf r_b``.

**Without the tangent.** With ``L\mathbf t = \mathbf r_a - \mathbf r_b``, ``L`` times the bracket is

```math
R_a - \frac{q}{R_a} - \frac{q}{R_b} + R_b = (R_a+R_b)\,\frac{p-q}{p} .
```

Further ``L\,\mathbf t×\mathbf r_a = -\mathbf r_b×\mathbf r_a = \mathbf r_a×\mathbf r_b``. Lagrange's identity gives

```math
p^2 - q^2 = |\mathbf r_a×\mathbf r_b|^2 = L^2d^2 .
```

Insert both. This gives the **second form**, and with ``p^2-q^2 = (p-q)(p+q)`` the **first form**:

```math
\mathbf B = \frac{I}{4π}\,\frac{R_a+R_b}{p}\,\frac{p-q}{|\mathbf r_a×\mathbf r_b|^2}\;\mathbf r_a×\mathbf r_b
 \qquad\text{(second form)},
```

```math
\mathbf B = \frac{I}{4π}\,\frac{R_a+R_b}{p\,(p+q)}\;\mathbf r_a×\mathbf r_b
 \qquad\text{(first form)}.
```

The first form is `prop:segment`. Its denominator is zero only where ``q = -p``, which is on the
segment. On the line of the segment but outside of it, ``q = p`` and the product is zero. The field is zero
there, as the integral shows directly. The second form divides by zero on the whole line. Hanson and Hirshman
[derive expressions](@ref "References") whose only singularity is the segment itself.

**The factor and the sign.** For ``d → 0`` at a point beside the inside of the segment, ``R_a + R_b → L`` and
``q → -p``. The second form then has the magnitude ``I/2πd``, the field of an infinite wire. Its
direction is ``\mathbf t×\mathbf r_a``, the right-hand rule. A small circle about one side of a closed
polygon thus has the circulation ``I`` in the limit, since the other sides give a bounded field. The
field has no curl away from the wires. By Stokes' theorem every loop that can be deformed to such a
circle without crossing a wire has the circulation ``I``. This is ``∇×\mathbf B = \mathbf J`` in integral form.

## Rounding

`magnetic_field` takes the first form for ``q ≥ 0`` and the second one for ``q < 0``.

- For ``q ≥ 0`` the sum ``p+q`` has two terms with the same sign. For ``q < 0`` it cancels: beside the segment
  ``p + q = L^2d^2/(p-q)``, so the relative error of ``p+q`` is of the size ``ε\,p^2/L^2d^2``, where ``ε`` is
  the machine epsilon. In the middle of the segment this is ``ε\,L^2/16d^2``.
- The difference ``p-q`` has two terms with the same sign for ``q < 0``. In the second form only the product
  ``\mathbf c = \mathbf r_a×\mathbf r_b`` cancels beside the segment. The norms, ``p-q``, ``|\mathbf c|^2`` and the
  final products are rounded too, with relative errors of the order ``ε``.
- The code computes ``\mathbf c = (\mathbf b-\mathbf a)×\mathbf r_a``, which is equal to it. Far from the segment,
  ``\mathbf r_a×\mathbf r_b`` is a difference of products of the size ``R_a^2``, and its rounding error
  ``ε R_a^2`` is large beside ``|\mathbf c| ≤ LR_a``. The products of the other expression have the size ``LR_a``.
- Beside the segment, each component of ``(\mathbf b-\mathbf a)×\mathbf r_a`` is still a difference of two numbers
  of the size ``LR_a ≤ L(L+d)``, while ``|\mathbf c| = Ld``. Its relative error is of the size ``ε\,L/d``. This
  error, and not ``ε L^2/d^2``, is the largest one that remains.
- Corners and a point of different types are converted to the type of the result first. A difference
  ``\mathbf b-\mathbf a`` in the narrower type would bring the larger ``ε`` of that type into the product.

The fourth item gives the form of the bound ``10\,ε L/d`` for the field of one segment, where the
foot point lies on the segment and ``d ≤ L/3``. Its factor is not derived here.

## A polygon in place of a smooth coil

Let ``\mathbf c(s)`` be a closed curve of class ``C^3`` with the period ``2π``, and ``\mathbf B[\mathbf c]`` its field at
a fixed point ``\mathbf x`` away from the curve. The polygon has the corners ``\mathbf c(s_i)``, ``s_i = ih``,
``h = 2π/N``, and the field ``\mathbf B_h``. With the derivative
``D\mathbf B[\boldsymbol ξ] = \frac{d}{dt}\mathbf B[\mathbf c + t\boldsymbol ξ]`` at ``t = 0``, the claim
(`prop:polygon`) is

```math
\mathbf B_h = \mathbf B[\mathbf c] + \frac{h^2}{12}\,D\mathbf B[\mathbf c''] + O(h^3) .
```

**The polygon as a perturbed curve.** The polygon is the curve ``\mathbf c+\mathbf e``, the piecewise linear
interpolant of ``\mathbf c``. The error of linear interpolation is, for ``s_i ≤ s ≤ s_{i+1}``,

```math
\mathbf e(s) = \tfrac12\,(s-s_i)(s_{i+1}-s)\,\mathbf c''(s) + O(h^3), \qquad
\mathbf e = O(h^2), \quad \mathbf e' = O(h) .
```

**Expansion.** Let ``\mathbf k(\mathbf y) = (\mathbf x-\mathbf y)/4π|\mathbf x-\mathbf y|^3``. The field is
``\mathbf B[\mathbf c] = I\oint \mathbf c'×\mathbf k(\mathbf c)\,ds``, linear in ``\mathbf c'``. The terms of second order in the
perturbation are products of ``\mathbf e`` with ``\mathbf e`` or with ``\mathbf e'``. They are ``O(h^3)``, so
``\mathbf B_h = \mathbf B[\mathbf c] + D\mathbf B[\mathbf e] + O(h^3)``.

**Integration by parts.** The term of first order is

```math
D\mathbf B[\mathbf e] = I\oint \bigl(\mathbf e'×\mathbf k(\mathbf c) + \mathbf c'×(D\mathbf k\,\mathbf e)\bigr)ds
 = I\oint \bigl(\mathbf c'×(D\mathbf k\,\mathbf e) - \mathbf e×(D\mathbf k\,\mathbf c')\bigr)ds
 = \oint \mathsf g(s)\,\mathbf e(s)\,ds,
```

since ``\mathbf e`` is continuous, periodic and piecewise smooth. The matrix ``\mathsf g`` depends on
``\mathbf c`` and ``\mathbf c'`` and is of class ``C^1``. The large derivative ``\mathbf e'`` is gone.

**The integral over one interval.** With ``\int_{s_i}^{s_{i+1}}(s-s_i)(s_{i+1}-s)\,ds = h^3/6``, the interval gives
``\frac{h^3}{12}\,\mathsf g(s_i)\,\mathbf c''(s_i) + O(h^4)``. The sum over the ``N = 2π/h`` intervals is
``\frac{h^2}{12}`` times a Riemann sum with the error ``O(h)``:

```math
D\mathbf B[\mathbf e] = \frac{h^2}{12}\oint \mathsf g\,\mathbf c''\,ds + O(h^3)
 = \frac{h^2}{12}\,D\mathbf B[\mathbf c''] + O(h^3) .
```

The order is thus 2. The constant contains the distance of the point from the curve: the derivatives of
``\mathbf k`` grow as the point approaches it, and the expansion holds only while ``h\,|\mathbf c'|`` is small
against this distance. A curve with a corner is not in the class ``C^3``, but if the corner is a corner of the
polygon, the argument holds on each smooth piece, with the same order.

**A circle.** For ``\mathbf c'' = -\mathbf c`` and the centre ``\mathbf x = 0``, the field of ``(1-t)\,\mathbf c`` is
``\mathbf B[\mathbf c]/(1-t)``, so ``D\mathbf B[-\mathbf c] = \mathbf B[\mathbf c]`` and the relative error is ``h^2/12``. The field of the
regular polygon confirms this. Its sides have the distance ``a\cos α`` from the centre with ``α = π/N``, and each
one gives ``2I\sin α/(4πa\cos α)``. The sum is

```math
B = \frac{N I\tan α}{2πa} = \frac{I}{2a}\,\frac{\tan α}{α} = \frac{I}{2a}\left(1 + \frac{α^2}{3} + …\right),
\qquad \frac{α^2}{3} = \frac{h^2}{12} .
```

On the axis, at the height ``z``, a side has the distance ``D = \sqrt{z^2+a^2\cos^2α}`` and its ends the distance
``\sqrt{a^2+z^2}``. Only the component along the axis, the fraction ``a\cos α/D``, remains in the sum:

```math
B_z = \frac{N I a^2\sin α\cos α}{2πD^2\sqrt{a^2+z^2}} .
```

The tests compare the code with this formula.

## What is proved, measured and assumed

| statement | status |
|:--|:--|
| The divergence, the curl and both forms of the field of a segment | proved above |
| The order 2 of a polygon and its leading term | proved above for curves of class ``C^3``; the tests measure both for a circle |
| The size ``ε L/d`` of the rounding beside a side | estimated above |
| The factor 10 in the bound ``10\,ε L/d`` | measured in the tests beside a side of a triangle with sides of similar lengths, for ``d/L`` between ``10^{-6}`` and 0.31 in `Float64`, also with corners in `Float32`, and from ``10^{-3}`` in `Float32` |
| A relative error that grows in proportion to the distance from a coil | measured in the tests for one coil, up to about 200 times its size |
| The field of a polygon without a symmetry | compared in the tests with a Gauss rule on each side, which uses no closed formula |

None of these statements has a formal proof.

## References

- J. D. Hanson and S. P. Hirshman, *Compact expressions for the Biot–Savart fields of a filamentary
  segment*, Physics of Plasmas, 2002,
  [doi:10.1063/1.1507589](https://doi.org/10.1063/1.1507589).
