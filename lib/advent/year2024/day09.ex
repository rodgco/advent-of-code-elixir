defmodule Advent.Year2024.Day09 do
  @doc """
  Checksums the disk after moving single blocks into the leftmost free space.
  """
  def part1(input) do
    input
    |> parse_input()
    |> compact()
    |> checksum()
  end

  def part2(input) do
    input
  end

  defp parse_input(input) do
    input
    |> String.trim()
    |> String.codepoints()
    |> Enum.map(&String.to_integer/1)
    |> Enum.with_index()
    |> Enum.reduce([], fn
      {length, index}, blocks ->
        id = div(index, 2)

        if rem(index, 2) == 0 do
          List.duplicate(id, length) ++ blocks
        else
          List.duplicate(:free, length) ++ blocks
        end
    end)
    |> Enum.reverse()
  end

  defp compact(blocks) do
    disk = :array.from_list(blocks)

    fill(disk, 0, :array.size(disk) - 1)
  end

  # Files stay put; each free slot to the left of the last block is filled from
  # the end of the disk.
  defp fill(disk, left, right) do
    cond do
      left >= right ->
        disk

      :array.get(left, disk) != :free ->
        fill(disk, left + 1, right)

      true ->
        right = retreat_past_free(disk, right, left)

        if left >= right do
          disk
        else
          disk =
            disk
            |> then(&:array.set(left, :array.get(right, &1), &1))
            |> then(&:array.set(right, :free, &1))

          fill(disk, left + 1, right - 1)
        end
    end
  end

  defp retreat_past_free(disk, right, left) do
    if right > left and :array.get(right, disk) == :free,
      do: retreat_past_free(disk, right - 1, left),
      else: right
  end

  defp checksum(disk) do
    0..(:array.size(disk) - 1)
    |> Enum.reduce(0, fn position, total ->
      case :array.get(position, disk) do
        :free -> total
        id -> total + position * id
      end
    end)
  end
end
