defmodule :"Elixir.MissingSig.VariableObservation.all" do
  @moduledoc "A proposal for reviewing the discovery and selection workflow.\n\nThis example preserves the calling sequence in \"A Scenario Must Include\nDiscovery and Selection\": discover product IDs, confirm that the selected\nID is present, and retrieve and parse its EOL information.\n\nThe candidate API functions are not implemented in the current library.\nThis module is material for validation, not a record of a successful request.\nThe lifecycle-data schema and error-handling policy remain open.\n"
  @doc "Runs the proposed scenario for the product ID `\"elixir\"`.\n\nIf discovery includes that ID and the combined operation succeeds, returns\n`{:ok, data}`. A missing ID or an error tuple causes a `MatchError` in this\nsketch. These outcomes are proposed behavior for review, not accepted\nrequirements or observed execution results.\n"
  @spec run() :: {:ok, term()}
  def run do
    {:ok, product_ids} = EndOfLifeDate.list_product_ids()
    product_id = "elixir"
    true = product_id in product_ids
    {:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
    {:ok, data}
  end

  def observe() do
    {:ok, product_ids} = EndOfLifeDate.list_product_ids()
    product_id = "elixir"
    true = product_id in product_ids
    {:ok, data} = EndOfLifeDate.fetch_and_parse(product_id)
    {:ok, data}
    {product_ids, product_id, data}
  end
end
