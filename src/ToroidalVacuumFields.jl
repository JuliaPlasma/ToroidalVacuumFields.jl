"""
Vacuum magnetic fields outside toroidal plasmas in Julia: fields of coils, and boundary-integral
solvers for the exterior of a torus.

The package exports the type [`BiotSavartField`](@ref), the field of coils that are closed polygons.
The function [`magnetic_field`](@ref ToroidalVacuumFields.magnetic_field) evaluates a field at a point.
It is public and not exported.
"""
module ToroidalVacuumFields

using LinearAlgebra: cross, dot, norm
using StaticArrays: SVector

export BiotSavartField
public magnetic_field

include("biot_savart.jl")

end
