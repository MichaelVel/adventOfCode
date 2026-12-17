import day_6
import gleam/dict
import gleam/list
import gleam/order
import gleam/set
import gleam/string
import gleeunit

import graph

pub fn main() -> Nil {
  gleeunit.main()
}

// gleeunit test functions end in `_test`
pub fn hello_world_test() {
  let name = "Joe"
  let greeting = "Hello, " <> name <> "!"

  assert greeting == "Hello, Joe!"
}

fn normalize(input: List(#(String, List(String)))) -> List(#(String, String)) {
  input
  |> list.flat_map(fn(tuple) {
    let #(node_a, nodes) = tuple
    nodes
    |> list.map(fn(node_b) { #(node_a, node_b) })
  })
  |> list.sort(fn(tuple1, tuple2) {
    let #(a1, b1) = tuple1
    let #(a2, b2) = tuple2

    case string.compare(a1, a2), string.compare(b1, b2) {
      order.Eq, comp -> comp
      comp, _ -> comp
    }
  })
}

pub fn parse_graph_test() {
  let input = [
    "7-8",
    "6-9,8",
    "1-4,6",
    "5-7,6,2",
    "9-2,4",
    "3-1",
    "8-3",
  ]

  let expected =
    [
      #("4", ["9", "1"]),
      #("2", ["9", "5"]),
      #("7", ["8", "5"]),
      #("3", ["8", "1"]),
      #("9", ["4", "2", "6"]),
      #("5", ["7", "2", "6"]),
      #("8", ["7", "3", "6"]),
      #("1", ["4", "3", "6"]),
      #("6", ["1", "9", "5", "8"]),
    ]
    |> normalize()

  let graph = graph.parse(input)

  let result =
    graph.edges
    |> dict.to_list()
    |> normalize()

  assert expected == result
}

pub fn bfs_test() {
  let input = [
    "7-8",
    "6-9,8",
    "1-4,6",
    "5-7,6,2",
    "9-2,4",
    "3-1",
    "8-3",
  ]

  let expected =
    dict.new()
    |> dict.insert(0, set.from_list(["4"]))
    |> dict.insert(1, set.from_list(["9", "1"]))
    |> dict.insert(2, set.from_list(["3", "6", "2"]))
    |> dict.insert(3, set.from_list(["8", "5"]))
    |> dict.insert(4, set.from_list(["7"]))

  let result =
    graph.parse(input)
    |> day_6.distances(from: "4")

  assert expected == result
}

pub fn center_node_test() {
  let input = [
    "7-8",
    "6-9,8",
    "1-4,6",
    "5-7,6,2",
    "9-2,4",
    "3-1",
    "8-3",
  ]

  let expected = "6"

  let result =
    graph.parse(input)
    |> day_6.center_node()

  assert expected == result
}
