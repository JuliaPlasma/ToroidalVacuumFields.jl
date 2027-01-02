- **The magnetic field of coils that are closed polygons.** `BiotSavartField(coils, currents)` takes one
  matrix of corners and one current, times `μ₀`, per coil. `ToroidalVacuumFields.magnetic_field(field, x)`
  sums the closed formula for a straight segment over all sides. It is public and not exported, because
  other packages export a function of this name.
- **The formula does not cancel beside a wire.** At a distance `d` of at most a third of the length `L`
  of the nearest side, the relative error is at most `10 L/d` times the machine epsilon.
- **A manual and a mathematical description** of the field, its accuracy, and the error of a polygon in
  place of a smooth coil.
- **Julia 1.13 or newer is required**, and the package depends on `LinearAlgebra` and `StaticArrays`.
