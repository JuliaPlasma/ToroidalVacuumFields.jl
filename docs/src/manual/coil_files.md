# Coil files

Coil sets of stellarators are exchanged as text files with names such as `coils.device`. They are the input
of [MAKEGRID](https://princetonuniversity.github.io/STELLOPT/MAKEGRID.html), a program of STELLOPT.
[`read_coils`](@ref) reads such a file and returns the corners and the currents that a
[`BiotSavartField`](@ref) takes.

## A small file

This file has two square coils in the group 1 and a triangular one in the group 2:

```@example files
text = """
periods 1
begin filament
mirror NIL
  1.0   1.0   0.5   1.0E+05
 -1.0   1.0   0.5   1.0E+05
 -1.0  -1.0   0.5   1.0E+05
  1.0  -1.0   0.5   1.0E+05
  1.0   1.0   0.5   0.0E+00   1  MAIN
  1.0   1.0  -0.5   1.0E+05
 -1.0   1.0  -0.5   1.0E+05
 -1.0  -1.0  -0.5   1.0E+05
  1.0  -1.0  -0.5   1.0E+05
  1.0   1.0  -0.5   0.0E+00   1  MAIN
  0.6   0.0   0.0  -2.0E+04
 -0.3   0.5   0.0  -2.0E+04
 -0.3  -0.5   0.0  -2.0E+04
  0.6   0.0   0.0   0.0E+00   2  TRIM
end
"""
path = joinpath(mktempdir(), "coils.example")
write(path, text)
nothing # hide
```

- The first line has the word `periods` and the number of field periods. The next two lines are not read.
- Every other line is a point of a coil: its Cartesian coordinates ``x``, ``y`` and ``z``, and the current.
- The last line of a coil repeats the first point. It also has the number and the name of the group of the
  coil. Its current belongs to no side of the polygon and is not used.
- The line `end` ends the file.

## Reading it

```@example files
using ToroidalVacuumFields
using ToroidalVacuumFields: magnetic_field

file = read_coils(path)
file.nfp, file.currents, file.groups, file.names
```

`file.coils` holds one matrix per coil. Each column is a corner, and the repeated point is left out:

```@example files
file.coils[3]
```

The coils, the currents, the groups and the names are in the order of the file. `read_coils` also takes an
`IO`, such as `IOBuffer(text)`.

**The currents have the unit of the file**, which the file does not state. A `BiotSavartField` takes currents
times ``μ_0``, so the caller multiplies them. Here the currents are in ampere and the lengths in metres,
and the field is in tesla:

```@example files
μ₀ = 4π * 1e-7
field = BiotSavartField(file.coils, μ₀ * file.currents)
magnetic_field(field, [0.0, 0.0, 0.0])
```

**A file holds every coil of the device.** The number of field periods is information for the caller. No
coil has to be repeated with it.

## Scaling the current of a group

The coils of a group usually have a common power supply. This changes the current of the group 2 by the
factor ``-1/2``:

```@example files
currents = copy(file.currents)
currents[file.groups .== 2] .*= -0.5
currents
```

```@example files
magnetic_field(BiotSavartField(file.coils, μ₀ * currents), [0.0, 0.0, 0.0])
```

To change one group many times, build one field per group. The field is linear in the currents, so the sum
of the fields with their factors is the field of all coils:

```@example files
group_field(g) = BiotSavartField(file.coils[file.groups .== g], μ₀ * file.currents[file.groups .== g])
main, trim = group_field(1), group_field(2)
magnetic_field(main, [0.0, 0.0, 0.0]) - 0.5 * magnetic_field(trim, [0.0, 0.0, 0.0])
```

## Accepted forms

- Line ends of Unix and of Windows, and any number of blanks or tabs between the entries.
- Exponents with `E` or `D`, such as `1.0D+05`.
- A file with other text in front. If a line contains `** coils_dot_starts_below **`, the file starts after
  it.
- Any second and third line.
- Blank lines after the third line. They are skipped.
- Any text after the line `end`, or a file without this line. Every line that starts with `end` counts as
  this line.
- Any finite current on the last line of a coil, and more words after the name of the group.
- A last point that differs from the first one in each coordinate by at most ``10^{-6}`` times the largest
  coordinate of the coil. Points that are printed with seven digits can differ in this way.

Coordinates and currents are read as `Float64`. The number of field periods and the number of a group are
integers, so `3.0` is refused there.

## Refused files

`read_coils` throws an `ArgumentError` for each of these faults:

| fault | line in the message |
|:--|:--|
| no word `periods` with an integer of at least 1 | the first line |
| a coordinate or a current that is no decimal number, `NaN` or infinite, or outside the range of `Float64` | the line |
| a line with fewer than four entries, or with five | the line |
| a group that is not an integer | the last line of the coil |
| a name that starts with a quote | the last line of the coil |
| a current that changes between the lines of a coil before its last one | the last line of the coil |
| a last point that is not the first one | the last line of the coil |
| a coil with one, two or three points | the last line of the coil |
| a coil without a last line before the end | none |
| no coil | none |

The number of a line counts from the start of the file, also where other text is in front:

```@repl files
read_coils(IOBuffer(replace(text, "-0.3   0.5" => "-0.3,  0.5")))
read_coils(IOBuffer(replace(text, "0.6   0.0   0.0   0.0E+00" => "0.6   0.1   0.0   0.0E+00")))
```

A path that does not exist throws a `SystemError`.

Two forms of a coil in MAKEGRID have no counterpart here. There a coil with one line is a circle about the ``z`` axis,
and a coil with two lines is an open straight wire. A `BiotSavartField` has closed polygons only. Replace such
a circle by a [polygon with many corners](@ref "A circular coil in tesla").

MAKEGRID reads some files that `read_coils` refuses. It takes the current of the first line for the whole
coil, and it drops the last point without a comparison. A coil whose current changes, or whose last point is
not the first one, then differs from the one that the file describes.
