using Test
using ToroidalVacuumFields
using ToroidalVacuumFields: magnetic_field

# The file has two coils with different numbers of corners, and every entry of a coil differs from that
# of the other one. Lines 1 to 3 are the header, 4 to 8 the first coil and 9 to 12 the second one.
const HEADER = """
periods 3
begin filament
mirror NIL
"""
const FIRST = """
0.5 0.0 0.25 4.0
2.0 0.0 0.25 4.0
2.0 1.5 0.25 4.0
0.5 1.5 0.75 4.0
0.5 0.0 0.25 0.0 6 MAIN
"""
const SECOND = """
  5.0E+00  1.0E+00 -1.0E+00 -1.5E+00
  6.0E+00  1.0E+00 -1.0E+00 -1.5E+00
  6.0E+00  3.0E+00 -2.0E+00 -1.5E+00
  5.0E+00  1.0E+00 -1.0E+00  0.0E+00   2  trim_a
"""
const FILE = HEADER * FIRST * SECOND * "end\n"
const COILS = [[0.5 2 2 0.5; 0 0 1.5 1.5; 0.25 0.25 0.25 0.75], [5.0 6 6; 1 1 3; -1 -1 -2]]

read_text(text) = read_coils(IOBuffer(text))

# `replace` leaves a text without the pattern as it is, and a test of it would test nothing.
function edit(text, change)
    @assert occursin(first(change), text)
    return replace(text, change; count = 1)
end

refuses(message, text) = @test_throws message read_text(text)

@testset "names" begin
    is_exported(name) = Base.isexported(ToroidalVacuumFields, name)
    @test Set(filter(is_exported, names(ToroidalVacuumFields))) ==
          Set([:ToroidalVacuumFields, :BiotSavartField, :read_coils])
    @test Base.Docs.hasdoc(ToroidalVacuumFields, :read_coils)
end

@testset "the content of a file" begin
    file = read_text(FILE)
    @test keys(file) == (:nfp, :coils, :currents, :groups, :names)
    @test file.nfp === 3
    @test file.coils isa Vector{Matrix{Float64}}
    @test file.coils == COILS
    @test file.currents isa Vector{Float64}
    @test file.currents == [4.0, -1.5]
    @test file.groups isa Vector{Int}
    @test file.groups == [6, 2]
    @test file.names isa Vector{String}
    @test file.names == ["MAIN", "trim_a"]
    @test (@inferred read_text(FILE)) == file

    mktempdir() do directory
        path = joinpath(directory, "coils.test")
        write(path, FILE)
        @test read_coils(path) == file
        @test read_coils(SubString(path)) == file
        missing_path = joinpath(directory, "coils.none")
        @test_throws r"^SystemError: opening file" read_coils(missing_path)
    end

    x = [0.3, -0.4, 1.0]
    by_hand = magnetic_field(BiotSavartField(COILS, [4.0, -1.5]), x)
    @test magnetic_field(BiotSavartField(file.coils, file.currents), x) == by_hand
end

@testset "forms of the same file" begin
    file = read_text(FILE)
    rounded = "0.5 0.0 0.25 0.0 6" => "0.5000000000000001 1e-16 0.25 0.0 6"
    forms = [
        "line ends of Windows" => replace(FILE, "\n" => "\r\n"),
        "exponents with D" => replace(FILE, "E+00" => "D+00"),
        "exponents with d" => replace(FILE, "E+00" => "d0"),
        "a preamble" => "&INPUT\nperiods 9\n/\n** coils_dot_starts_below **\n" * FILE,
        "text on the start line" => "! ** coils_dot_starts_below ** !\n" * FILE,
        "words around the periods" => edit(FILE, "periods 3" => " the periods 3 of it"),
        "another second line" => edit(FILE, "begin filament" => ""),
        "another third line" => edit(FILE, "mirror NIL" => "1.0 2.0 3.0"),
        "blank lines between the coils" => edit(FILE, "MAIN\n" => "MAIN\n\n  \t\n"),
        "a blank line inside a coil" => edit(FILE, "0.25 4.0\n" => "0.25 4.0\n\n"),
        "a blank line before the end" => edit(FILE, "end\n" => "\nend\n"),
        "text after the end" => FILE * "0.0 0.0 0.0 1.0\nnotes\n",
        "a coil after the end" => FILE * FIRST,
        "another word for the end" => edit(FILE, "end\n" => "  end_of_coils\nnotes\n"),
        "no end" => HEADER * FIRST * SECOND,
        "no end and no last line end" => HEADER * FIRST * chomp(SECOND),
        "the current on the last line" => edit(FILE, "0.0 6 MAIN" => "4.0 6 MAIN"),
        "another current on the last line" => edit(FILE, "0.0 6 MAIN" => "-7.0 6 MAIN"),
        "words after the name" => edit(FILE, "6 MAIN" => "6 MAIN and 'a remark'"),
        "a rounded last point" => edit(FILE, rounded)
    ]
    @testset "$form" for (form, text) in forms
        @test read_text(text) == file
    end
end

