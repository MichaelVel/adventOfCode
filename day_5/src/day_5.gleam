import buttom.{type Buttom, Bksp, Divide, Multiply, Number, Oct, ReplaceDigit}
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import simplifile

pub type Display =
  Option(String)

fn capped_value(val: Int, new_val: Int, at: Int) -> Int {
  case new_val <= at {
    True -> new_val
    False -> val
  }
}

pub fn press(display: Display, buttom: Buttom) -> Display {
  case display, buttom {
    None, Number(val) -> Some(int.to_string(val))

    Some(digits), Number(val) -> {
      let assert Ok(new_val) = int.parse(digits <> int.to_string(val))

      capped_value(val, new_val, 9999)
      |> int.to_string()
      |> Some()
    }

    Some(digits), Multiply(by) -> {
      let assert Ok(val) = int.parse(digits)
      let new_val = val * by

      capped_value(val, new_val, 9999)
      |> int.to_string()
      |> Some()
    }

    Some(digits), Divide(by) -> {
      let assert Ok(n) = int.parse(digits)
      Some(int.to_string(n / by))
    }

    Some(digits), ReplaceDigit(from, to) -> {
      let #(each, with) = #(int.to_string(from), int.to_string(to))
      Some(string.replace(digits, each, with))
    }

    None, ReplaceDigit(0, to) -> Some(int.to_string(to))

    Some(digits), Oct -> {
      let assert Ok(val) = int.parse(digits)
      let assert Ok(new_val) = int.parse(int.to_base8(val))

      capped_value(val, new_val, 9999)
      |> int.to_string()
      |> Some()
    }

    Some(digits), Bksp -> {
      let digits = string.drop_end(digits, 1)
      case string.length(digits) {
        0 -> None
        _ -> Some(digits)
      }
    }

    _, _ -> None
  }
  |> option.map(fn(v) {
    let assert Ok(n) = int.parse(v)

    n
    |> int.min(9999)
    |> int.to_string()
  })
}

fn iter(
  stack: List(#(Display, Int)),
  seen: dict.Dict(Int, Int),
  buttoms: List(Buttom),
) -> dict.Dict(Int, Int) {
  case stack {
    [tuple, ..remaining_stack] -> {
      let #(display, idx) = tuple
      let not_seen =
        buttoms
        |> list.map(fn(buttom) { press(display, buttom) })
        |> list.filter(fn(display) {
          let val = option.unwrap(display, "0")
          let assert Ok(val) = int.parse(val)
          !dict.has_key(seen, val)
        })
        |> list.map(fn(display) { #(display, idx + 1) })

      let updated_seen =
        not_seen
        |> list.fold(seen, fn(acc, tuple) {
          let #(display, idx) = tuple
          let val = option.unwrap(display, "0")
          let assert Ok(val) = int.parse(val)
          dict.insert(acc, val, idx)
        })

      let updated_stack = list.append(remaining_stack, not_seen)

      iter(updated_stack, updated_seen, buttoms)
    }
    [] -> seen
  }
}

pub fn sum_of_buttom_presses(buttoms: List(Buttom)) -> Int {
  iter([#(None, 0)], dict.new(), buttoms)
  |> dict.keys()
  |> int.sum()
}

pub fn sum_of_buttom_presses_capped(
  buttoms: List(Buttom),
  number_presses: Int,
) -> Int {
  iter([#(None, 0)], dict.new(), buttoms)
  |> dict.to_list()
  |> list.filter(fn(tuple) {
    let #(_, idx) = tuple
    idx <= number_presses
  })
  |> list.map(fn(tuple) {
    let #(n, _) = tuple
    n
  })
  |> int.sum()
}

fn read_input(input_file: String) -> String {
  let assert Ok(input) = simplifile.read(input_file)
  string.trim_end(input)
}

pub fn main() -> Nil {
  let assert Ok(buttoms) =
    "input.txt"
    |> read_input()
    |> buttom.parse_buttoms()

  let res = sum_of_buttom_presses_capped(buttoms, 3)
  io.println("sum: " <> int.to_string(res))

  let res = sum_of_buttom_presses(buttoms)
  io.println("sum of possible_values: " <> int.to_string(res))
}
