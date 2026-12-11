import gleam/list
import gleeunit

import day_3

pub fn main() -> Nil {
  gleeunit.main()
  // one_square_test()
}

pub fn one_square_test() {
  [
    [
      "#...#",
      ".....",
      ".....",
      ".....",
      "#...#",
    ],
    [
      ".#..#",
      ".....",
      ".....",
      ".#..#",
      ".....",
    ],
    [
      ".....",
      ".....",
      ".##..",
      ".##..",
      ".....",
    ],
    [
      "#.###",
      ".##.#",
      "##.##",
      ".#.#.",
      ".##.#",
    ],
  ]
  |> list.each(fn(field) {
    let n =
      field
      |> day_3.parse_field()
      |> day_3.squares_in_field_grid_aligned()
    assert n == 1
  })
}

pub fn two_squares_test() {
  [
    [
      "#..#",
      ".##.",
      ".##.",
      "#..#",
    ],
    [
      "#...#",
      ".....",
      "..#.#",
      ".....",
      "#.#.#",
    ],
    [
      "#...#..",
      ".......",
      "..#...#",
      ".......",
      "#...#..",
      ".......",
      "..#...#",
    ],
    [
      ".##..",
      ".##.#",
      ".....",
      "#.##.",
      "..##.",
    ],
  ]
  |> list.each(fn(field) {
    let n =
      field
      |> day_3.parse_field()
      |> day_3.squares_in_field_grid_aligned()
    assert n == 2
  })
}

pub fn five_squares_test() {
  let field = [
    "#.#.#",
    ".....",
    "#.#.#",
    ".....",
    "#.#.#",
  ]

  field
  |> day_3.parse_field()
  |> day_3.squares_in_field_grid_aligned()
  |> fn(n) {
    assert n == 5
  }
}

pub fn many_squares_test() {
  let field = [
    "#####",
    "#####",
    "#####",
    "#####",
    "#####",
  ]

  field
  |> day_3.parse_field()
  |> day_3.squares_in_field_grid_aligned()
  |> fn(n) {
    assert n == 30
  }
}

pub fn one_square_any_rotation_test() {
  [
    [
      "#...#",
      ".....",
      ".....",
      ".....",
      "#...#",
    ],
    [
      ".#...",
      "....#",
      ".....",
      "#....",
      "...#.",
    ],
    [
      "..#..",
      ".....",
      "#...#",
      ".....",
      "..#..",
    ],
    [
      "....#..",
      ".......",
      "#......",
      ".......",
      "......#",
      ".......",
      "..#....",
    ],
  ]
  |> list.each(fn(field) {
    let n =
      field
      |> day_3.parse_field()
      |> day_3.squares_in_field_general_case()
    assert n == 1
  })
}

pub fn six_squares_any_rotation_test() {
  [
    [
      "#..#..#",
      ".......",
      ".......",
      "#..#..#",
      ".......",
      ".......",
      "#..#..#",
    ],
    [
      "..#....",
      "....#..",
      ".#....#",
      "...#...",
      "#....#.",
      "..#....",
      "....#..",
    ],
  ]
  |> list.each(fn(field) {
    let n =
      field
      |> day_3.parse_field()
      |> day_3.squares_in_field_general_case()
    assert n == 6
  })
}

pub fn five_squares_any_rotation_test() {
  let field = [
    "#.###",
    ".##.#",
    "##.##",
    ".#.#.",
    ".##.#",
  ]

  field
  |> day_3.parse_field()
  |> day_3.squares_in_field_general_case()
  |> fn(n) {
    assert n == 5
  }
}

pub fn many_squares_any_rotation_test() {
  let field = [
    "#######",
    "#######",
    "#######",
    "#######",
    "#######",
    "#######",
    "#######",
  ]

  field
  |> day_3.parse_field()
  |> day_3.squares_in_field_general_case()
  |> fn(n) {
    assert n == 196
  }
}
