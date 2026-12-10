defmodule AocKit.ParseTest do
  use ExUnit.Case, async: true
  doctest AocKit.Parse

  alias AocKit.Parse

  test "lines drops blank lines and trims" do
    assert Parse.lines("a\n\nb \n") == ["a", "b "]
    assert Parse.lines("a\n\nb \n", trim: true) == ["a", "b"]
    assert Parse.lines("") == []
  end

  test "blocks keeps blank line groups apart, like map/moves inputs" do
    input = """
    ##########
    #..O..O.O#
    ##########

    <vv>^<v^>

    """

    assert Parse.blocks(input) == ["##########\n#..O..O.O#\n##########", "<vv>^<v^>"]
  end

  test "blocks with parts: 2 leaves the rest of the input alone" do
    input = "seeds: 79 14\n\nseed-to-soil map:\n50 98 2\n\nsoil-to-fertilizer map:\n0 15 37"

    assert Parse.blocks(input, parts: 2) == [
             "seeds: 79 14",
             "seed-to-soil map:\n50 98 2\n\nsoil-to-fertilizer map:\n0 15 37"
           ]
  end

  test "line_blocks splits blocks into lists of lines" do
    assert Parse.line_blocks(".....\n.S-7.\n\n.....\n.L-J.") == [
             [".....", ".S-7."],
             [".....", ".L-J."]
           ]
  end

  test "words splits on any whitespace run" do
    assert Parse.words("  7  15   30\t") == ["7", "15", "30"]
  end

  test "ints only matches signed numbers when asked" do
    assert Parse.ints("Card 1: 41 48 83 86 17 | 83 86  6 31 17  9 48 53") ==
             [1, 41, 48, 83, 86, 17, 83, 86, 6, 31, 17, 9, 48, 53]

    # 2026 day 5 buttons: "1->9" must not become "1" and "-9"
    assert Parse.ints("[1->9] [*8] [/2]") == [1, 9, 8, 2]
    assert Parse.ints("-2,+8 from X", signed: true) == [-2, 8]
  end

  test "int_rows parses one integer list per line" do
    assert Parse.int_rows("0 3 6 9 12 15\n1 3 6 10 15 21") ==
             [[0, 3, 6, 9, 12, 15], [1, 3, 6, 10, 15, 21]]
  end

  test "key_values reads labelled fields" do
    input = "Seed: nctkdbwv\nPassword start: 1313\nPassword length: 16"

    assert Parse.key_values(input) == %{
             "Seed" => "nctkdbwv",
             "Password start" => "1313",
             "Password length" => "16"
           }
  end

  test "ranges parses inclusive comma separated ranges" do
    assert Parse.ranges("1-3,5,7-9") == [{1, 3}, {5, 5}, {7, 9}]
  end

  test "digits reads a digit string" do
    assert Parse.digits("2333133121414131402") ==
             [2, 3, 3, 3, 1, 3, 3, 1, 2, 1, 4, 1, 4, 1, 3, 1, 4, 0, 2]
  end
end
