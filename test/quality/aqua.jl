using Aqua
using ToroidalVacuumFields
using Test

Aqua.test_all(ToroidalVacuumFields)

# Documenter's `checkdocs` reports a docstring that the manual leaves out, but not a public name
# without a docstring.
@test isempty(Docs.undocumented_names(ToroidalVacuumFields))
