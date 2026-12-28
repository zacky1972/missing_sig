# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

# Read declared metadata only. Does not invoke TypEr or execute analyzed code.
{:ok, specs} = Code.Typespec.fetch_specs(:typer_core)
{:ok, types} = Code.Typespec.fetch_types(:typer_core)

IO.puts("Function specification:")

for {{:run, 1}, clauses} <- specs, clause <- clauses do
  IO.puts(Code.Typespec.spec_to_quoted(:run, clause) |> Macro.to_string())
end

IO.puts("\nRelated local type declarations:")

for {name, arity} <- [mode: 0, opts: 0, files: 0, io: 0, printer: 1] do
  {kind, declaration} =
    Enum.find(types, fn {_kind, {type_name, _definition, args}} ->
      type_name == name and length(args) == arity
    end)

  rendered = Code.Typespec.type_to_quoted(declaration) |> Macro.to_string()
  IO.puts("#{kind}: #{rendered}")
end
