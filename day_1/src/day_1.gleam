import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/string
import simplifile

fn read_input(file_name: String) -> List(String) {
  let assert Ok(input) = simplifile.read(file_name)

  input
  |> string.trim_end()
  |> string.split(on: "\n")
}

pub fn main() -> Nil {
  let counter =
    read_input("input.txt")
    |> list.fold(dict.new(), fn(acc, ln) {
      dict.upsert(acc, ln, fn(n) {
        case n {
          option.Some(n) -> n + 1
          option.None -> 1
        }
      })
    })

  let sorted_by_counter_ids =
    counter
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(b.1, a.1) })
    |> list.map(fn(el) {
      let assert Ok(id) = int.parse(el.0)
      id
    })

  let assert [a, b, c, ..] = sorted_by_counter_ids
  io.println(int.to_string(a * b * c))

  let reversed = list.reverse(sorted_by_counter_ids)

  let assert [a, b, c, ..] = reversed
  io.println(int.to_string(a * b * c))
}
