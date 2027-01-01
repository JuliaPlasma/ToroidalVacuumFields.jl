using ToroidalVacuumFields
using Documenter

DocMeta.setdocmeta!(
    ToroidalVacuumFields, :DocTestSetup, :(using ToroidalVacuumFields); recursive = true)

makedocs(;
    modules = [ToroidalVacuumFields],
    authors = "Michael Kraus",
    repo = Remotes.GitHub("JuliaPlasma", "ToroidalVacuumFields.jl"),
    sitename = "ToroidalVacuumFields.jl",
    checkdocs = :exports,
    format = Documenter.HTML(;
        prettyurls = get(ENV, "CI", "false") == "true",
        canonical = "https://JuliaPlasma.github.io/ToroidalVacuumFields.jl",
        edit_link = "main",
        assets = String[]
    ),
    pages = ["Home" => "index.md"]
)

deploydocs(;
    repo = "github.com/JuliaPlasma/ToroidalVacuumFields.jl",
    devbranch = "main"
)
