defmodule MissingSig.VariableObservation.Lifted do
  def observe(discovery_result, retrieval_result) do
    {:ok, product_ids} = discovery_result
    product_id = "elixir"
    true = product_id in product_ids
    {:ok, data} = retrieval_result
    {product_ids, product_id, data}
  end
end
