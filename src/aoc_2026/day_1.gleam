import gleam/int
import gleam/list
import gleam/order
import gleam/result
import gleam/string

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
  let grouped_ids = group_ids(input) |> list.sort(by: order.reverse(list_size))

  let most_common_ids = take_three(grouped_ids)

  let most_common_multiplied_together =
    list.fold(most_common_ids, 1, fn(acc, id) { acc * id })

  most_common_multiplied_together
}

pub fn pt_2(input: String) {
  let grouped_ids = group_ids(input) |> list.sort(by: list_size)

  let least_common_ids = take_three(grouped_ids)

  let least_common_multiplied_together =
    list.fold(least_common_ids, 1, fn(acc, id) { acc * id })

  least_common_multiplied_together
}

fn group_ids(input: String) {
  let id_list: List(Int) =
    string.split(input, on: "\n")
    |> list.map(fn(id) { int.parse(id) |> result.unwrap(-1) })
    |> list.sort(by: int.compare)

  let id_grouped: List(List(Int)) = list.chunk(id_list, by: fn(id) { id })

  id_grouped
}

fn take_three(grouped_ids: List(List(Int))) -> List(Int) {
  list.take(grouped_ids, 3)
  |> list.map(fn(id_group) { list.take(id_group, 1) })
  |> list.flatten
}
