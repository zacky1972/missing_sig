# SPDX-FileCopyrightText: 2027 University of Kitakyushu
# SPDX-License-Identifier: Apache-2.0

defmodule EndOfLifeDate.Proposals.DiscoveryAndSelection do
  @moduledoc """
  A proposal for reviewing the discovery and selection workflow.

  This example preserves the calling sequence in "A Scenario Must Include
  Discovery and Selection": discover product IDs, confirm that the selected
  ID is present, and retrieve and parse its EOL information.

  The candidate API functions are not implemented in the current library.
  This module is material for validation, not a record of a successful request.
  The lifecycle-data schema and error-handling policy remain open.
  """

  @doc """
  Runs the proposed scenario for the product ID `"elixir"`.

  If discovery includes that ID and the combined operation succeeds, returns
  `{:ok, data}`. A missing ID or an error tuple causes a `MatchError` in this
  sketch. These outcomes are proposed behavior for review, not accepted
  requirements or observed execution results.
  """
  @spec run() :: {:ok, term()}
  def run do
    {:ok, product_ids} = EndOfLifeDate.list_product_ids()
    product_id = "elixir"
    true = product_id in product_ids
    {:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
    {:ok, data}
  end
end
