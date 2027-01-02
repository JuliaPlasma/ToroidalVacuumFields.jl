# First example

A square coil has its corners at ``(±1, ±1, 0)`` and carries the current 1. Each column of the matrix
is a corner. The last one is joined to the first one:

```@example first
using ToroidalVacuumFields
using ToroidalVacuumFields: magnetic_field

square = [1 -1 -1  1
          1  1 -1 -1
          0  0  0  0]
field = BiotSavartField([square], [1])
magnetic_field(field, [0, 0, 0])
```

The corners run counter-clockwise seen from ``+z``, so the field in the centre points to ``+z``. Its
value can be checked by hand. The centre has the distance ``d = 1`` from each side and sees each half of
a side under the angle ``π/4``. One side gives ``2\sin(π/4)/4πd``, and the four sides give ``\sqrt2/π``:

```@example first
sqrt(2) / π
```

## A circular coil in tesla

A circle is replaced by a polygon. This function puts ``N`` corners on a circle with the radius ``a``:

```@example first
circle(N, a) = [a * f(2π * j / N) for f in (cos, sin, zero), j in 1:N]
nothing # hide
```

The currents are given times ``μ_0``. With lengths in metres and ``4π·10^{-7}`` times the current in
ampere, the field is in tesla. A coil with the radius 0.5 m and the current 1000 A has the field
``μ_0I/2a`` in its centre:

```@example first
μ₀I = 4π * 1e-7 * 1000
B = magnetic_field(BiotSavartField([circle(100, 0.5)], [μ₀I]), [0, 0, 0])
B[3], μ₀I / (2 * 0.5)
```

The two numbers differ because the polygon is not the circle. The
[error of the polygon](@ref "A polygon in place of a smooth coil") falls like ``1/N^2``. Twice as many
corners give a quarter of the relative error:

```@example first
relative_error(N) = magnetic_field(BiotSavartField([circle(N, 0.5)], [μ₀I]), [0, 0, 0])[3] / μ₀I - 1
[relative_error(N) for N in (50, 100, 200)]
```

[The field of coils](coils.md) describes several coils, the accuracy and the failures.
