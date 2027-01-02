# ToroidalVacuumFields

```@docs
ToroidalVacuumFields
```

Outside a toroidal plasma, currents flow in the coils only. The package computes the field of given
coils. It has no boundary-integral solver: it is under construction.

The manual starts with a [first example](manual/first_example.md). It then describes
[the field of coils](manual/coils.md) with its limits and failures,
[how a coil file is read](manual/coil_files.md),
[how another field joins the package](manual/extending.md) and [the conventions](manual/conventions.md).

The mathematical half derives [the field of closed polygons](mathematics/biot_savart.md): the formula
for a segment, the divergence and the curl, and the error of a polygon in place of a smooth coil.

The [reference](reference.md) holds the docstrings of all public names.
