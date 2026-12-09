import gleam/int
import gleam/io
import gleam/list
import gleam/set
import gleam/string
import simplifile

type SquareLine {
  SquareLine(pos: Int, start: Int, end: Int)
}

fn new_square_line(start: Int, end: Int, pos: Int) -> Result(SquareLine, Nil) {
  case end > start {
    True -> Ok(SquareLine(pos, start, end))
    False -> Error(Nil)
  }
}

fn length(line: SquareLine) {
  line.end - line.start
}

type Counter {
  Counter(lines: set.Set(SquareLine), n: Int)
}

fn update_counter(counter: Counter, line: SquareLine) -> Counter {
  let parallel_superior_line =
    SquareLine(pos: line.pos - length(line), start: line.start, end: line.end)

  let updated_n = case set.contains(counter.lines, parallel_superior_line) {
    True -> counter.n + 1
    False -> counter.n
  }

  let updated_set = set.insert(counter.lines, line)

  Counter(lines: updated_set, n: updated_n)
}

fn square_lines(line: String, field_pos: Int) -> List(SquareLine) {
  line
  |> string.to_graphemes()
  |> list.index_map(fn(v, i) { #(v, i) })
  |> list.filter_map(fn(tuple) {
    case tuple.0 == "#" {
      True -> Ok(tuple.1)
      False -> Error(Nil)
    }
  })
  |> list.combination_pairs()
  |> list.filter_map(fn(pair) { new_square_line(pair.0, pair.1, field_pos) })
}

@internal
pub fn count_squares(field: List(String)) -> Int {
  // my idea is simple: for each line check if each SquareLine *...* available 
  // is inside a given set, if so count it. After that insert the line and continue
  let starting_counter = Counter(lines: set.new(), n: 0)

  let counter =
    field
    |> list.index_fold(starting_counter, fn(seen, line, idx) {
      square_lines(line, idx)
      |> list.fold(seen, update_counter)
    })

  counter.n
}

fn read_input(filename: String) -> List(String) {
  let assert Ok(input) = simplifile.read(filename)

  input
  |> string.trim_end()
  |> string.split(on: "\n")
}

pub fn main() -> Nil {
  let input_filename = "input.txt"

  let input = read_input(input_filename)

  input
  |> count_squares()
  |> int.to_string()
  |> fn(v) { io.println("result: " <> v) }
}
