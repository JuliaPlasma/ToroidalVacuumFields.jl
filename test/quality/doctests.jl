using Documenter
using ToroidalVacuumFields
using Test

DocMeta.setdocmeta!(
    ToroidalVacuumFields, :DocTestSetup, :(using ToroidalVacuumFields); recursive = true)

doctest(ToroidalVacuumFields)
