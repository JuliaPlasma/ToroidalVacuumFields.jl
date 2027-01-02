"""
    BiotSavartField(coils, currents)

The magnetic field of coils whose wires are closed polygons. Evaluate it with
[`magnetic_field`](@ref ToroidalVacuumFields.magnetic_field).

`coils` is a vector of matrices with three rows. The columns of a matrix are the corners of one coil in
Cartesian coordinates, and the last corner is joined to the first one. `currents` holds one number per
coil, the current times ``μ_0``. It is positive if the current flows in the order of the corners.

The constructor copies the data. Their element types, promoted together and made floating-point, give
the element type of the field. An `ArgumentError` is thrown if

- there is no coil, or the number of currents differs from the number of coils;
- an element type is not concrete, such as `Real`;
- a matrix does not have three rows, has fewer than three columns, or has indices that do not start at 1;
- a coordinate or a current is not finite.

# Examples

```jldoctest
julia> square = [1 -1 -1 1; 1 1 -1 -1; 0 0 0 0];

julia> field = BiotSavartField([square], [1]);

julia> ToroidalVacuumFields.magnetic_field(field, [0, 0, 0]) ≈ [0, 0, sqrt(2) / π]
true
```
"""
struct BiotSavartField{T <: Real}
    # One entry per side: its two ends, and the current of its coil.
    starts::Vector{SVector{3, T}}
    ends::Vector{SVector{3, T}}
    currents::Vector{T}

    function BiotSavartField(coils::AbstractVector{<:AbstractMatrix{<:Real}},
            currents::AbstractVector{<:Real})
        isempty(coils) && throw(ArgumentError("no coil is given"))
        length(coils) == length(currents) || throw(ArgumentError(
            "the number of currents, $(length(currents)), is not that of the coils, $(length(coils))"))
        # `float(Real)` is `Float64`, which would round a `BigFloat` in an array of `Real`.
        isconcretetype(eltype(currents)) || throw(ArgumentError(
            "the element type $(eltype(currents)) of the currents is not concrete"))
        for (k, coil) in enumerate(coils)
            isconcretetype(eltype(coil)) || throw(ArgumentError(
                "the element type $(eltype(coil)) of coil $k is not concrete"))
        end
        T = float(mapreduce(eltype, promote_type, coils; init = eltype(currents)))

        starts, ends, side_currents = SVector{3, T}[], SVector{3, T}[], T[]
        for (k, (coil, current)) in enumerate(zip(coils, currents))
            Base.require_one_based_indexing(coil)
            rows, N = size(coil)
            rows == 3 ||
                throw(ArgumentError("coil $k has $rows rows, and a corner needs 3"))
            N ≥ 3 || throw(ArgumentError(
                "coil $k has $N corners, and a closed polygon needs at least 3"))
            corners = [SVector{3, T}(corner) for corner in eachcol(coil)]
            j = findfirst(corner -> !all(isfinite, corner), corners)
            j === nothing || throw(ArgumentError("corner $j of coil $k is not finite"))
            isfinite(current) ||
                throw(ArgumentError("the current of coil $k is not finite"))
            append!(starts, corners)
            append!(ends, circshift(corners, -1))
            append!(side_currents, fill(T(current), N))
        end
        return new{T}(starts, ends, side_currents)
    end
end

# 4π times the field at `x` of the current 1 on the segment from `a` to `b`.
#
# With p = |rₐ||r_b| and q = rₐ⋅r_b, it is (|rₐ| + |r_b|) / (p (p + q)) rₐ × r_b. Beside the segment
# q → -p and the sum p + q cancels. There 1 / (p + q) = (p - q) / |rₐ × r_b|² has no cancellation.
# The product (b - a) × rₐ is equal to rₐ × r_b, and more accurate far from the segment.
function segment_field(x, a, b)
    rₐ, r_b = x - a, x - b
    Rₐ, R_b = norm(rₐ), norm(r_b)
    c = cross(b - a, rₐ)
    p, q = Rₐ * R_b, dot(rₐ, r_b)
    return (Rₐ + R_b) / p * (q < 0 ? (p - q) / dot(c, c) : inv(p + q)) * c
end

"""
    magnetic_field(field, x)

The magnetic field of `field` at the point `x`, a vector of three Cartesian coordinates, as an
`SVector{3}`. Another length of `x` throws a `DimensionMismatch`.

For a [`BiotSavartField`](@ref) this is the sum of the closed formula for a straight segment over all
sides of all coils. Its curl is the current density times ``μ_0``. The element type of the result is
promoted from those of the field and the point.

For a side of the length ``L`` and a point whose perpendicular foot lies on this side, at the distance
``d ≤ L/3``, the relative error of the field of this side is at most ``10\\,L/d`` times the machine
epsilon. The errors of the sides add up, so the relative error of the sum is larger where their fields
cancel.

The field has no value on a wire. At a corner, and at a point of a side that is exact in floating-point
numbers, the result is not finite. Rounded coordinates can place such a point beside the side, where the
result is finite and very large. A `NaN` in `x` gives `NaN` in all components.
"""
function magnetic_field(field::BiotSavartField{T}, x::AbstractVector{<:Real}) where {T}
    length(x) == 3 ||
        throw(DimensionMismatch("a point has 3 entries, and the given one $(length(x))"))
    R = promote_type(T, eltype(x))
    y = SVector{3, R}(x)
    B = zero(SVector{3, R})
    for (a, b, current) in zip(field.starts, field.ends, field.currents)
        B += current * segment_field(y, a, b)
    end
    return B / (4 * R(π))
end
