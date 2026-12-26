# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

defmodule MissingSig.InferDiscoveryAndSelectionTest do
  use ExUnit.Case, async: true

  # Proposed acceptance contract, not evidence of implemented inference.
  # report.specs maps {module, function, arity} to an Elixir @spec source string.
  # report.conditions maps those keys to required predicate source strings.
  # report.assumptions records generalization beyond the observed arguments.
  # The .ex.txt fixture is input text, not a test or compilation target.
  # Its module and undefined callees are not loaded.
  @source_path Path.expand("../fixtures/end_of_life_date/discovery_and_selection.ex.txt", __DIR__)
  @source File.read!(@source_path)
  @entrypoint {EndOfLifeDate.Proposals.DiscoveryAndSelection, :run, 0}
  @discovery {EndOfLifeDate, :list_product_ids, 0}
  @retrieval {EndOfLifeDate, :fetch_and_parse, 1}

  setup do
    assert {:ok, report} = MissingSig.infer(@source, entrypoint: @entrypoint)
    %{report: report}
  end

  test "infers an ok tuple containing an enumerable, without assuming a string list", %{
    report: report
  } do
    assert_same_code(
      Map.fetch!(report.specs, @discovery),
      "@spec list_product_ids() :: {:ok, Enumerable.t()}"
    )
  end

  test "infers a binary argument and an ok tuple with unconstrained payload", %{report: report} do
    assert_same_code(
      Map.fetch!(report.specs, @retrieval),
      "@spec fetch_and_parse(binary()) :: {:ok, term()}"
    )
  end

  test "retains the membership condition required for normal completion", %{report: report} do
    conditions = Map.fetch!(report.conditions, @discovery)

    assert Enum.any?(conditions, fn condition ->
             normalize_code(condition) == normalize_code(~s("elixir" in product_ids))
           end)
  end

  test "identifies binary as a generalization of the observed literal argument", %{report: report} do
    assert %{
             observed_arguments: ["elixir"],
             generalized_parameter_types: ["binary()"]
           } = Map.fetch!(report.assumptions, @retrieval)
  end

  test "scopes the candidates to requirements for normal completion", %{report: report} do
    assert report.scope == :normal_completion_requirements
  end

  defp assert_same_code(actual, expected) do
    assert normalize_code(actual) == normalize_code(expected)
  end

  defp normalize_code(source) do
    source
    |> Code.string_to_quoted!()
    |> Macro.to_string()
  end
end
