defmodule AocKit.Number do
  @moduledoc """
  Small integer helpers that puzzles keep asking for: multiples, binary digits
  and digit juggling.
  """

  @doc """
  Greatest common divisor.

      iex> AocKit.Number.gcd(12, 18)
      6
  """
  @spec gcd(integer(), integer()) :: integer()
  def gcd(first, second), do: Integer.gcd(first, second)

  @doc """
  Least common multiple of two numbers.

      iex> AocKit.Number.lcm(4, 6)
      12
  """
  @spec lcm(integer(), integer()) :: integer()
  def lcm(first, second), do: div(first, Integer.gcd(first, second)) * second

  @doc """
  Least common multiple of a list (empty list gives `1`, so it can seed a
  `reduce`).

      iex> AocKit.Number.lcm_of([3, 4, 6])
      12

      iex> AocKit.Number.lcm_of([])
      1
  """
  @spec lcm_of([integer()]) :: integer()
  def lcm_of(numbers), do: Enum.reduce(numbers, 1, &lcm/2)

  @doc """
  Number of set bits.

      iex> AocKit.Number.popcount(0b1011)
      3
  """
  @spec popcount(non_neg_integer()) :: non_neg_integer()
  def popcount(number) when number >= 0 do
    number |> Integer.digits(2) |> Enum.sum()
  end

  @doc """
  Binary digits, most significant first.

      iex> AocKit.Number.bits(11)
      [1, 0, 1, 1]

      iex> AocKit.Number.bits(3, 4)
      [0, 0, 1, 1]
  """
  @spec bits(non_neg_integer(), pos_integer() | nil) :: [0 | 1]
  def bits(number, size \\ nil) when number >= 0 do
    digits = Integer.digits(number, 2)

    case size do
      nil ->
        if number == 0, do: [0], else: digits

      size ->
        padding = List.duplicate(0, max(0, size - length(digits)))
        (padding ++ digits) |> Enum.take(-size)
    end
  end

  @doc """
  Reads a string in the given base as an integer.

      iex> AocKit.Number.from_base("ff", 16)
      255
  """
  @spec from_base(String.t(), 2..36) :: integer()
  def from_base(text, base), do: String.to_integer(text, base)

  @doc """
  Writes a number in the given base.

      iex> AocKit.Number.to_base(255, 16)
      "FF"
  """
  @spec to_base(integer(), 2..36) :: String.t()
  def to_base(number, base), do: Integer.to_string(number, base)

  @doc """
  Decimal digits of a number, most significant first.

      iex> AocKit.Number.digits(1234)
      [1, 2, 3, 4]
  """
  @spec digits(non_neg_integer()) :: [0..9]
  def digits(number) when number >= 0, do: Integer.digits(number, 10)

  @doc """
  Number of decimal digits.

      iex> AocKit.Number.digit_count(2024)
      4
  """
  @spec digit_count(non_neg_integer()) :: pos_integer()
  def digit_count(number) when number >= 0, do: number |> digits() |> length()

  @doc """
  Joins two numbers digit by digit, the way `||` works in some problems.

      iex> AocKit.Number.concat(12, 345)
      12345
  """
  @spec concat(non_neg_integer(), non_neg_integer()) :: non_neg_integer()
  def concat(left, right), do: left * Integer.pow(10, digit_count(right)) + right
end
