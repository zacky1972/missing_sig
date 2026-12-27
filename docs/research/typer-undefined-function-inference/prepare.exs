# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

# Research-only bridge for the known fixture. Compilation may run module-body
# code or macros; this is not a general parser for untrusted source.
[fixture, output_directory] = System.argv()
output_directory = Path.expand(output_directory)
File.mkdir_p!(output_directory)
input = Path.join(output_directory, "discovery_and_selection.ex")
File.cp!(fixture, input)

[{module, beam}] = Code.compile_file(input)
File.write!(Path.join(output_directory, "#{module}.beam"), beam)

{:ok, {^module, [abstract_code: {:raw_abstract_v1, forms}]}} =
  :beam_lib.chunks(beam, [:abstract_code])

forms_without_specs = Enum.reject(forms, &match?({:attribute, _, :spec, _}, &1))

for {filename, selected} <- [
      {"bridge_with_spec.erl", forms},
      {"bridge_without_specs.erl", forms_without_specs}
    ] do
  content =
    selected
    |> :erl_syntax.form_list()
    |> :erl_prettypr.format()
    |> :unicode.characters_to_binary()

  File.write!(Path.join(output_directory, filename), content <> "\n")
end

IO.inspect(%{
  module: module,
  exported_functions: module.__info__(:functions),
  run_executed: false
})
