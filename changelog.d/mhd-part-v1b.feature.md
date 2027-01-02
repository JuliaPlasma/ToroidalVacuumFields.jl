- **A reader of coil files.** `read_coils(source)` reads a `coils.*` file, the input of MAKEGRID in STELLOPT,
  from a path or an `IO`. It returns the number of field periods, and the corners, the current, the group and
  the name of the group of every coil. `BiotSavartField(file.coils, μ₀ * file.currents)` is the field of the
  file. The currents have the unit of the file, so the caller multiplies them by `μ₀`.
- **A file that does not describe closed polygons is refused.** The `ArgumentError` names the fault and its
  line. MAKEGRID accepts some of these files: circles given by one line, open wires given by two, a current
  that changes along a coil, and a last point that is not the first one.
