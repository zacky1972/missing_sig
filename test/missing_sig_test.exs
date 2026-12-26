defmodule MissingSigTest do
  use ExUnit.Case
  doctest MissingSig

  test "greets the world" do
    assert MissingSig.hello() == :world
  end
end
