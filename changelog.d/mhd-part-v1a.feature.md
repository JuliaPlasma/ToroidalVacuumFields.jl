- **The magnetic field of coils that are closed polygons.** `BiotSavartField(coils, currents)` takes one
  matrix of corners and one current, times `μ₀`, per coil. `ToroidalVacuumFields.magnetic_field(field, x)`
  sums the closed formula for a straight segment over all sides. It is public and not exported, because
  other packages export a function of this name.
- **The formula does not cancel beside a wire.** Beside a side of the length `L`, at a distance `d` of at
  most `L/3`, the relative error of the field of this side is at most `10 L/d` times the machine epsilon.
- **A manual and a mathematical description** of the field, its accuracy, and the error of a polygon in
  place of a smooth coil.
- **Julia 1.13 or newer is required**, and the package depends on `LinearAlgebra` and `StaticArrays`.
