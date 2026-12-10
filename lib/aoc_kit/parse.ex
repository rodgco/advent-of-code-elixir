defmodule AocKit.Parse do
  @moduledoc """
  Turns raw puzzle input into lists.

  Puzzle inputs are almost always newline separated, blank-line grouped, or a
  pile of numbers, so these helpers cover the boring part of every solver.
  """

  @doc """
  Splits input into lines, dropping empty ones.

  Lines are kept exactly as they are unless `trim: true` is passed, so fixed
  width puzzle text survives.

      iex> AocKit.Parse.lines("a\\n\\nb \\n")
      ["a", "b "]

      iex> AocKit.Parse.lines("a\\n\\nb \\n", trim: true)
      ["a", "b"]
  """
  @spec lines(String.t(), keyword()) :: [String.t()]
  def lines(input, opts \\ []) when is_binary(input) do
    lines = String.split(input, "\n", trim: true)

    if Keyword.get(opts, :trim, false), do: Enum.map(lines, &String.trim/1), else: lines
  end

  @doc """
  Splits input into blocks separated by blank lines.

  `:parts` limits how many blocks come back (the last one keeps the rest of the
  input), which is handy for inputs like "map, then moves".

      iex> AocKit.Parse.blocks("a\\nb\\n\\nc\\nd")
      ["a\\nb", "c\\nd"]

      iex> AocKit.Parse.blocks("map\\n\\nrest\\n\\nmore", parts: 2)
      ["map", "rest\\n\\nmore"]
  """
  @spec blocks(String.t(), keyword()) :: [String.t()]
  def blocks(input, opts \\ []) when is_binary(input) do
    input
    |> String.split("\n\n", trim: true, parts: Keyword.get(opts, :parts, :infinity))
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end

  @doc """
  Splits input into blocks of lines, each block a list of trimmed lines.

      iex> AocKit.Parse.line_blocks("a\\nb\\n\\nc")
      [["a", "b"], ["c"]]
  """
  @spec line_blocks(String.t()) :: [[String.t()]]
  def line_blocks(input) when is_binary(input), do: input |> blocks() |> Enum.map(&lines/1)

  @doc """
  Splits a line into whitespace separated words.

      iex> AocKit.Parse.words("  1  2\\t3 ")
      ["1", "2", "3"]
  """
  @spec words(String.t()) :: [String.t()]
  def words(line) when is_binary(line), do: String.split(line, ~r/\s+/, trim: true)

  @doc """
  Extracts the integers from a string, in order.

  Negative numbers are only matched with `signed: true`, because puzzle text
  like `[1->9]` or `a-b` is otherwise read as a negative number.

      iex> AocKit.Parse.ints("Card 3: 41 48 83")
      [3, 41, 48, 83]

      iex> AocKit.Parse.ints("-2,+8", signed: true)
      [-2, 8]
  """
  @spec ints(String.t(), keyword()) :: [integer()]
  def ints(text, opts \\ []) when is_binary(text) do
    pattern = if Keyword.get(opts, :signed, false), do: ~r/-?\d+/, else: ~r/\d+/

    pattern
    |> Regex.scan(text)
    |> Enum.map(fn [number] -> String.to_integer(number) end)
  end

  @doc """
  Parses input into one list of integers per line.

      iex> AocKit.Parse.int_rows("1 2\\n3 4")
      [[1, 2], [3, 4]]
  """
  @spec int_rows(String.t(), keyword()) :: [[integer()]]
  def int_rows(input, opts \\ []) when is_binary(input) do
    input |> lines() |> Enum.map(&ints(&1, opts))
  end

  @doc """
  Parses lines of `key: value` pairs into a map of trimmed strings.

      iex> AocKit.Parse.key_values("Seed: abc\\nStart: 12", ": ")
      %{"Seed" => "abc", "Start" => "12"}
  """
  @spec key_values(String.t(), String.t()) :: %{String.t() => String.t()}
  def key_values(input, separator \\ ": ") do
    input
    |> lines()
    |> Map.new(fn line ->
      [key, value] = String.split(line, separator, parts: 2)
      {String.trim(key), String.trim(value)}
    end)
  end

  @doc """
  Parses comma separated ranges like `"1-3,5,7-9"` into inclusive pairs.

      iex> AocKit.Parse.ranges("1-3,5,7-9")
      [{1, 3}, {5, 5}, {7, 9}]
  """
  @spec ranges(String.t()) :: [{integer(), integer()}]
  def ranges(text) when is_binary(text) do
    text
    |> String.split(",", trim: true)
    |> Enum.map(fn part ->
      case String.split(part, "-", trim: true) do
        [single] -> {String.to_integer(single), String.to_integer(single)}
        [first, last] -> {String.to_integer(first), String.to_integer(last)}
      end
    end)
  end

  @doc """
  Parses a string of digits into a list of integers.

      iex> AocKit.Parse.digits("2333133121414131402")
      [2, 3, 3, 3, 1, 3, 3, 1, 2, 1, 4, 1, 4, 1, 3, 1, 4, 0, 2]
  """
  @spec digits(String.t()) :: [0..9]
  def digits(text) when is_binary(text) do
    text |> String.to_charlist() |> Enum.map(&(&1 - ?0))
  end
end
