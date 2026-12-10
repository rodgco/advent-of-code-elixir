defmodule AocKit.MemoTest do
  use ExUnit.Case, async: true
  doctest AocKit.Memo

  alias AocKit.Memo

  test "memo/1 makes deep recursion cheap" do
    fib = Memo.memo(fn recur, n -> if n < 2, do: n, else: recur.(n - 1) + recur.(n - 2) end)

    assert fib.(10) == 55
    assert fib.(90) == 2_880_067_194_370_816_120
  end

  test "memo/1 caches across repeated calls" do
    counter = :counters.new(1, [])

    slow =
      Memo.memo(fn _recur, key ->
        :counters.add(counter, 1, 1)
        key * 2
      end)

    assert slow.(21) == 42
    assert slow.(21) == 42
    assert slow.(1) == 2
    assert :counters.get(counter, 1) == 2
  end

  test "memoise/1 wraps plain functions and fetch/3 is usable directly" do
    counter = :counters.new(1, [])
    fun = Memo.memoise(fn key -> :counters.add(counter, 1, 1) && key + 1 end)

    assert fun.(1) == 2
    assert fun.(1) == 2
    assert :counters.get(counter, 1) == 1

    cache = Memo.new()
    assert Memo.fetch(cache, {:a, 1}, fn -> :first end) == :first
    assert Memo.fetch(cache, {:a, 1}, fn -> :second end) == :first
    assert Memo.delete(cache) == :ok
  end

  test "tuple keys carry several arguments, as the spring/rating solvers need" do
    choose =
      Memo.memo(fn recur, {n, k} ->
        cond do
          k == 0 or k == n -> 1
          true -> recur.({n - 1, k - 1}) + recur.({n - 1, k})
        end
      end)

    assert choose.({40, 20}) == 137_846_528_820
  end
end
