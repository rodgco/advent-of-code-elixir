defmodule Advent.Year2023.Day22 do
  alias AocKit.Parse

  @doc """
  Bricks that can be disintegrated without anything falling.
  """
  def part1(input) do
    {_bricks, supports, supported_by} = settle(input)

    supports
    |> Enum.count(fn {_brick, above} ->
      Enum.all?(above, fn other -> length(Map.fetch!(supported_by, other)) > 1 end)
    end)
  end

  # Drops every brick as far as it goes, then records what rests on what.
  defp settle(input) do
    bricks = input |> parse_input() |> Enum.sort_by(fn brick -> brick.z1 end)

    {settled, _} =
      Enum.reduce(bricks, {[], %{}}, fn brick, {settled, _tops} ->
        below = Enum.filter(settled, fn other -> overlaps?(brick, other) end)
        floor = below |> Enum.map(& &1.z2) |> Enum.max(fn -> 0 end)
        drop = brick.z1 - floor - 1
        brick = %{brick | z1: brick.z1 - drop, z2: brick.z2 - drop}
        {[brick | settled], %{}}
      end)

    settled = Enum.reverse(settled)

    supported_by =
      Map.new(settled, fn brick ->
        {brick.id,
         Enum.filter(settled, fn other -> other.z2 == brick.z1 - 1 and overlaps?(brick, other) end)
         |> Enum.map(& &1.id)}
      end)

    supports =
      Enum.reduce(supported_by, Map.new(settled, fn brick -> {brick.id, []} end), fn {brick,
                                                                                      below},
                                                                                     supports ->
        Enum.reduce(below, supports, fn support, supports ->
          Map.update!(supports, support, &[brick | &1])
        end)
      end)

    {settled, supports, supported_by}
  end

  defp overlaps?(brick, other) do
    brick.x1 <= other.x2 and other.x1 <= brick.x2 and brick.y1 <= other.y2 and
      other.y1 <= brick.y2
  end

  @doc false
  def parse_input(input) do
    input
    |> Parse.lines()
    |> Enum.with_index()
    |> Enum.map(fn {line, id} ->
      [_, x1, y1, z1, x2, y2, z2] =
        Regex.run(~r/^(\d+),(\d+),(\d+)~(\d+),(\d+),(\d+)$/, line)

      %{
        id: id,
        x1: String.to_integer(x1),
        y1: String.to_integer(y1),
        z1: String.to_integer(z1),
        x2: String.to_integer(x2),
        y2: String.to_integer(y2),
        z2: String.to_integer(z2)
      }
    end)
  end

  @doc """
  Total number of bricks that fall when each brick is disintegrated.
  """
  def part2(input) do
    {bricks, supports, supported_by} = settle(input)

    bricks
    |> Enum.map(fn brick -> falls(brick.id, supports, supported_by) end)
    |> Enum.sum()
  end

  # Removing a brick takes one supporter away from each brick above it; when a
  # brick loses its last supporter it falls too.
  defp falls(start, supports, supported_by) do
    counts = Map.new(supported_by, fn {brick, below} -> {brick, length(below)} end)

    collapse([start], Map.put(counts, start, 0), supports, 0)
  end

  defp collapse([], _counts, _supports, total), do: total

  defp collapse([brick | pending], counts, supports, total) do
    {counts, falling} =
      Map.get(supports, brick, [])
      |> Enum.reduce({counts, []}, fn above, {counts, falling} ->
        remaining = Map.fetch!(counts, above) - 1
        counts = Map.put(counts, above, remaining)

        if remaining == 0, do: {counts, [above | falling]}, else: {counts, falling}
      end)

    collapse(falling ++ pending, counts, supports, total + length(falling))
  end
end
