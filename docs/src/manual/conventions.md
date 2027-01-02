# Conventions

**The factor ``μ_0``.** The package has ``μ_0 = 1``: the curl of a field is the current density that the
caller gives. Each current is therefore the current of the coil times ``μ_0``. For lengths in metres and
currents in ampere, multiply the currents by ``4π·10^{-7}``, and the field is in tesla.

**The sign of a current.** A current is positive if it flows from a corner to the next one. Look at a flat
coil from the side on which its corners run counter-clockwise: a positive current gives a field inside
the coil that points towards the viewer. This is the right-hand rule. The field does not change if the
order of the corners and the sign of the current are both reversed.

**The storage of corners.** A coil is a matrix with three rows. Each column is a corner, and the rows are
the Cartesian coordinates ``x``, ``y`` and ``z``. A matrix with one corner per row has to be transposed
first, for example with `permutedims`. A matrix of size 3 × 3 is accepted in either layout, so for a coil
with three corners the package cannot detect the wrong one.

**The closed polygon.** The last corner is joined to the first one. The first corner need not be repeated at
the end, and a repeated one changes nothing.

**Points and fields.** A point and a field are vectors of three Cartesian components, in the same axes
as the corners.

**Units.** Apart from ``μ_0`` the package has none. The unit of the field is that of the given currents divided
by the unit of length.
