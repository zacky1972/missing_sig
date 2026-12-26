# MissingSig

MissingSig is an Elixir project under development for inferring candidate
input and output types of undefined functions from their use in caller code.

The planned analysis gathers constraints from arguments, pattern matches, and
subsequent uses of returned values, without requiring implementations or mocks
for the undefined functions. Type candidates are intended to reflect the
requirements imposed by the analyzed code, with assumptions and undetermined
information made explicit.

The project is currently refining its specification. Type inference is not
implemented yet.

## License

Copyright 2027 University of Kitakyushu

Licensed under the Apache License, Version 2.0.
See [LICENSE](LICENSE.md).
