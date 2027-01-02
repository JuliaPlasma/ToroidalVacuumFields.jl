# Extending the package

[`magnetic_field`](@ref ToroidalVacuumFields.magnetic_field) is the one function that a field defines.
A new field is a type with a method

```julia
ToroidalVacuumFields.magnetic_field(field::MyField, x::AbstractVector{<:Real})
```

that returns the field at the point `x`, in Cartesian coordinates, as an `SVector{3}`, and throws a
`DimensionMismatch` if `x` does not have three entries. There is no abstract type to inherit from. The
[conventions](conventions.md) on ``μ_0`` and the signs hold for every field.

## A complete field

An infinite straight wire along the ``z`` axis with the current ``I`` has the field
``I/2πR`` in the direction of the azimuth, at the distance ``R`` from the axis:

```@example extending
using ToroidalVacuumFields, StaticArrays
using ToroidalVacuumFields: magnetic_field

struct StraightWire{T <: AbstractFloat}
    current::T        # times μ₀, positive in the direction +z
end

function ToroidalVacuumFields.magnetic_field(
        wire::StraightWire{T}, x::AbstractVector{<:Real}) where {T}
    length(x) == 3 ||
        throw(DimensionMismatch("a point has 3 entries, and the given one $(length(x))"))
    # The point and π are converted first, so that nothing is rounded in a narrower type.
    x1, x2, x3 = x
    S = promote_type(T, typeof(x1), typeof(x2), typeof(x3))
    y = SVector{3, S}(x1, x2, x3)
    R² = y[1]^2 + y[2]^2
    return wire.current / (2 * S(π) * R²) * SVector(-y[2], y[1], zero(S))
end

magnetic_field(StraightWire(1.0), [2.0, 0.0, 0.0])
```

## A test for every field

Ampère's law holds for every field with the right sign and the right factor: the integral of the field
along a closed loop is the current through the loop times ``μ_0``, positive in the direction of the
right-hand rule. The function works for any field of the package. Its loop is a circle about the line
``x = c``, ``y = 0`` in the direction ``+z``:

```@example extending
using LinearAlgebra: dot

function circulation(field, c, r; n = 200)
    return 2π / n * sum(1:n) do i
        s, k = sincospi(2i / n)
        dot(magnetic_field(field, SVector(c + r * k, r * s, 0.0)), SVector(-r * s, r * k, 0.0))
    end
end

circulation(StraightWire(1.5), 0.2, 1.0)
```

The side from ``(1, 0, -1)`` to ``(1, 0, 1)`` of this coil passes through the loop upwards:

```@example extending
frame = BiotSavartField([[1 1 -1 -1; 0 0 0 0; -1 1 1 -1]], [1.5])
circulation(frame, 1.0, 0.5)
```

A loop that encloses no current gives zero up to rounding:

```@example extending
abs(circulation(StraightWire(1.5), 3.0, 1.0)) < 1e-14
```

A test of the magnitude alone does not see a wrong sign. The circulation does.
