import gleam/dict.{type Dict}
import gleam/io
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
      let visited = set.insert(visited, node)
      acc
    }
  }
}

pub fn distances(graph: Graph, from node: String) -> Dict(Int, Set(String)) {
  distances_bfs(graph, [#(node, 0)], set.new(), dict.new())
}

pub fn main() -> Nil {
  io.println("Hello from day_6!")
}
