import gleam/dict
import gleam/list
import gleam/option
import gleam/string

pub type Edges =
  dict.Dict(String, List(String))

pub type Graph {
  Graph(edges: Edges)
}

pub fn new() -> Graph {
  Graph(edges: dict.new())
}

fn insert_edge(edges: Edges, node_a: String, node_b: String) -> Edges {
  edges
  |> dict.upsert(node_a, fn(connected_edges) {
    case connected_edges {
      option.None -> [node_b]
      option.Some(connected_edges) -> [node_b, ..connected_edges]
    }
  })
}

pub fn insert(graph: Graph, node_a: String, node_b: String) -> Graph {
  let new_edges =
    graph.edges
    |> insert_edge(node_a, node_b)
    |> insert_edge(node_b, node_a)

  Graph(edges: new_edges)
}

pub fn parse(input: List(String)) -> Graph {
  input
  |> list.fold(new(), fn(graph, line) {
    let assert Ok(#(node, adjacent_nodes)) = string.split_once(line, on: "-")

    adjacent_nodes
    |> string.split(on: ",")
    |> list.fold(graph, fn(graph, adjacent_node) {
      insert(graph, node, adjacent_node)
    })
  })
}
