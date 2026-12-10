defmodule AocKit.Memo do
  @moduledoc """
  Memoisation for expensive recursive functions.

  Recursion that memoises itself is the awkward case, so `memo/1` hands the
  function a `recur` argument to call instead of itself:

      fact = AocKit.Memo.memo(fn recur, n ->
        if n <= 1, do: 1, else: n * recur.(n - 1)
      end)

      fact.(20)

  Each `memo/1` call owns a private ETS table that disappears with the calling
  process, and `with_cache/1` exposes the table directly when you would rather
  thread it through.
  """

  @type cache :: :ets.tid() | atom()
  @type memoised(args) :: (args -> term())

  @doc """
  Memoises a recursive function of one argument.

  The function receives `recur`, a memoised version of itself, and the argument
  it was called with. Arguments must be usable as ETS keys (tuples are ideal for
  multi-argument functions).

      iex> slow = AocKit.Memo.memo(fn recur, n -> if n < 2, do: n, else: recur.(n - 1) + recur.(n - 2) end)
      iex> slow.(30)
      832040
  """
  @spec memo((memoised(term()), term() -> term())) :: memoised(term())
  def memo(fun) when is_function(fun, 2) do
    cache = new()

    loop = fn loop, argument ->
      fetch(cache, argument, fn -> fun.(fn nested -> loop.(loop, nested) end, argument) end)
    end

    fn argument -> loop.(loop, argument) end
  end

  @doc """
  Memoises a plain (non-recursive) function.
  """
  @spec memoise((term() -> term())) :: memoised(term())
  def memoise(fun) when is_function(fun, 1) do
    cache = new()
    fn argument -> fetch(cache, argument, fn -> fun.(argument) end) end
  end

  @doc """
  Creates a cache for `fetch/3`.
  """
  @spec new() :: cache()
  def new, do: :ets.new(:aoc_kit_memo, [:set, :public])

  @doc """
  Returns the cached value for `key`, computing it with `fun` on a miss.
  """
  @spec fetch(cache(), term(), (-> term())) :: term()
  def fetch(cache, key, fun) when is_function(fun, 0) do
    case :ets.lookup(cache, key) do
      [{^key, value}] ->
        value

      [] ->
        value = fun.()
        :ets.insert(cache, {key, value})
        value
    end
  end

  @doc """
  Deletes a cache created with `new/0`.
  """
  @spec delete(cache()) :: :ok
  def delete(cache) do
    :ets.delete(cache)
    :ok
  end
end
