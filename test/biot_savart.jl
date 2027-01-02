using ForwardDiff
using LinearAlgebra
using OffsetArrays
using StaticArrays
using Test
using ToroidalVacuumFields
using ToroidalVacuumFields: magnetic_field

include("helpers/allocations.jl")

# A regular polygon on the circle of radius `a` about the z axis, counter-clockwise seen from +z.
# The corners are computed in `BigFloat` and rounded once.
function regular_polygon(::Type{T}, N, a) where {T}
    angles = [big(2j) / N for j in 1:N]
    return T.(big(a) .* vcat(cospi.(angles)', sinpi.(angles)', zero(angles)'))
end

# Its field on the axis at the height `z` for the current 1, from the field of a segment at the
# distance d from its line, (sin β₂ - sin β₁) / 4πd, with the angles β of its ends at the foot point.
function axis_field(N, a, z)
    α = big(π) / N
    d² = z^2 + (a * cos(α))^2
    return N * a^2 * sin(α) * cos(α) / (2 * big(π) * d² * sqrt(a^2 + z^2))
end

# A closed curve in space without a symmetry; its extent is about 4.
function space_coil(N)
    s = range(0, 2π; length = N + 1)[1:N]
    return vcat((@. (3 + cos(3s)) * cos(s))', (@. 1.3 * (3 + cos(3s)) * sin(s))',
        (@. 0.8 * sin(3s + 0.4))')
end

# The Biot-Savart integral over each side with a composite Gauss-Legendre rule.
function integrated_field(coil, current, x; order = 20, pieces = 20)
    t, W = eigen(SymTridiagonal(zeros(order), [k / sqrt(4k^2 - 1) for k in 1:(order - 1)]))
    w = W[1, :] .^ 2
    B = zeros(3)
    for (a, b) in zip(eachcol(coil), eachcol(circshift(coil, (0, -1)))), k in 1:pieces

        for (tᵢ, wᵢ) in zip(t, w)
            r = x - a - (k - (1 - tᵢ) / 2) / pieces * (b - a)
            B += wᵢ / pieces * cross(b - a, r) / norm(r)^3
        end
    end
    return current / 4π * B
end

reldiff(a, b) = norm(a - b) / norm(b)

const SQUARE = [1 -1 -1 1; 1 1 -1 -1; 0 0 0 0]

@testset "names" begin
    @test Base.isexported(ToroidalVacuumFields, :BiotSavartField)
    @test Base.ispublic(ToroidalVacuumFields, :magnetic_field)
    @test !Base.isexported(ToroidalVacuumFields, :magnetic_field)
    @test Base.Docs.hasdoc(ToroidalVacuumFields, :BiotSavartField)
    @test Base.Docs.hasdoc(ToroidalVacuumFields, :magnetic_field)
end

@testset "regular polygons on their axis, $T" for T in (Float32, Float64, BigFloat)
    for N in (3, 4, 7, 100), a in T.((1.0e-3, 1, 1.0e3)), h in T.((0, 0.5, -3, 40))
        B = magnetic_field(BiotSavartField([regular_polygon(T, N, a)], T[2]), T[0, 0, a * h])
        exact = 2 * axis_field(N, big(a), big(a * h))
        # Far away the fields of the sides cancel, and the rounding of the corners counts more.
        bound = 20 * (1 + h^2) * eps(T) * exact
        @test B isa SVector{3, T}
        @test abs(B[3] - exact) ≤ bound
        @test hypot(B[1], B[2]) ≤ bound
    end
end

@testset "a coil in space against a Gauss rule" begin
    coil = space_coil(30)
    field = BiotSavartField([coil], [1.7])
    for x in ([0.4, 0.3, 0.2], [6.0, 1.0, -2.0], [-1.0, 4.0, 3.0])
        reference = integrated_field(coil, 1.7, x)
        @test reldiff(integrated_field(coil, 1.7, x; pieces = 10), reference) < 1.0e-13
        @test reldiff(magnetic_field(field, x), reference) < 1.0e-12
    end
end

@testset "several coils" begin
    coils = [
        space_coil(30), regular_polygon(Float64, 12, 2), regular_polygon(Float64, 5, 7)]
    currents = [1.5, -0.3, 2.0]
    x = [0.3, -0.2, 0.4]
    parts = [magnetic_field(BiotSavartField([c], [I]), x)
             for (c, I) in zip(coils, currents)]
    @test reldiff(magnetic_field(BiotSavartField(coils, currents), x), sum(parts)) < 1.0e-14

    # Each of the coils, the currents and the point takes part in the type of the result. The type of
    # the outer vector does not.
    y = Float32.(x)
    wide, narrow = regular_polygon(Float64, 6, 1), regular_polygon(Float32, 3, 2)
    for V in (Matrix{<:Real}, Matrix, Any), mixed in (V[wide, narrow], V[narrow, wide])

        B = magnetic_field(BiotSavartField(mixed, [1, 2]), y)
        parts = [magnetic_field(BiotSavartField([Float64.(c)], [I]), Float64.(y))
                 for (c, I) in zip(mixed, (1, 2))]
        @test B isa SVector{3, Float64}
        @test reldiff(B, sum(parts)) < 1.0e-14
    end
    narrow = regular_polygon(Float32, 6, 1)
    @test magnetic_field(BiotSavartField([narrow], Float32[1]), y) isa SVector{3, Float32}
    @test magnetic_field(BiotSavartField([narrow], [1.0]), y) isa SVector{3, Float64}
    @test magnetic_field(BiotSavartField([narrow], [1]), x) isa SVector{3, Float64}
    @test magnetic_field(BiotSavartField([narrow], [big(1)]), y) isa SVector{3, BigFloat}
end

@testset "the field keeps its own copy of the data" begin
    coil, currents, x = Float64.(SQUARE), [1.0], [0.3, 0.1, 0.2]
    field = BiotSavartField([coil], currents)
    B = magnetic_field(field, x)
    coil .= 7
    currents .= 7
    @test magnetic_field(field, x) == B
end

@testset "Ampère's law" begin
    # The side from (1, 1, 0) to (-1, 1, 0) points in the direction -x, the loop turns about +x.
    # The periodic trapezoidal rule converges geometrically here.
    field = BiotSavartField([SQUARE], [2.5])
    n = 200
    circulation = 2π / n * sum(1:n) do i
        s, c = sincospi(2i / n)
        dot(magnetic_field(field, [0.0, 1 + c / 2, s / 2]), [0.0, -s / 2, c / 2])
    end
    @test circulation≈-2.5 rtol=1.0e-10

    field = BiotSavartField([space_coil(30)], [1.0])
    for x in ([0.4, 0.3, 0.2], [6.0, 1.0, -2.0], [-3.0, 2.5, 1.0])
        D = ForwardDiff.jacobian(y -> magnetic_field(field, y), x)
        @test norm(D - D') < 1.0e-13 * norm(D)
        @test abs(tr(D)) < 1.0e-13 * norm(D)
    end
end

@testset "derivatives with respect to a coil and its current" begin
    coil, x = space_coil(30), [0.4, 0.3, 0.2]
    field(s, I) = magnetic_field(BiotSavartField([s * coil], [I]), x)
    # The field is linear in the current, and homogeneous of degree -1 in the lengths.
    @test reldiff(ForwardDiff.derivative(I -> field(1.0, I), 2.0), field(1.0, 1.0)) <
          1.0e-13
    by_scale = ForwardDiff.derivative(s -> field(s, 1.0), 1.0)
    along_x = ForwardDiff.derivative(
        s -> magnetic_field(BiotSavartField([coil], [1.0]), s * x), 1.0)
    @test reldiff(by_scale, -field(1.0, 1.0) - along_x) < 1.0e-12
end

@testset "polygons on a circle converge with the order 2" begin
    errors = map((20, 40, 80)) do N
        field = BiotSavartField([regular_polygon(Float64, N, 1)], [1.0])
        return magnetic_field(field, zeros(3))[3] - 1 / 2
    end
    @test all(>(0), errors)
    for (coarse, fine) in zip(errors, Base.tail(errors))
        @test 1.98 < log2(coarse / fine) < 2.02
    end
    # The leading term of the error is h²/12 with h = 2π/N.
    @test errors[3]≈(2π / 80)^2 / 12 / 2 rtol=1.0e-2
end

@testset "beside a side, corners in $S and points in $T" for (S, T, decades) in (
    (Float32, Float32, 1:3), (Float64, Float64, 1:6), (Float32, Float64, 1:6))
    # The comparison with the same formula in `BigFloat` measures the rounding alone.
    coil = S[0 1 0.4; 0 0.3 1.1; 0.1 -0.2 0.3]
    field, exact = BiotSavartField([coil], S[1]), BiotSavartField([big.(coil)], [big(1)])
    a, b = SVector{3, T}(coil[:, 1]), SVector{3, T}(coil[:, 2])
    L = norm(b - a)
    n = normalize(cross(b - a, SVector{3, T}(0.2, -0.5, 1)))
    for s in T[0.5, 0.25, 0.01, 0.99], k in decades, m in T[1, 1.7, 3.1]
        d = m * T(10)^-k * L
        x = a + s * (b - a) + d * n
        @test reldiff(magnetic_field(field, x), magnetic_field(exact, big.(x))) ≤
              10 * eps(T) * L / d
    end
end

@testset "far from a coil, $T" for T in (Float32, Float64)
    # The fields of the sides cancel to a fraction of the order 1/R, so the error grows like R.
    coil = T.(space_coil(30))
    field, exact = BiotSavartField([coil], T[1]), BiotSavartField([big.(coil)], [big(1)])
    for R in (10, 100, 1000), i in 1:20

        x = R * normalize(SVector{3, T}(sin(i), cos(2.3i), sin(0.7i + 1)))
        @test reldiff(magnetic_field(field, x), magnetic_field(exact, big.(x))) ≤
              2 * R * eps(T)
    end
end

@testset "refused data" begin
    good = regular_polygon(Float64, 5, 1)
    refuses(message, coils, currents) = @test_throws message BiotSavartField(coils, currents)
    for coils in (Matrix{Float64}[], Matrix[], []), currents in (Float64[], [])

        refuses(r"^ArgumentError: no coil is given", coils, currents)
    end
    refuses(r"^ArgumentError: coil 2 is not a matrix", [good, good[:, 1]], [1.0, 1.0])
    refuses(r"^ArgumentError: the number of currents", [good], [1.0, 2.0])
    refuses(r"^ArgumentError: the number of currents", [good, good], [1.0])
    refuses(r"^ArgumentError: coil 1 has 2 rows", [good[1:2, :]], [1.0])
    refuses(r"^ArgumentError: coil 2 has 4 rows", [good, [good; good[1:1, :]]], [1.0, 1.0])
    refuses(r"^ArgumentError: coil 1 has 2 corners", [good[:, 1:2]], [1.0])
    @test BiotSavartField([good[:, 1:3]], [1.0]) isa BiotSavartField{Float64}
    for value in (NaN, Inf, -Inf)
        for i in 1:3
            bad = copy(good)
            bad[i, 4] = value
            coils = [good, bad]
            refuses(r"^ArgumentError: corner 4 of coil 2 is not finite", coils, [1.0, 1.0])
        end
        currents = [1.0, value]
        refuses(r"^ArgumentError: the current of coil 2 is not finite", [good, good], currents)
    end
    # The promotion of `Real` and `BigFloat` is concrete, the element type of the matrix is not.
    for currents in ([1.0], [big(1.0)])
        refuses(r"^ArgumentError: the element type Real of coil 1", [Matrix{Real}(good)], currents)
    end
    for V in (Any, Complex{Float64})
        refuses(r"^ArgumentError: the element type .* of coil 1", [Matrix{V}(good)], [1.0])
    end
    for V in (Real, Any, Complex{Float64})
        refuses(r"^ArgumentError: the element type .* of the currents", [good], V[1.0])
    end
    # A finite integer can overflow the type of the field.
    refuses(r"^ArgumentError: the current of coil 1 is not finite", [Float16.(good)], [10^6])
    refuses(r"^ArgumentError: corner 1 of coil 2 is not finite",
        Matrix[Float16.(good), fill(10^6, 3, 3)], [1, 1])
    offset = OffsetArray(good, 0:2, 0:4)
    refuses(r"^ArgumentError: offset arrays are not supported", [offset], [1.0])
end

@testset "integers and rational numbers" begin
    for (coil, current) in ((SQUARE, 1), (SQUARE .// 1, 1 // 1))
        B = magnetic_field(BiotSavartField([coil], [current]), [0, 0, 0])
        @test B isa SVector{3, Float64}
        @test B≈[0, 0, sqrt(2) / π] rtol=1.0e-14
    end
end

@testset "a repeated corner adds nothing" begin
    coil, x = regular_polygon(Float64, 5, 1), [0.3, -0.2, 0.4]
    B = magnetic_field(BiotSavartField([coil], [1.0]), x)
    for columns in ([1:5; 1], [1, 2, 2, 3, 4, 5])
        @test reldiff(magnetic_field(BiotSavartField([coil[:, columns]], [1.0]), x), B) <
              1.0e-15
    end
end

@testset "points" begin
    field = BiotSavartField([SQUARE], [1.0])
    @test !any(isfinite, magnetic_field(field, [1.0, 1.0, 0.0]))          # a corner
    @test !any(isfinite, magnetic_field(field, [0.0, 1.0, 0.0]))          # the middle of a side
    on_line = magnetic_field(field, [3.0, 1.0, 0.0])                      # the line of a side
    @test reldiff(on_line, integrated_field(SQUARE, 1.0, [3.0, 1.0, 0.0])) < 1.0e-12
    for i in 1:3, value in (NaN, Inf, -Inf)

        x = [0.1, 0.2, 0.3]
        x[i] = value
        @test all(isnan, magnetic_field(field, x))
    end
    for x in (zeros(2), zeros(4), zeros(SVector{2}), zeros(SVector{4}))
        @test_throws r"^DimensionMismatch: a point has 3 entries" magnetic_field(field, x)
    end
    @test magnetic_field(field, OffsetVector([0.0, 0.0, 0.0], 0:2)) ≈
          magnetic_field(field, [0.0, 0.0, 0.0]) rtol=8 * eps(Float64)

    # A point vector with a non-concrete element type promotes from its entries, not `eltype(x)`.
    b_real_big = magnetic_field(field, Real[big(0.0), 0.0, 0.0])
    @test b_real_big isa SVector{3, BigFloat}
    @test abs(b_real_big[3] - sqrt(big(2)) / big(π)) ≤ 10 * eps(BigFloat)

    field32 = BiotSavartField([Float32.(SQUARE)], Float32[1])
    for V in (Real, AbstractFloat)
        b32 = magnetic_field(field32, V[0.0f0, 0.0f0, 0.0f0])
        @test b32 isa SVector{3, Float32}
        @test b32 ≈ magnetic_field(field32, Float32[0, 0, 0]) rtol=8 * eps(Float32)
    end

    b_union = magnetic_field(field, Union{Float32, Float64}[0.0, 0.0, 0.0])
    @test b_union isa SVector{3, Float64}
    @test b_union ≈ magnetic_field(field, [0.0, 0.0, 0.0]) rtol=8 * eps(Float64)

    coil32 = Float32[0 1 0.4; 0 0.3 1.1; 0.1 -0.2 0.3]
    near32 = BiotSavartField([coil32], Float32[1])
    near_exact = BiotSavartField([big.(coil32)], [big(1)])
    a = SVector{3, Float64}(coil32[:, 1])
    b = SVector{3, Float64}(coil32[:, 2])
    L = norm(b - a)
    n = normalize(cross(b - a, SVector{3, Float64}(0.2, -0.5, 1)))
    d = 1.0e-6 * L
    x_near = a + 0.5 * (b - a) + d * n
    exact_near = magnetic_field(near_exact, big.(x_near))
    b_near_real = magnetic_field(near32, Real[x_near[1], x_near[2], x_near[3]])
    @test b_near_real isa SVector{3, Float64}
    @test reldiff(b_near_real, exact_near) ≤ 10 * eps(Float64) * L / d
    b_near_big = magnetic_field(near32, Real[big(x_near[1]), x_near[2], x_near[3]])
    @test b_near_big isa SVector{3, BigFloat}
    @test reldiff(b_near_big, exact_near) ≤ 10 * eps(Float64) * L / d
end

@testset "types and allocations, $T" for T in (Float32, Float64)
    field = BiotSavartField([regular_polygon(T, 50, 1)], T[1])
    x = SVector{3, T}(0.1, 0.2, 0.3)
    @test (@inferred magnetic_field(field, x)) isa SVector{3, T}
    @test min_allocated(magnetic_field, field, x) == 0
    @test min_allocated(collect, x) > 0
end
