defmodule SanxTest do
  use ExUnit.Case
  doctest Sanx

  test "greets the world" do
    assert Sanx.hello() == :world
  end
end
