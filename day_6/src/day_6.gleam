import gleam/dict.{type Dict}
import gleam/io
import gleam/list
import gleam/option
import gleam/set.{type Set}
import graph.{type Graph}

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

pub fn main() -> Nil {
  io.println("Hello from day_6!")
}
