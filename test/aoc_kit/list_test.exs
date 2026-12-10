defmodule AocKit.ListTest do
  use ExUnit.Case, async: true
  doctest AocKit.List

  alias AocKit.List, as: Kit

  test "middle/1 picks the lower middle of an even list" do
    assert Kit.middle([75, 47, 61, 53, 29]) == 61
    assert Kit.middle([97, 13, 75, 29]) == 75
    assert Kit.middle([]) == nil
  end

  test "split_once/2 keeps the separator in the second list" do
    assert Kit.split_once([61, 13, 29], 29) == {[61, 13], [29]}
    assert Kit.split_once([], 1) == {[], []}
  end
end
