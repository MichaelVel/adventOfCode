import gleam/dict
import gleam/int
import gleam/io
import gleam/list.{Continue, Stop}
import gleam/string
import simplifile

pub fn test_program_length(barcode: String, len: Int) -> Bool {
  let program =
    int.range(from: 0, to: len, with: dict.new(), run: fn(program, instr) {
      dict.insert(program, instr, "?")
    })

  let res =
    barcode
    |> string.to_graphemes()
    |> list.index_map(fn(color, idx) { #(color, idx) })
    |> list.fold_until(Ok(program), fn(program, tuple) {
      let #(color, idx) = tuple
      let assert Ok(program) = program
      let assert Ok(instr) = dict.get(program, idx % len)
      case color, instr {
        "?", _ -> Continue(Ok(program))
        _, "?" -> {
          let new_program = dict.insert(program, idx % len, color)
          Continue(Ok(new_program))
        }
        color, instr if color == instr -> Continue(Ok(program))
        _, _ -> Stop(Error(Nil))
      }
    })

  case res {
    Ok(_) -> True
    Error(Nil) -> False
  }
}

pub fn minimum_program_length(barcode: String) -> Int {
  let len = string.length(barcode)
  int.range(from: 1, to: len + 1, with: [], run: list.prepend)
  |> list.reverse()
  |> list.fold_until(1, fn(acc, len) {
    case test_program_length(barcode, len) {
      True -> Stop(int.max(acc, len))
      False -> Continue(len)
    }
  })
}

pub fn read_input(inputfile: String) -> List(String) {
  let assert Ok(input) = simplifile.read(inputfile)

  input
  |> string.trim_end()
  |> string.split(on: "\n")
}

pub fn main() -> Nil {
  let input =
    "input.txt"
    |> read_input()

  input
  |> list.map(fn(barcode) { minimum_program_length(barcode) })
  |> int.sum()
  |> fn(res) {
    let res = int.to_string(res)
    io.println("Sum of program lengths: " <> res)
  }

  input
  |> string.join("")
  |> minimum_program_length()
  |> fn(res) {
    let res = int.to_string(res)
    io.println("Min of gigantic barcode: " <> res)
  }
}
