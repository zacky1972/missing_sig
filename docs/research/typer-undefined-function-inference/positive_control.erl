-module(positive_control).
-export([increment/1, tag/1]).
increment(X) when is_integer(X) -> X + 1.
tag(X) -> {ok, X}.
