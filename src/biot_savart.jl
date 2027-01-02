"""
    BiotSavartField(coils, currents)

The magnetic field of coils whose wires are closed polygons. Evaluate it with
[`magnetic_field`](@ref ToroidalVacuumFields.magnetic_field).

`coils` is a vector of matrices with three rows. The columns of a matrix are the corners of one coil in
Cartesian coordinates, and the last corner is joined to the first one. `currents` holds one number per
coil, the current times ``μ_0``. It is positive if the current flows in the order of the corners.

The constructor copies the data. The element types of the matrices and of `currents`, promoted together
and made floating-point, give the element type of the field. An `ArgumentError` is thrown if

- there is no coil, or the number of currents differs from the number of coils;
- a coil is not a matrix;
- the element type of a matrix or of `currents` is no concrete real type: `Real` and `Any` are refused;
- a matrix does not have three rows, has fewer than three columns, or has indices that do not start at 1;
- a coordinate or a current is not finite in the element type of the field.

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

    # A vector that collects coils of different types has the element type `Matrix` or `Any`, so the
    # signature accepts every vector and the body tests its entries.
    function BiotSavartField(coils::AbstractVector, currents::AbstractVector)
        isempty(coils) && throw(ArgumentError("no coil is given"))
        length(coils) == length(currents) || throw(ArgumentError(
            "the number of currents, $(length(currents)), is not that of the coils, $(length(coils))"))
        # `float(Real)` is `Float64`, which would round a `BigFloat` in an array of `Real`.
        is_number_type(S) = S <: Real && isconcretetype(S)
        is_number_type(eltype(currents)) || throw(ArgumentError(
            "the element type $(eltype(currents)) of the currents is not a concrete real type"))
        for (k, coil) in enumerate(coils)
            coil isa AbstractMatrix || throw(ArgumentError("coil $k is not a matrix"))
            is_number_type(eltype(coil)) || throw(ArgumentError(
                "the element type $(eltype(coil)) of coil $k is not a concrete real type"))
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
            # A finite integer can overflow `T`.
            isfinite(T(current)) ||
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

function _magnetic_field(field::BiotSavartField, y::SVector{3, R}) where {R}
    B = zero(SVector{3, R})
    for (a, b, current) in zip(field.starts, field.ends, field.currents)
        # The conversion comes before the difference b - a, which would be rounded in `T`.
        B += current * segment_field(y, SVector{3, R}(a), SVector{3, R}(b))
    end
    return B / (4 * R(π))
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
epsilon of the element type of the result. The errors of the sides add up, so the relative error of the
sum is larger where their fields cancel.

The field has no value on a wire. At a corner the result is not finite. The same holds on a side if the
coordinates of the point and the corners, and the differences between them, are exact in floating-point
numbers. Otherwise rounding can place the point beside the side, where the result is finite and very
large. A `NaN` or an infinite coordinate in `x` gives `NaN` in all components.
"""
function magnetic_field(field::BiotSavartField{T}, x::AbstractVector{<:Real}) where {T}
    length(x) == 3 ||
        throw(DimensionMismatch("a point has 3 entries, and the given one $(length(x))"))
    x1, x2, x3 = x
    R = promote_type(T, typeof(x1), typeof(x2), typeof(x3))
    return _magnetic_field(field, SVector{3, R}(x1, x2, x3))
end
