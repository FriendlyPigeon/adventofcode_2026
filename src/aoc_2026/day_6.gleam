import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import gleam/set
import gleam/string
import iv

fn get_connection_list(input: String) -> iv.Array(set.Set(Int)) {
  let connection_list =
    string.split(input, on: "\n")
    |> list.map(fn(connection) {
      let id =
        string.split(connection, on: "-")
        |> list.first
        |> result.unwrap("-1")
        |> int.parse
        |> result.unwrap(-1)
      let connected_to =
        string.split(connection, on: "-")
        |> list.last
        |> result.unwrap("-1,-2,-3")
        |> string.split(on: ",")
        |> list.map(fn(item) { int.parse(item) |> result.unwrap(-1) })
      #(id, connected_to)
    })
  // get all connections both ways
  let starting_array = iv.initialise(1681, fn(i) { set.new() })
  list.fold(connection_list, starting_array, fn(array, connections) {
    let from_connection = pair.first(connections)
    let to_connections = pair.second(connections)
    list.fold(to_connections, array, fn(new_array, to_connection) {
      iv.try_update(new_array, at: from_connection, with: fn(existing_set) {
        set.insert(existing_set, to_connection)
      })
      |> iv.try_update(at: to_connection, with: fn(existing_set) {
        set.insert(existing_set, from_connection)
      })
    })
  })
}

fn connections_with_id(
  array: iv.Array(set.Set(Int)),
) -> iv.Array(#(Int, set.Set(Int))) {
  iv.index_map(array, fn(item, index) { #(index, item) })
}

fn get_outer_layer(array: iv.Array(set.Set(Int))) -> iv.Array(set.Set(Int)) {
  iv.filter(array, fn(connection_set) {
    case set.size(connection_set) {
      n if n <= 3 && n >= 2 -> True
      _ -> False
    }
  })
}

fn remove_outer_layer(
  array: iv.Array(#(Int, set.Set(Int))),
) -> iv.Array(#(Int, set.Set(Int))) {
  let to_remove: iv.Array(#(Int, set.Set(Int))) =
    iv.filter(array, fn(connection_pair) {
      let #(_light_id, connections) = connection_pair
      case set.size(connections) {
        n if n <= 3 -> True
        _ -> False
      }
    })
  let to_remove_ids =
    iv.map(to_remove, fn(connection_pair) {
      let #(light_id, _connections) = connection_pair
      light_id
    })

  iv.filter(array, fn(connection_pair) {
    let #(_light_id, connections) = connection_pair
    case set.size(connections) {
      n if n == 4 -> True
      _ -> False
    }
  })
  |> iv.map(fn(connection_pair) {
    let #(light_id, connections) = connection_pair
    let updated_connections =
      iv.fold(to_remove_ids, connections, fn(new_connections, remove_id) {
        set.delete(new_connections, remove_id)
      })
    #(light_id, updated_connections)
  })
}

// fn get_next_layer(
//   array: iv.Array(set.Set(Int)),
//   already_included: iv.Array(set.Set(Int)),
// ) -> iv.Array(set.Set(Int)) {
//   iv.filter(array, fn(connection_set) {
//     !iv.any(already_included, fn(item) { item == connection_set })
//   })
// }

fn minimum_steps_to_border(
  array: iv.Array(set.Set(Int)),
  light_id: Int,
  steps: Int,
) -> Int {
  let connections = iv.get_or_default(array, light_id, set.from_list([-1]))
  case set.size(connections) {
    n if n >= 2 && n <= 3 -> steps
    _ -> {
      case steps {
        n if n > 20 -> {
          //echo "reached"
          n
        }
        _ -> {
          set.fold(connections, steps, fn(least_steps, connection) {
            let new_steps =
              minimum_steps_to_border(array, connection, steps + 1)
            case new_steps < least_steps {
              True -> new_steps
              False -> least_steps
            }
          })
        }
      }
    }
  }
}

fn remove_n_layers(
  array: iv.Array(#(Int, set.Set(Int))),
  layers: Int,
) -> iv.Array(#(Int, set.Set(Int))) {
  case layers {
    0 -> array
    _ -> remove_outer_layer(array) |> remove_n_layers(layers - 1)
  }
}

pub fn pt_1(input: String) {
  let connection_array = get_connection_list(input)
  let id_and_connection_array = connections_with_id(connection_array)
  remove_n_layers(id_and_connection_array, 20)
  |> iv.at(0)
  |> result.unwrap(#(-1, set.from_list([])))
  |> pair.first
  // let border_lights = get_outer_layer(connection_array)
  // iv.index_fold(connection_array, -1, fn(found_index, _connection_set, index) {
  //   case found_index != -1 {
  //     True -> found_index
  //     False -> {
  //       let steps_to_border =
  //         minimum_steps_to_border(connection_array, index + 1, 0)
  //       echo steps_to_border
  //       case steps_to_border == 20 {
  //         True -> index + 1
  //         False -> -1
  //       }
  //     }
  //   }
  // })
  // list.fold_until(connection_array, 1, fn(index, connection) {
  //   let steps_to_border = minimum_steps_to_border(connection_array, index, 0)
  //   case steps_to_border >= 20 {
  //     True -> list.Stop(index)
  //     False -> list.Continue(index + 1)
  //   }
  // })
}

pub fn pt_2(input: String) {
  todo
}
