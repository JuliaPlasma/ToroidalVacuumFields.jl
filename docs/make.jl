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
    pages = [
        "Home" => "index.md",
        "Manual" => [
            "First example" => "manual/first_example.md",
            "The field of coils" => "manual/coils.md",
            "Coil files" => "manual/coil_files.md",
            "Extending the package" => "manual/extending.md",
            "Conventions" => "manual/conventions.md"
        ],
        "Mathematics" => [
            "The field of closed polygons" => "mathematics/biot_savart.md"
        ],
        "Reference" => "reference.md"
    ]
)

deploydocs(;
    repo = "github.com/JuliaPlasma/ToroidalVacuumFields.jl",
    devbranch = "main"
)
