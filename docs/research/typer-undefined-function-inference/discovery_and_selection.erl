-module(discovery_and_selection).
-export([run/0]).
run() ->
    {ok, ProductIds} = 'Elixir.EndOfLifeDate':list_product_ids(),
    ProductId = <<"elixir">>,
    true = 'Elixir.Enum':'member?'(ProductIds, ProductId),
    {ok, Data} = 'Elixir.EndOfLifeDate':fetch_and_parse(ProductId),
    {ok, Data}.
