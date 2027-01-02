"""
Vacuum magnetic fields outside toroidal plasmas in Julia: fields of coils.

The package exports the type [`BiotSavartField`](@ref), the field of coils that are closed polygons.
The function [`magnetic_field`](@ref ToroidalVacuumFields.magnetic_field) evaluates a field at a point.
It is public and not exported. The exported function [`read_coils`](@ref) reads the coils of a `coils.*` file.
"""
module ToroidalVacuumFields

using LinearAlgebra: cross, dot, norm
using StaticArrays: SVector

export BiotSavartField
export read_coils
public magnetic_field

include("biot_savart.jl")
include("read_coils.jl")

end
