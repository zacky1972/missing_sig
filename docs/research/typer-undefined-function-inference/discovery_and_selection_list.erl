-module(discovery_and_selection_list).
-export([run/0]).
run() ->
    {ok, ProductIds} = 'Elixir.EndOfLifeDate':list_product_ids(),
    ProductId = <<"elixir">>,
    true = lists:member(ProductId, ProductIds),
    {ok, Data} = 'Elixir.EndOfLifeDate':fetch_and_parse(ProductId),
    {ok, Data}.
