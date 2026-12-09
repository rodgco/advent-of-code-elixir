defmodule Advent.Year2024.Day19 do
  @doc """
  How many designs can be made from the available towels.
  """
  def part1(input) do
    {patterns, designs} = parse_input(input)

    designs
    |> Enum.count(fn design -> ways(design, patterns) > 0 end)
  end

  @doc """
  Total number of ways to make every design.
  """
  def part2(input) do
    {patterns, designs} = parse_input(input)

    designs
    |> Enum.map(fn design -> ways(design, patterns) end)
    |> Enum.sum()
  end

  @doc false
  # Number of ways to build the design out of the patterns.
  def ways(design, patterns) do
    length = byte_size(design)
    counts = :array.set(0, 1, :array.new(length + 1, default: 0))

    Enum.reduce(0..(length - 1), counts, fn position, counts ->
      case :array.get(position, counts) do
        0 ->
          counts

        ways ->
          Enum.reduce(patterns, counts, fn pattern, counts ->
            size = byte_size(pattern)

            if position + size <= length and binary_part(design, position, size) == pattern do
              :array.set(position + size, :array.get(position + size, counts) + ways, counts)
            else
              counts
            end
          end)
      end
    end)
    |> then(&:array.get(length, &1))
  end

  @doc false
  def parse_input(input) do
    [patterns, designs] = String.split(input, "\n\n", parts: 2)

    patterns =
      patterns
      |> String.split(",", trim: true)
      |> Enum.map(&String.trim/1)

    {patterns, String.split(designs, "\n", trim: true) |> Enum.map(&String.trim/1)}
  end
end
