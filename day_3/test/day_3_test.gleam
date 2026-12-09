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
    assert day_3.count_squares(field) == 1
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
    assert day_3.count_squares(field) == 2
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

  assert day_3.count_squares(field) == 5
}

pub fn many_squares_test() {
  let field = [
    "#####",
    "#####",
    "#####",
    "#####",
    "#####",
  ]

  assert day_3.count_squares(field) == 30
}