@testset "the tolerance of the last point" begin
    # The largest coordinate of the first coil is 2, in x, and the tolerance 2e-6 in each coordinate.
    function shifted(i, shift)
        point = [0.5, 0.0, 0.25]
        point[i] += shift
        return edit(FILE, "0.5 0.0 0.25 0.0 6" => join(point, " ") * " 0.0 6")
    end
    for i in 1:3, direction in (-1, 1)

        @test read_text(shifted(i, direction * 1.9e-6)).coils == COILS
        refuses(r"^ArgumentError: line 8: the last point of the coil is not its first one",
            shifted(i, direction * 2.1e-6))
    end
    # The largest coordinate counts by its magnitude: here it is -100, and the tolerance 1e-4.
    far = "0 0 -100 1\n1 0 -100 1\n1 1 -100 1\n0 5e-5 -100 0 1 FAR\n"
    @test read_text(HEADER * far).coils == [[0.0 1 1; 0 0 1; -100 -100 -100]]
end

@testset "faults with a line" begin
    headers = ["", "periods", "periods 0", "periods -3", "periods 2.5", "periods three"]
    for header in [headers; "periods 0x3"; "begin filament"; "superperiods 3"]
        refuses(r"^ArgumentError: line 1: the first line needs the word \"periods\"",
            edit(FILE, "periods 3" => header))
    end
    refuses(r"^ArgumentError: line 1: the first line needs", "")
    @test read_text(edit(FILE, "periods 3" => "periods 1")).nfp == 1

    # Each of the four columns is a number.
    for i in 1:4, word in ("zero", "1.0,", "NaN", "Inf", "-Inf", "1e400", "0x10", "0X10")

        entries = ["2.0", "1.5", "0.25", "4.0"]
        entries[i] = word
        refuses(ArgumentError("line 6: \"$word\" is not a finite number"),
            edit(FILE, "2.0 1.5 0.25 4.0" => join(entries, " ")))
    end

    for (count, line) in (1 => "2.0", 3 => "2.0 1.5 0.25", 5 => "2.0 1.5 0.25 4.0 6")
        refuses(Regex("^ArgumentError: line 6: a line needs 4 entries.* has $count\$"),
            edit(FILE, "2.0 1.5 0.25 4.0" => line))
    end
    refuses(r"^ArgumentError: line 8: a line needs 4 entries", edit(FILE, "6 MAIN" => "6"))

    for group in ("MAIN", "6.0", "0x6")
        refuses(Regex("^ArgumentError: line 8: the group \"$group\" is not an integer"),
            edit(FILE, "6 MAIN" => "$group MAIN"))
    end
    @test read_text(edit(FILE, "6 MAIN" => "-6 MAIN")).groups == [-6, 2]

    for name in ("'MAIN'", "'MAIN A'", "\"MAIN\"", "\"MAIN A\"")
        refuses(r"^ArgumentError: line 8: a name in quotes",
            edit(FILE, "6 MAIN" => "6 $name"))
    end
    @test read_text(edit(FILE, "6 MAIN" => "6 MAIN'")).names == ["MAIN'", "trim_a"]

    # The current of each line but the last one is compared.
    for point in ("2.0 0.0 0.25", "2.0 1.5 0.25", "0.5 1.5 0.75")
        refuses(r"^ArgumentError: line 8: the current changes along the coil",
            edit(FILE, "$point 4.0" => "$point 4.5"))
    end
end

@testset "coils with too few points" begin
    points = ["0.0 0.0 1.0 3.0", "1.0 0.0 1.0 3.0", "1.0 1.0 1.0 3.0"]
    closing = "0.0 0.0 1.0 0.0 1 FEW\n"
    for count in 1:3
        coil = join(points[1:(count - 1)] .* "\n") * closing
        # The fault has the number of the coil's last line, here after the first coil of the file.
        refuses(Regex("^ArgumentError: line $(8 + count): the coil has $count points"),
            HEADER * FIRST * coil * "end\n")
    end
    @test size(only(read_text(HEADER * join(points .* "\n") * closing).coils)) == (3, 3)
end

@testset "line numbers count from the start of the file" begin
    preamble = "a title\n\n** coils_dot_starts_below **\n"
    refuses(r"^ArgumentError: line 4: the first line needs",
        preamble * edit(FILE, "periods 3" => "periods 0"))
    refuses(r"^ArgumentError: line 9: \"zero\"",
        preamble * edit(FILE, "2.0 1.5" => "2.0 zero"))
    refuses(r"^ArgumentError: line 12: the current changes",
        preamble * edit(FILE, "2.0 1.5 0.25 4.0\n" => "\n2.0 1.5 0.25 4.5\n"))
end

@testset "faults of the whole file" begin
    for ending in ("end\n", "")
        refuses(r"^ArgumentError: the file ends inside a coil",
            HEADER * FIRST * "5.0 1.0 -1.0 -1.5\n" * ending)
        refuses(r"^ArgumentError: the file ends inside a coil",
            HEADER * "5.0 1.0 -1.0 -1.5\n" * ending)
        refuses(r"^ArgumentError: the file has no coil", HEADER * ending)
    end
    refuses(r"^ArgumentError: the file has no coil", "periods 3\n")
end
