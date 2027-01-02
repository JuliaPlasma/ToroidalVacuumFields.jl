# The field of coils

[`BiotSavartField`](@ref) holds coils whose wires are closed polygons without a thickness.
[`magnetic_field`](@ref ToroidalVacuumFields.magnetic_field) sums the field of all their sides at one
point. The field of a side has a closed formula, so the result is the field of the polygons up to
rounding, and there is no parameter to choose.

## Several coils

A field takes a vector of coils and a vector with one current per coil. The coils may have different
numbers of corners:

```@example coils
using ToroidalVacuumFields
using ToroidalVacuumFields: magnetic_field

ring(N, a, z) = [(a * cos(2π * j / N), a * sin(2π * j / N), z)[i] for i in 1:3, j in 1:N]
upper, lower = ring(60, 1.0, 0.5), ring(80, 1.0, -0.5)

pair = BiotSavartField([upper, lower], [1.0, 1.0])
magnetic_field(pair, [0.0, 0.0, 0.0])
```

With opposite currents, the two rings form a cusp, whose field vanishes near the centre. What remains
is the difference between a polygon with 60 and one with 80 corners:

```@example coils
cusp = BiotSavartField([upper, lower], [1.0, -1.0])
magnetic_field(cusp, [0.0, 0.0, 0.0])
```

A coil with several turns is one closed polygon that runs through all of them, or one polygon with the
current times the number of turns. For a file with one current per coil, each coil is one matrix.
[`read_coils`](@ref) reads [such a file](coil_files.md).

## Many points

`magnetic_field` takes one point. A loop or a comprehension takes many:

```@example coils
[magnetic_field(pair, [x, 0.0, 0.0])[3] for x in 0.0:0.2:0.8]
```

The cost of a call is proportional to the number of sides. A call with an `SVector` of `StaticArrays`
as the point allocates no memory in `Float32` and `Float64`. The package starts no threads, and the
function changes nothing, so a caller can evaluate points in parallel.

## Number types

The element types of the coils and the currents are promoted together and made floating-point. The
type of the point joins them in each call. Data and a point in `Float32` give a result in `Float32`.
Integers give `Float64`. One vector can hold coils of different types, such as a `Matrix{Float64}` and a
`Matrix{Float32}`. `BigFloat` and the dual numbers of `ForwardDiff` work too, for the point, for
the corners and for the currents. `ForwardDiff.jacobian(x -> magnetic_field(field, x), x)` is thus the
derivative of the field at the point `x`.

## Accuracy

**Beside a wire.** Let a side have the length ``L``, and let the perpendicular from the point meet it at the
distance ``d ≤ L/3``. The relative error of the field of this side is at most ``10\,L/d`` times the machine
epsilon ``ε`` of the element type of the result. Near the wire of a coil with sides of 0.1 m, at the
distance 1 mm, this is ``1000\,ε``. At a distance much larger than ``L`` this bound does not hold, because
the rounding of the result itself is larger than it. The errors of all sides add up. Relative to the field
of the coils, the error can exceed this bound where the fields of the sides cancel, or where a much longer
side is about as near.

**Far from a coil.** The fields of the sides cancel each other at a large distance, and the relative
error grows in proportion to it. For a coil in space whose corners are less than 5 from the origin, the
tests find the error below ``2R\,ε`` at the distances ``R = 10``, ``100`` and ``1000``.

**In place of a smooth coil.** The error from the polygon is usually much larger than the rounding. It is
of the second order in the length of the sides, and
[its leading term](@ref "A polygon in place of a smooth coil") is known. Close to the coil it is larger,
and at a distance comparable to the length of a side the polygon is no approximation of the smooth coil.

**The range of lengths.** The tests cover coils of a size from ``10^{-3}`` to ``10^3`` in `Float32`,
`Float64` and `BigFloat`. Lengths for which a fourth power overflows or underflows are not supported.

## Limits

- A wire has no thickness. Inside a real conductor the field is finite, and here it grows without bound
  towards the wire.
- Every polygon is closed. The field of an open one has a
  [curl where no current flows](@ref "Divergence and curl"). If the last corner repeats the first one,
  the additional side has the length zero and adds nothing.
- There are no symmetries: the caller gives every coil of the device.
- The package has no function for the vector potential.

## Failures

The constructor throws an `ArgumentError` for data that give no closed polygon or no field:

```@repl coils
BiotSavartField([upper[:, 1:2]], [1.0])
BiotSavartField([upper'], [1.0])
BiotSavartField([upper, lower], [1.0])
```

It also refuses an empty vector of coils, a coil that is not a matrix, and a coordinate or a current that
is `NaN` or infinite in the element type of the field. The element type of each matrix and of the vector
of currents has to be a concrete real type, so `Matrix{Real}` and `Matrix{Any}` are refused. Convert such
an array first, for example with `Float64.(coil)`.

An evaluation fails in these cases:

| point | result |
|:--|:--|
| a corner | not finite |
| on a side, where the coordinates and their differences are exact | not finite |
| on a side, where a coordinate or a difference is rounded | often finite and very large, without an error |
| a `NaN` or an infinite coordinate | `NaN` in all components |
| a vector whose length is not 3 | `DimensionMismatch` |

The differences are those between the two corners of the side, and between the point and each corner.
The field has no value on a wire, and a test for it at every side would cost time in every call. In the
third case the rounding has the effect of a distance of about ``ε`` from the side:

```@example coils
square = BiotSavartField([[1 -1 -1 1; 1 1 -1 -1; 0 0 0 0]], [1])
magnetic_field(square, [0.0, 1.0, 0.0]), magnetic_field(square, [0.0, 1.0 + eps(), 0.0])
```

On the line of a side but outside the side, the field is regular:

```@example coils
magnetic_field(square, [3.0, 1.0, 0.0])
```
