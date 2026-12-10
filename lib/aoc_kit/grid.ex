defmodule AocKit.Grid do
  @moduledoc """
  A rectangular grid of cells, indexed by `{x, y}` with `{0, 0}` in the top left
  corner and `y` growing downwards.

  Most puzzle maps are a grid of characters, so `parse/2` turns text straight
  into one. Positions outside the grid are `nil` rather than an error tuple, so
  bounds checks compose with `at/2`.
  """

  @type position :: {integer(), integer()}
  @type direction ::
          :north | :south | :east | :west | :north_east | :north_west | :south_east | :south_west

  @compass [
    :north,
    :east,
    :south,
    :west,
    :north_east,
    :north_west,
    :south_east,
    :south_west
  ]
  @type t :: %__MODULE__{
          width: pos_integer(),
          height: pos_integer(),
          cells: %{position() => term()}
        }

  defstruct [:width, :height, :cells]

  # north, east, south, west then the diagonals clockwise from north-east
  @cardinal [{0, -1}, {1, 0}, {0, 1}, {-1, 0}]
  @diagonal [{1, -1}, {1, 1}, {-1, 1}, {-1, -1}]

  @doc """
  Parses text into a grid, one cell per character.

  Pass `cells: :digits` for numeric maps, or a function to convert each
  character.

      iex> grid = AocKit.Grid.parse("ab\\ncd")
      iex> AocKit.Grid.at(grid, {1, 0})
      "b"
      iex> AocKit.Grid.width(grid)
      2

      iex> grid = AocKit.Grid.parse("12\\n34", cells: :digits)
      iex> AocKit.Grid.at(grid, {0, 1})
      3
  """
  @spec parse(String.t(), keyword()) :: t()
  def parse(text, opts \\ []) do
    convert = converter(Keyword.get(opts, :cells, :chars))

    rows =
      text
      |> AocKit.Parse.lines()
      |> Enum.map(fn row -> row |> String.codepoints() |> Enum.map(convert) end)

    from_rows(rows)
  end

  defp converter(:chars), do: & &1
  defp converter(:digits), do: &String.to_integer/1
  defp converter(fun) when is_function(fun, 1), do: fun

  @doc """
  Builds a grid from a list of rows, each row a list of cells.

      iex> AocKit.Grid.from_rows([[:a, :b], [:c, :d]]) |> AocKit.Grid.at({1, 1})
      :d
  """
  @spec from_rows([[term()]]) :: t()
  def from_rows([]), do: %__MODULE__{width: 0, height: 0, cells: %{}}

  def from_rows(rows) do
    cells =
      for {row, y} <- Enum.with_index(rows),
          {cell, x} <- Enum.with_index(row),
          into: %{},
          do: {{x, y}, cell}

    from_map(cells)
  end

  @doc """
  Builds a grid from a map of positions to cells, deriving the size.

      iex> AocKit.Grid.from_map(%{{0, 0} => "#", {1, 1} => "."}) |> AocKit.Grid.height()
      2
  """
  @spec from_map(%{position() => term()}) :: t()
  def from_map(cells) do
    {width, height} =
      cells
      |> Map.keys()
      |> Enum.reduce({0, 0}, fn {x, y}, {w, h} -> {max(w, x + 1), max(h, y + 1)} end)

    %__MODULE__{width: width, height: height, cells: cells}
  end

  @doc """
      iex> grid = AocKit.Grid.parse("ab\\ncd")
      iex> AocKit.Grid.width(grid)
      2
  """
  @spec width(t()) :: non_neg_integer()
  def width(%__MODULE__{width: width}), do: width

  @doc "Grid height."
  @spec height(t()) :: non_neg_integer()
  def height(%__MODULE__{height: height}), do: height

  @doc "Number of cells."
  @spec size(t()) :: non_neg_integer()
  def size(%__MODULE__{width: width, height: height}), do: width * height

  @doc """
  The cell at a position, or `nil` when outside the grid.

      iex> grid = AocKit.Grid.parse("ab\\ncd")
      iex> {AocKit.Grid.at(grid, {0, 0}), AocKit.Grid.at(grid, {5, 5}), AocKit.Grid.at(grid, {0, -1})}
      {"a", nil, nil}
  """
  @spec at(t(), position()) :: term() | nil
  def at(%__MODULE__{cells: cells}, position), do: Map.get(cells, position)

  @doc "Like `at/2` but raises when the position is missing."
  @spec fetch!(t(), position()) :: term()
  def fetch!(%__MODULE__{cells: cells}, position), do: Map.fetch!(cells, position)

  @doc "Replaces a cell."
  @spec put(t(), position(), term()) :: t()
  def put(%__MODULE__{cells: cells} = grid, position, value),
    do: %{grid | cells: Map.put(cells, position, value)}

  @doc """
  Whether a position is inside the grid.

      iex> grid = AocKit.Grid.parse("ab\\ncd")
      iex> {AocKit.Grid.within?(grid, {1, 1}), AocKit.Grid.within?(grid, {2, 1})}
      {true, false}
  """
  @spec within?(t(), position()) :: boolean()
  def within?(%__MODULE__{width: width, height: height}, {x, y}) do
    x >= 0 and x < width and y >= 0 and y < height
  end

  @doc "Every position, row by row."
  @spec positions(t()) :: [position()]
  def positions(%__MODULE__{width: width, height: height}) do
    for y <- 0..(height - 1)//1, x <- 0..(width - 1)//1, do: {x, y}
  end

  @doc "Cells, row by row."
  @spec rows(t()) :: [[term()]]
  def rows(grid), do: Enum.map(0..(grid.height - 1)//1, &row(grid, &1))

  @doc "Cells of one row."
  @spec row(t(), integer()) :: [term()]
  def row(grid, y), do: Enum.map(0..(grid.width - 1)//1, &at(grid, {&1, y}))

  @doc "The grid as a list of strings, one per row."
  @spec to_lines(t()) :: [String.t()]
  def to_lines(grid), do: grid |> rows() |> Enum.map(&Enum.join/1)

  @doc "The grid as text, the way `parse/2` reads it."
  @spec to_string(t()) :: String.t()
  def to_string(grid), do: grid |> to_lines() |> Enum.join("\n")

  @doc "The first position holding `value`."
  @spec find(t(), term()) :: position() | nil
  def find(grid, value), do: grid |> find_all(value) |> List.first()

  @doc "Every position holding `value`, row by row."
  @spec find_all(t(), term()) :: [position()]
  def find_all(grid, value), do: grid |> positions() |> Enum.filter(&(at(grid, &1) == value))

  @doc "How many cells hold `value`."
  @spec count(t(), term()) :: non_neg_integer()
  def count(grid, value), do: grid |> find_all(value) |> length()

  @doc "Applies a function to every cell, keeping the shape."
  @spec map(t(), (term() -> term())) :: t()
  def map(%__MODULE__{cells: cells} = grid, fun),
    do: %{grid | cells: Map.new(cells, fn {p, v} -> {p, fun.(v)} end)}

  @doc "Swaps rows and columns."
  @spec transpose(t()) :: t()
  def transpose(grid) do
    cells = Map.new(grid.cells, fn {{x, y}, v} -> {{y, x}, v} end)
    %{grid | width: grid.height, height: grid.width, cells: cells}
  end

  @doc "Flips left to right."
  @spec flip_horizontal(t()) :: t()
  def flip_horizontal(%__MODULE__{width: width} = grid) do
    %{grid | cells: Map.new(grid.cells, fn {{x, y}, v} -> {{width - 1 - x, y}, v} end)}
  end

  @doc "Flips top to bottom."
  @spec flip_vertical(t()) :: t()
  def flip_vertical(%__MODULE__{height: height} = grid) do
    %{grid | cells: Map.new(grid.cells, fn {{x, y}, v} -> {{x, height - 1 - y}, v} end)}
  end

  @doc """
  The eight ways to rotate and flip a (square) grid.

      iex> AocKit.Grid.parse("ab\\ncd") |> AocKit.Grid.orientations() |> length()
      8
  """
  @spec orientations(t()) :: [t()]
  def orientations(grid) do
    rotated =
      Enum.scan(1..3, grid, fn _, current -> current |> flip_horizontal() |> transpose() end)

    [grid | rotated] ++ Enum.map([grid | rotated], &flip_vertical/1)
  end

  @doc """
  Neighbouring positions, by default the four in-bounds orthogonal ones.

      iex> grid = AocKit.Grid.parse("abc\\ndef")
      iex> AocKit.Grid.neighbours(grid, {0, 0})
      [{1, 0}, {0, 1}]

      iex> grid = AocKit.Grid.parse("abc\\ndef")
      iex> AocKit.Grid.neighbours(grid, {1, 1}, diagonal: true)
      [{1, 0}, {2, 1}, {0, 1}, {2, 0}, {0, 0}]
  """
  @spec neighbours(t(), position(), keyword()) :: [position()]
  def neighbours(grid, position, opts \\ []) do
    mode = if Keyword.get(opts, :diagonal, false), do: :both, else: :cardinal

    position
    |> offsets(mode)
    |> Enum.map(&move(position, &1))
    |> Enum.filter(&within?(grid, &1))
  end

  @doc """
  The four orthogonal offsets, without bounds checks.

      iex> AocKit.Grid.cardinal({1, 1})
      [{1, 0}, {2, 1}, {1, 2}, {0, 1}]
  """
  @spec cardinal(position()) :: [position()]
  def cardinal(position), do: position |> offsets(:cardinal) |> Enum.map(&move(position, &1))

  @doc """
  The four diagonal offsets, without bounds checks.

      iex> AocKit.Grid.diagonal({0, 0})
      [{1, -1}, {1, 1}, {-1, 1}, {-1, -1}]
  """
  @spec diagonal(position()) :: [position()]
  def diagonal(position), do: position |> offsets(:diagonal) |> Enum.map(&move(position, &1))

  defp offsets(_position, :cardinal), do: @cardinal
  defp offsets(_position, :diagonal), do: @diagonal
  defp offsets(_position, :both), do: @cardinal ++ @diagonal

  @doc """
  Moves a position one step in a direction or by an offset.

      iex> AocKit.Grid.move({2, 2}, :north)
      {2, 1}
      iex> AocKit.Grid.move({2, 2}, {1, 3})
      {3, 5}
  """
  @spec move(position(), direction() | position()) :: position()
  def move(position, direction) when is_atom(direction), do: move(position, offset(direction))
  def move({x, y}, {dx, dy}), do: {x + dx, y + dy}

  @doc """
  The offset vector of a direction.

      iex> AocKit.Grid.offset(:north_east)
      {1, -1}
  """
  @spec offset(direction()) :: position()
  def offset(:north), do: {0, -1}
  def offset(:south), do: {0, 1}
  def offset(:east), do: {1, 0}
  def offset(:west), do: {-1, 0}
  def offset(:north_east), do: {1, -1}
  def offset(:north_west), do: {-1, -1}
  def offset(:south_east), do: {1, 1}
  def offset(:south_west), do: {-1, 1}

  @doc """
  The eight compass directions.
  """
  @spec compass() :: [direction()]
  def compass, do: @compass

  @doc """
  Reads every line of cells that runs in a direction.

      iex> AocKit.Grid.parse("abc\\ndef") |> AocKit.Grid.lines(:east)
      [["a", "b", "c"], ["d", "e", "f"]]

      iex> AocKit.Grid.parse("abc\\ndef") |> AocKit.Grid.lines(:south) |> Enum.map(&Enum.join/1)
      ["ad", "be", "cf"]

      iex> AocKit.Grid.parse("abc\\ndef") |> AocKit.Grid.lines(:south_east) |> Enum.map(&Enum.join/1)
      ["ae", "bf", "c", "d"]
  """
  @spec lines(t(), direction()) :: [[term()]]
  def lines(grid, direction) do
    delta = offset(direction)

    grid
    |> positions()
    |> Enum.filter(fn position ->
      not within?(grid, move(position, {-elem(delta, 0), -elem(delta, 1)}))
    end)
    |> Enum.map(&read_line(grid, &1, delta, []))
  end

  defp read_line(grid, position, delta, cells) do
    if within?(grid, position) do
      read_line(grid, move(position, delta), delta, [at(grid, position) | cells])
    else
      Enum.reverse(cells)
    end
  end

  @doc """
  The lines of the grid in all eight directions, which is what word searches
  like 2024 day 4 want.

      iex> AocKit.Grid.parse("ab\\ncd") |> AocKit.Grid.all_lines() |> length()
      8
  """
  @spec all_lines(t()) :: [[[term()]]]
  def all_lines(grid), do: Enum.map(@compass, &lines(grid, &1))

  @doc "Turns clockwise."
  @spec turn_right(direction()) :: direction()
  def turn_right(:north), do: :east
  def turn_right(:east), do: :south
  def turn_right(:south), do: :west
  def turn_right(:west), do: :north

  @doc "Turns anticlockwise."
  @spec turn_left(direction()) :: direction()
  def turn_left(:north), do: :west
  def turn_left(:west), do: :south
  def turn_left(:south), do: :east
  def turn_left(:east), do: :north

  @doc """
  Manhattan distance between two positions.

      iex> AocKit.Grid.distance({0, 0}, {3, 4})
      7
  """
  @spec distance(position(), position()) :: non_neg_integer()
  def distance({x1, y1}, {x2, y2}), do: abs(x2 - x1) + abs(y2 - y1)
end
