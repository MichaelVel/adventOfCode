import buttom.{Bksp, Divide, Multiply, Number, Oct, ReplaceDigit}
import day_5
import gleam/int
import gleam/list
import gleam/option
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn parse_buttoms_test() {
  let input = "[9] [*9] [/2] [1->9] [oct] [bksp]"
  let expected = [
    Number(9),
    Multiply(9),
    Divide(2),
    ReplaceDigit(1, 9),
    Oct,
    Bksp,
  ]

  let assert Ok(buttoms) = buttom.parse_buttoms(input)

  list.map2(buttoms, expected, fn(a, b) { #(a, b) })
  |> list.each(fn(tuple) {
    let #(buttom_parsed, expected_buttom) = tuple
    assert buttom_parsed == expected_buttom
  })
}

pub fn press_test() {
  let tests = [
    #(1, "[9] [oct] [bksp]"),
    #(2, "[9] [/2] [/2]"),
    #(4, "[9] [/2]"),
    #(5, "[9] [oct] [/2]"),
    #(8, "[9] [*9] [bksp]"),
    #(9, "[9]"),
    #(11, "[9] [oct]"),
    #(13, "[9] [oct] [oct]"),
    #(36, "[9] [/2] [*9]"),
    #(40, "[9] [*9] [/2]"),
    #(49, "[9] [9] [/2]"),
    #(81, "[9] [*9]"),
    #(89, "[9] [*9] [1->9]"),
    #(99, "[9] [9]"),
    #(9, "[0->9]"),
    #(19, "[5] [*2] [0->9]"),
    #(119, "[9] [oct] [9]"),
    #(121, "[9] [*9] [oct]"),
    #(143, "[9] [9] [oct]"),
    #(729, "[9] [*9] [*9]"),
    #(819, "[9] [*9] [9]"),
    #(891, "[9] [9] [*9]"),
    #(999, "[9] [9] [9]"),
    #(8192, "[8] [1] [9] [2] [*2]"),
  ]

  tests
  |> list.each(fn(tuple) {
    let #(expected, input) = tuple

    let assert Ok(buttoms) = buttom.parse_buttoms(input)

    let res =
      buttoms
      |> list.fold(option.None, fn(display, buttom) {
        day_5.press(display, buttom)
      })

    let assert Ok(res) =
      option.unwrap(res, "0")
      |> int.parse()

    assert res == expected
  })
}

pub fn sum_of_time_test() {
  let input = "[9] [*9] [/2] [1->9] [oct] [bksp]"

  let assert Ok(buttoms) = buttom.parse_buttoms(input)

  let expected = 4268
  assert day_5.sum_of_buttom_presses_capped(buttoms, 3) == expected

  let expected = 35_332_647
  assert day_5.sum_of_buttom_presses(buttoms) == expected
}

pub fn sum_of_time_2_test() {
  let input = "[*9] [0->5] [1->9] [*6] [9] [/2] [6] [oct] [bksp]"
  let assert Ok(buttoms) = buttom.parse_buttoms(input)

  let expected = 20
  assert day_5.sum_of_buttom_presses_capped(buttoms, 1) == expected
}
