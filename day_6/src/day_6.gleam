import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/set.{type Set}
import gleam/string
import graph.{type Graph}
import simplifile

fn distances_bfs(
  graph: Graph,
  stack: List(#(String, Int)),
  visited: Set(String),
  acc: Dict(Int, Set(String)),
) -> Dict(Int, Set(String)) {
  case stack {
    [] -> acc
    [#(node, idx), ..rest] -> {
      case set.contains(visited, node) {
        True -> distances_bfs(graph, rest, visited, acc)
        False -> {
          let updated_visited = set.insert(visited, node)
          let updated_acc =
            dict.upsert(acc, idx, fn(val) {
              val
              |> option.map(fn(nodes) { set.insert(nodes, node) })
              |> option.unwrap(set.from_list([node]))
            })

          let assert Ok(neighbors) = dict.get(graph.edges, node)
          let neighbors = list.map(neighbors, fn(n) { #(n, idx + 1) })
          let updated_stack = list.append(rest, neighbors)
          distances_bfs(graph, updated_stack, updated_visited, updated_acc)
        }
      }
    }
  }
}

pub fn distances(graph: Graph, from node: String) -> Dict(Int, Set(String)) {
  distances_bfs(graph, [#(node, 0)], set.new(), dict.new())
}

pub fn center_node(graph: Graph) -> String {
  let assert [starting_corner, ..other_corners] =
    graph.edges
    |> dict.to_list()
    |> list.filter_map(fn(tuple) {
      let #(node, neighbours) = tuple
      case list.length(neighbours) == 2 {
        True -> Ok(node)
        False -> Error(Nil)
      }
    })
    |> echo

  let distances_to_corners =
    distances(graph, starting_corner)
    |> dict.filter(fn(_, nodes) {
      list.any(other_corners, fn(corner) { set.contains(nodes, corner) })
    })

  let minimum_distance =
    distances_to_corners
    |> dict.keys()
    |> list.fold(option.None, fn(min, d) {
      option.or(min, option.Some(d))
      |> option.map(fn(min) { int.min(min, d) })
    })
    |> option.unwrap(0)

  let assert Ok(diagonal) = dict.get(distances_to_corners, minimum_distance)

  let assert [neighbour_corner, _] =
    other_corners
    |> list.filter(fn(corner) { set.contains(diagonal, corner) })

  let assert Ok(perpendicular_diagonal) =
    distances(graph, neighbour_corner)
    |> dict.get(minimum_distance)

  let assert [answer] =
    set.intersection(diagonal, perpendicular_diagonal)
    |> set.to_list()

  answer
}

pub fn main() -> Nil {
  let assert Ok(input) = simplifile.read("input.txt")

  let answer =
    input
    |> string.trim()
    |> string.split("\n")
    |> graph.parse()
    |> center_node()

  io.println("center node: " <> answer)
}
