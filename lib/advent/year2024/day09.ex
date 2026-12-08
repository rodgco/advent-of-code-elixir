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

  @doc """
  Checksums the disk after moving each whole file, from the highest ID down, to
  the leftmost span of free space that fits it.
  """
  def part2(input) do
    segments = input |> String.trim() |> parse_segments()

    file_ids =
      for {:file, id, _length} <- segments, do: id

    file_ids
    |> Enum.sort(:desc)
    |> Enum.reduce(segments, &move_file(&2, &1))
    |> checksum_segments()
  end

  defp parse_segments(map) do
    map
    |> String.codepoints()
    |> Enum.map(&String.to_integer/1)
    |> Enum.with_index()
    |> Enum.map(fn
      {length, index} when rem(index, 2) == 0 -> {:file, div(index, 2), length}
      {length, _index} -> {:free, length}
    end)
  end

  defp move_file(segments, id) do
    index = Enum.find_index(segments, &match?({:file, ^id, _length}, &1))
    {:file, ^id, size} = Enum.at(segments, index)

    case find_hole(segments, size, index) do
      nil ->
        segments

      {hole_index, hole_length} ->
        segments
        |> Enum.with_index()
        |> Enum.flat_map(fn {segment, position} ->
          cond do
            position == hole_index and hole_length == size -> [{:file, id, size}]
            position == hole_index -> [{:file, id, size}, {:free, hole_length - size}]
            position == index -> [{:free, size}]
            true -> [segment]
          end
        end)
        |> merge_free()
    end
  end

  # The leftmost free span, before the file, that is large enough.
  defp find_hole(segments, size, limit) do
    segments
    |> Enum.take(limit)
    |> Enum.with_index()
    |> Enum.find_value(fn
      {{:free, length}, index} when length >= size -> {index, length}
      _segment -> nil
    end)
  end

  defp merge_free(segments) do
    segments
    |> Enum.reduce([], fn
      {:free, length}, [{:free, other} | rest] -> [{:free, length + other} | rest]
      segment, acc -> [segment | acc]
    end)
    |> Enum.reverse()
  end

  defp checksum_segments(segments) do
    {_position, total} =
      Enum.reduce(segments, {0, 0}, fn
        {:free, length}, {position, total} ->
          {position + length, total}

        {:file, id, length}, {position, total} ->
          {position + length, total + id * (position * length + div((length - 1) * length, 2))}
      end)

    total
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
