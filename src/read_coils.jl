# A line that contains this text ends a preamble, such as the input of another program.
const START_LINE = "** coils_dot_starts_below **"

# The largest distance of the last point of a coil from its first one, in each coordinate and relative to
# the largest coordinate of the coil. Points that are printed with seven digits stay below it.
const CLOSING_TOLERANCE = 1.0e-6

fault(n, text) = throw(ArgumentError("line $n: $text"))

function read_number(n, word)
    # Fortran writes the exponent of a double precision number with `D`.
    value = something(tryparse(Float64, replace(word, r"^([-+.0-9]+)[dD]" => s"\1e")), NaN)
    # `tryparse` also reads hexadecimal numbers, such as `0x10`.
    (isfinite(value) && !contains(word, r"[xX]")) ||
        fault(n, "\"$word\" is not a finite number")
    return value
end

function read_periods(n, line)
    words = split(line)
    i = findfirst(==("periods"), words)
    word = i === nothing ? "" : get(words, i + 1, "")
    nfp = something(tryparse(Int, word; base = 10), 0)
    nfp ≥ 1 ||
        fault(n, "the first line needs the word \"periods\" and an integer of at least 1")
    return nfp
end

# The corners and the current of the coil that ends at line `n`, from all its points and their currents.
function close_coil(n, points, currents)
    N = length(points) - 1
    N ≥ 3 || fault(n, "the coil has $(N + 1) points, and a closed polygon needs at least 4")
    # The last point starts no side, so its current is not used.
    all(==(currents[1]), @view currents[1:N]) ||
        fault(n, "the current changes along the coil")
    extent = maximum(point -> maximum(abs, point), points)
    maximum(abs, points[end] .- points[1]) ≤ CLOSING_TOLERANCE * extent ||
        fault(n, "the last point of the coil is not its first one")
    return [points[j][i] for i in 1:3, j in 1:N], currents[1]
end

"""
    read_coils(source)

Read the coils of a `coils.*` file, the input of MAKEGRID in STELLOPT. `source` is the path of the file or
an `IO`. The result is the named tuple `(; nfp, coils, currents, groups, names)`:

- `nfp` is the number of field periods. The file holds every coil of the device, so nothing has to be
  repeated with it.
- `coils` holds one `Matrix{Float64}` with three rows per coil. Its columns are the corners, without the
  last point of the file, which repeats the first one.
- `currents` holds the current of each coil in the unit of the file, from the first line of the coil.
- `groups` and `names` hold the number and the name of the group of each coil.

The last four have one entry per coil, in the order of the file. A [`BiotSavartField`](@ref) takes currents
times ``μ_0``, and the caller multiplies them: `BiotSavartField(file.coils, μ₀ * file.currents)`.

An `ArgumentError` names the fault of a file that is refused, and its line where one line has it. A fault of
a whole coil has the number of the last line of the coil. A file is refused if

- its first line does not have the word `periods` and an integer of at least 1;
- a line has neither four entries nor at least six, or one of the first four is not a finite number;
- the group of a coil is not an integer, or its name starts with a quote;
- a coil has fewer than four points, or its last point differs from the first one by more than ``10^{-6}``
  of its largest coordinate;
- the current changes along a coil, apart from its last line;
- the file ends inside a coil, or has no coil.

A path that does not exist throws a `SystemError`.

# Examples

```jldoctest
julia> text = \"\"\"
       periods 1
       begin filament
       mirror NIL
        1.0  1.0  0.0  5.0
       -1.0  1.0  0.0  5.0
       -1.0 -1.0  0.0  5.0
        1.0 -1.0  0.0  5.0
        1.0  1.0  0.0  0.0  1  SQUARE
       end
       \"\"\";

julia> file = read_coils(IOBuffer(text));

julia> file.coils[1]
3×4 Matrix{Float64}:
 1.0  -1.0  -1.0   1.0
 1.0   1.0  -1.0  -1.0
 0.0   0.0   0.0   0.0

julia> file.nfp, file.currents, file.groups, file.names
(1, [5.0], [1], ["SQUARE"])
```
"""
function read_coils(source::Union{AbstractString, IO})
    lines = readlines(source)
    start = something(findfirst(contains(START_LINE), lines), 0) + 1
    nfp = read_periods(start, get(lines, start, ""))

    coils, currents = Matrix{Float64}[], Float64[]
    groups, names = Int[], String[]
    # The points of the coil that is being read, and the current of each.
    points, point_currents = NTuple{3, Float64}[], Float64[]
    # The two lines after the first one have a fixed content that carries no data.
    for n in (start + 3):length(lines)
        words = split(lines[n])
        isempty(words) && continue
        startswith(words[1], "end") && break
        (length(words) == 4 || length(words) ≥ 6) ||
            fault(n, "a line needs 4 entries, or at least 6, and has $(length(words))")
        push!(points, ntuple(i -> read_number(n, words[i]), 3))
        push!(point_currents, read_number(n, words[4]))
        length(words) == 4 && continue

        group = tryparse(Int, words[5]; base = 10)
        group === nothing && fault(n, "the group \"$(words[5])\" is not an integer")
        # A name with a blank would be cut at the blank.
        first(words[6]) in ('\'', '"') && fault(n, "a name in quotes is not supported")
        coil, current = close_coil(n, points, point_currents)
        push!(coils, coil)
        push!(currents, current)
        push!(groups, group)
        push!(names, words[6])
        empty!(points)
        empty!(point_currents)
    end
    isempty(points) || throw(ArgumentError("the file ends inside a coil"))
    isempty(coils) && throw(ArgumentError("the file has no coil"))
    return (; nfp, coils, currents, groups, names)
end
