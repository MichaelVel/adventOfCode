import gleam/list
import gleeunit

import day_4

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn barcode_in_good_condition_test() {
  let tests = [
    #("rgbrgbrgbr", 3),
    #("royygbv", 7),
    #("roygbvroygbvroygbvroygbvroygbvroygbv", 6),
    #("rrrrrrrrrrrrrrrrrrrrr", 1),
  ]

  tests
  |> list.each(fn(a) {
    let #(barcode, expected) = a
    let result = day_4.minimum_program_length(barcode)
    assert result == expected
  })
}

pub fn barcode_in_bad_condition_test() {
  let tests = [
    #("?rv", 2),
    #("o??v???y", 5),
    #("??bg?v??", 4),
    #("??b?????", 1),
    #("???", 1),
    #("?", 1),
    #("???g?o", 3),
    #("??g???y?", 3),
  ]

  tests
  |> list.each(fn(a) {
    let #(barcode, expected) = a
    let result = day_4.minimum_program_length(barcode)
    assert result == expected
  })
}
