# ToroidalVacuumFields

[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://JuliaPlasma.github.io/ToroidalVacuumFields.jl/dev/)
[![Build Status](https://github.com/JuliaPlasma/ToroidalVacuumFields.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/JuliaPlasma/ToroidalVacuumFields.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Documentation](https://github.com/JuliaPlasma/ToroidalVacuumFields.jl/actions/workflows/Documenter.yml/badge.svg?branch=main)](https://github.com/JuliaPlasma/ToroidalVacuumFields.jl/actions/workflows/Documenter.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/JuliaPlasma/ToroidalVacuumFields.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/JuliaPlasma/ToroidalVacuumFields.jl)

Vacuum magnetic fields outside toroidal plasmas in Julia: fields of coils, and boundary-integral
solvers for the exterior of a torus. The package holds the field of coils that are closed polygons, and
a reader of `coils.*` files, the input of MAKEGRID in STELLOPT. It has no boundary-integral solver.

```julia
using ToroidalVacuumFields
using ToroidalVacuumFields: magnetic_field

square = [1 -1 -1 1; 1 1 -1 -1; 0 0 0 0]   # the corners of a coil, as columns
field = BiotSavartField([square], [1])     # its current, times μ₀
magnetic_field(field, [0, 0, 0])           # √2/π in the direction z
```

The field of an existing coil set takes two lines. The currents have the unit of the file, here ampere:

```julia
file = read_coils("coils.device")
field = BiotSavartField(file.coils, 4π * 1e-7 * file.currents)
```

The [documentation](https://JuliaPlasma.github.io/ToroidalVacuumFields.jl/dev/) has a manual and the
mathematics of the field. The package requires Julia 1.13.

The package is under construction and is not registered.
