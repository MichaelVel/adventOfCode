import gleam/int
import gleam/io
import gleam/list
import gleam/order.{type Order, Eq, Gt, Lt}
import gleam/string
import simplifile

type Waypoint {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
}

fn rank(w: Waypoint) -> Int {
  case w {
    Orange -> 0
    Yellow -> 1
    Green -> 2
    Blue -> 3
    Violet -> 4
    Red -> 5
  }
}

fn compare(a: Waypoint, b: Waypoint) -> Order {
  case rank(a), rank(b) {
    ra, rb if ra < rb -> Lt
    ra, rb if ra > rb -> Gt
    _, _ -> Eq
  }
}

fn parse_waypoint(char: String) -> Result(Waypoint, Nil) {
  case char {
    "r" -> Ok(Red)
    "o" -> Ok(Orange)
    "y" -> Ok(Yellow)
    "g" -> Ok(Green)
    "b" -> Ok(Blue)
    "v" -> Ok(Violet)
    _ -> {
      echo char
      Error(Nil)
    }
  }
}

fn move(current: Waypoint, next: Waypoint) -> Int {
  let movements = rank(next) - { rank(current) + 1 }
  let n_of_waypoints = 6
  let assert Ok(res) = int.modulo(movements, n_of_waypoints)
  res + 1
}

pub fn read_input(file_name: String) -> List(String) {
  let assert Ok(input) = simplifile.read(file_name)

  input
  |> string.trim_end()
  |> string.to_graphemes()
}

fn run_program(current_pos: Waypoint, program: List(Waypoint), acc: Int) -> Int {
  case program {
    [] -> acc
    [waypoint, ..rest] -> {
      let new_acc = move(current_pos, waypoint)
      run_program(waypoint, rest, acc + new_acc)
    }
  }
}

pub fn main() -> Nil {
  let program =
    read_input("input.txt")
    // "roygbv"
    // |> string.to_graphemes()
    |> list.map(fn(char) {
      let assert Ok(waypoint) = parse_waypoint(char)
      waypoint
    })

  let starting_position = Red

  let n = run_program(starting_position, program, 0)
  io.println("value: " <> int.to_string(n))

  let sorted_program =
    program
    |> list.sort(fn(a, b) { compare(b, a) })
  // |> echo

  let n = run_program(starting_position, sorted_program, 0)
  io.println("max value: " <> int.to_string(n))
}
