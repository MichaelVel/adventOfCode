import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set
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

pub fn presses(buttom_seq: List(Buttom)) -> Int {
  buttom_seq
  |> list.fold(None, fn(acc, buttom) { press(acc, buttom) })
  |> option.map(fn(v) { int.parse(v) |> option.from_result() })
  |> option.flatten()
  |> option.unwrap(0)
}

pub type Buttom {
  Number(val: Int)
  Multiply(by: Int)
  Divide(by: Int)
  ReplaceDigit(from: Int, to: Int)
  Oct
  Bksp
}

fn parse_buttom(input: String) -> Result(Buttom, Nil) {
  let chars =
    input
    |> string.to_graphemes()

  case chars {
    ["[", num, "]"] -> {
      let assert Ok(num) = int.parse(num)
      Ok(Number(num))
    }
    ["[", "*", num, "]"] -> {
      let assert Ok(num) = int.parse(num)
      Ok(Multiply(num))
    }
    ["[", "/", num, "]"] -> {
      let assert Ok(num) = int.parse(num)
      Ok(Divide(num))
    }
    ["[", n1, "-", ">", n2, "]"] -> {
      let assert Ok(from) = int.parse(n1)
      let assert Ok(to) = int.parse(n2)
      Ok(ReplaceDigit(from, to))
    }
    ["[", "o", "c", "t", "]"] -> {
      Ok(Oct)
    }

    ["[", "b", "k", "s", "p", "]"] -> {
      Ok(Bksp)
    }

    _ -> Error(Nil)
  }
}

pub fn parse_buttoms(input: String) -> Result(List(Buttom), Nil) {
  input
  |> string.split(" ")
  |> list.map(parse_buttom)
  |> result.all()
}

fn iter(
  stack: List(Display),
  seen: set.Set(Int),
  buttoms: List(Buttom),
) -> set.Set(Int) {
  case stack {
    [display, ..remaining_stack] -> {
      let not_seen =
        buttoms
        |> list.map(fn(buttom) { press(display, buttom) })
        |> list.filter(fn(display) {
          let val = option.unwrap(display, "0")
          let assert Ok(val) = int.parse(val)
          !set.contains(seen, val)
        })

      let updated_seen =
        not_seen
        |> list.fold(seen, fn(acc, display) {
          let val = option.unwrap(display, "0")
          let assert Ok(val) = int.parse(val)
          set.insert(acc, val)
        })

      let updated_stack = list.append(remaining_stack, not_seen)

      iter(updated_stack, updated_seen, buttoms)
    }
    [] -> seen
  }
}

pub fn sum_of_possible_values(buttoms: List(Buttom)) -> Int {
  iter([None], set.new(), buttoms) |> set.to_list() |> int.sum()
}

pub fn sum_of_buttom_presses(buttoms: List(Buttom), number_presses: Int) -> Int {
  let starting =
    list.filter(buttoms, fn(buttom) {
      case buttom {
        Number(_) -> True
        ReplaceDigit(0, _) -> True
        _ -> False
      }
    })

  let possible_combs =
    int.range(from: 0, to: number_presses, with: [], run: fn(acc, _) {
      case acc {
        [predecessor, ..rest] -> {
          let b =
            predecessor
            |> list.map(fn(lst) {
              list.map(buttoms, fn(buttom) { list.append(lst, [buttom]) })
            })
            |> list.flatten()

          [b, predecessor, ..rest]
        }
        [] -> [list.map(starting, fn(buttom) { [buttom] })]
      }
    })

  possible_combs
  |> list.flatten()
  |> list.fold(set.new(), fn(acc, comb) {
    let val = presses(comb)
    set.insert(acc, val)
  })
  |> set.to_list()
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
    |> parse_buttoms()

  let res = sum_of_buttom_presses(buttoms, 3)
  io.println("sum: " <> int.to_string(res))

  let res = sum_of_possible_values(buttoms)
  io.println("sum of possible_values: " <> int.to_string(res))
}
