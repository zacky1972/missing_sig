# Copyright 2027 University of Kitakyushu
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

defmodule MissingSig do
  @moduledoc """
  MissingSig is an Elixir project under development for inferring candidate
  input and output types of undefined functions from their use in caller code.

  The planned analysis gathers constraints from arguments, pattern matches, and
  subsequent uses of returned values, without requiring implementations or mocks
  for the undefined functions. Type candidates are intended to reflect the
  requirements imposed by the analyzed code, with assumptions and undetermined
  information made explicit.

  The project is currently refining its specification. Type inference is not
  implemented yet.
  """
end
