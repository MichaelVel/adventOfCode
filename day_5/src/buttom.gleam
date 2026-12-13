import gleam/int
import gleam/list
import gleam/result
import gleam/string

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
