import gleam/int
import gleam/io
import gleam/list
import gleam/set.{type Set}
import gleam/string
import simplifile

pub type Coord {
  Coord(x: Int, y: Int)
}

pub type Field {
  Field(k: Int, coords: Set(Coord))
}

fn square_in_rotation(
  field: Field,
  tree: Coord,
  side_vector: #(Int, Int),
) -> Bool {
  let #(a, b) = side_vector
  let corners = [
    Coord(x: tree.x + a, y: tree.y + b),
    Coord(x: tree.x + a - b, y: tree.y + b + a),
    Coord(x: tree.x - b, y: tree.y + a),
  ]

  corners
  |> list.all(fn(coord) { set.contains(field.coords, coord) })
}

/// Count the field-aligned squares formed by the trees in a given field of size
/// k x k. 
@internal
pub fn squares_in_field_grid_aligned(field: Field) -> Int {
  set.fold(field.coords, 0, fn(counter, tree) {
    let max_squares_from_tree = field.k - tree.x
    let n_squares =
      int.range(from: 1, to: max_squares_from_tree, with: 0, run: fn(count, a) {
        // a rotation with b = 0 is a special case where the square is 
        // aligned with the grid
        case square_in_rotation(field, tree, #(a, 0)) {
          True -> count + 1
          False -> count
        }
      })
    counter + n_squares
  })
}

pub fn squares_in_field_general_case(field: Field) -> Int {
  set.fold(field.coords, 0, fn(counter, tree) {
    let max_extend = field.k
    let total_squares_for_tree =
      int.range(from: 1, to: max_extend, with: 0, run: fn(count, a) {
        let total_squares_for_rotations_of_a_length =
          int.range(from: 0, to: max_extend - a, with: 0, run: fn(count, b) {
            case square_in_rotation(field, tree, #(a, b)) {
              True -> count + 1
              False -> count
            }
          })
        count + total_squares_for_rotations_of_a_length
      })
    counter + total_squares_for_tree
  })
}

pub fn parse_field(field: List(String)) -> Field {
  let k = list.length(field)

  let coords =
    field
    |> list.index_map(fn(line, y) {
      line
      |> string.to_graphemes()
      |> list.index_map(fn(char, idx) { #(char, idx) })
      |> list.filter_map(fn(pair) {
        let #(char, x) = pair
        case char == "#" {
          True -> Ok(Coord(x: x, y: y))
          False -> Error(Nil)
        }
      })
    })
    |> list.flatten()
    |> list.fold(set.new(), fn(acc, coord) { set.insert(acc, coord) })

  Field(k, coords)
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
  |> parse_field()
  |> fn(field) {
    field
    |> squares_in_field_grid_aligned()
    |> int.to_string()
    |> fn(v) { io.println("result: " <> v) }

    field
    |> squares_in_field_general_case()
    |> int.to_string()
    |> fn(v) { io.println("result: " <> v) }
  }
}
