import gleam/int
import gleam/list
import gleam/order
import gleam/result
import gleam/string
import simplifile

fn list_size(a: List(_), b: List(_)) -> order.Order {
  let length_a = list.length(a)
  let length_b = list.length(b)
  case length_a == length_b {
    True -> order.Eq
    False ->
      case length_a < length_b {
        True -> order.Lt
        False -> order.Gt
      }
  }
}

pub fn pt_1(input: String) {
  let id_list: List(Int) =
    string.split(input, on: "\n")
    |> list.map(fn(id) { int.parse(id) |> result.unwrap(-1) })
    |> list.sort(by: int.compare)

  let id_grouped: List(List(Int)) =
    list.chunk(id_list, by: fn(id) { id })
    |> list.sort(by: order.reverse(list_size))

  let most_common_ids =
    list.take(id_grouped, 3)
    |> list.map(fn(id_group) { list.take(id_group, 1) })
    |> list.flatten

  let most_common_multiplied_together =
    list.fold(most_common_ids, 1, fn(acc, id) { acc * id })

  most_common_multiplied_together
}

pub fn pt_2(input: String) {
  -1
}
