defmodule Numbers do
  def to_bit_list(number, size) when is_integer(number) and is_integer(size) do
    bits =
      number
      |> Integer.digits(2)

    # Pad to the left with false values
    padding_size = max(0, size - length(bits))

    (List.duplicate(0, padding_size) ++ bits)
    # Take last 'size' elements if result is too long
    |> Enum.take(-size)
  end
end
