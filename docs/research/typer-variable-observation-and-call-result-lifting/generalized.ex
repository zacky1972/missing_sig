defmodule MissingSig.VariableObservation.Generalized do
  # Diagnostic variant: explicit binary generalization, not an inferred premise.
  def observe(product_id, discovery_result, retrieval_result) when is_binary(product_id) do
    {:ok, product_ids} = discovery_result
    true = product_id in product_ids
    {:ok, data} = retrieval_result
    {product_ids, product_id, data}
  end
end
