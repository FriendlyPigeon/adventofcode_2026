import gleam/dict
import gleam/int
import gleam/list
import gleam/order
import gleam/string

pub type Instruction {
  Between(id: String, a_id: String, b_id: String)
  Location(id: String, x: Int, y: Int)
  Relative(id: String, away_from_id: String, x_delta: Int, y_delta: Int)
  KeyItem(id: String, a_id: String, b_id: String)
}

fn instruction_sorter(
  instruction_a: Instruction,
  instruction_b: Instruction,
) -> order.Order {
  case instruction_a == instruction_b {
    True -> order.Eq
    False -> {
      case instruction_a, instruction_b {
        KeyItem(_, _, _), _ -> order.Gt
        _, KeyItem(_, _, _) -> order.Lt
        Location(_, _, _), Location(_, _, _) -> order.Eq
        Location(_, _, _), _ -> order.Lt
        _, Location(_, _, _) -> order.Gt
        _, _ -> order.Eq
      }
    }
  }
}

fn get_coordinates_from_instructions(
  coordinates_dict: dict.Dict(String, #(Int, Int)),
  instructions: List(Instruction),
) -> #(Int, Int) {
  echo dict.size(coordinates_dict)
  case list.first(instructions) {
    Ok(Location(id, x, y)) -> {
      let updated_dict = dict.insert(coordinates_dict, id, #(x, y))
      get_coordinates_from_instructions(
        updated_dict,
        list.drop(instructions, 1),
      )
    }
    Ok(Between(id, a_id, b_id)) -> {
      case dict.get(coordinates_dict, a_id), dict.get(coordinates_dict, b_id) {
        Ok(#(a_x, a_y)), Ok(#(b_x, b_y)) -> {
          let new_coordinates = #({ b_x + a_x } / 2, { b_y + a_y } / 2)
          let updated_dict = dict.insert(coordinates_dict, id, new_coordinates)
          let updated_instructions = list.drop(instructions, 1)
          get_coordinates_from_instructions(updated_dict, updated_instructions)
        }
        _, _ -> {
          echo "not enough info"
          let assert Ok(first_instruction) = list.first(instructions)
          let updated_instructions =
            list.drop(instructions, 1) |> list.append([first_instruction])
          get_coordinates_from_instructions(
            coordinates_dict,
            updated_instructions,
          )
        }
      }
    }
    Ok(Relative(id, away_from_id, x_delta, y_delta)) -> {
      case dict.get(coordinates_dict, away_from_id) {
        Ok(#(away_from_x, away_from_y)) -> {
          let updated_dict =
            dict.insert(coordinates_dict, id, #(
              away_from_x + x_delta,
              away_from_y + y_delta,
            ))
          let updated_instructions = list.drop(instructions, 1)
          get_coordinates_from_instructions(updated_dict, updated_instructions)
        }
        Error(Nil) -> {
          case dict.get(coordinates_dict, id) {
            Ok(#(away_from_x, away_from_y)) -> {
              let updated_dict =
                dict.insert(coordinates_dict, away_from_id, #(
                  away_from_x - x_delta,
                  away_from_y - y_delta,
                ))
              let updated_instructions = list.drop(instructions, 1)
              get_coordinates_from_instructions(
                updated_dict,
                updated_instructions,
              )
            }
            Error(Nil) -> {
              echo "not enough info"
              let assert Ok(first_instruction) = list.first(instructions)
              let updated_instructions =
                list.drop(instructions, 1) |> list.append([first_instruction])
              get_coordinates_from_instructions(
                coordinates_dict,
                updated_instructions,
              )
            }
          }
        }
      }
    }
    Ok(KeyItem(id, a_id, b_id)) -> {
      case dict.get(coordinates_dict, a_id), dict.get(coordinates_dict, b_id) {
        Ok(#(a_x, a_y)), Ok(#(b_x, b_y)) -> {
          let key_item_coordinates = #({ b_x + a_x } / 2, { b_y + a_y } / 2)
          //let updated_dict =
          //  dict.insert(coordinates_dict, id, key_item_coordinates)
          //let updated_instructions = list.drop(instructions, 1)
          //get_coordinates_from_instructions(updated_dict, updated_instructions)
          key_item_coordinates
        }
        _, _ -> {
          let assert Ok(first_instruction) = list.first(instructions)
          let updated_instructions =
            list.drop(instructions, 1) |> list.append([first_instruction])
          get_coordinates_from_instructions(
            coordinates_dict,
            updated_instructions,
          )
        }
      }
    }
    Error(Nil) -> panic as "not reachable"
  }
}

pub fn pt_1(input: String) {
  let instructions =
    string.split(input, on: "\n")
    |> list.map(fn(line) {
      let words = string.split(line, on: " ")
      case words {
        ["SHOVEL", "is", "between", between_a, "and", between_b] ->
          KeyItem("SHOVEL", between_a, between_b)
        [location, "is", "between", between_a, "and", between_b] ->
          Between(location, between_a, between_b)
        [location, "is", "at", x_and_y] -> {
          let assert [x_string, y_string] = string.split(x_and_y, on: ",")
          let assert Ok(x) = int.parse(x_string)
          let assert Ok(y) = int.parse(y_string)
          Location(location, x, y)
        }
        [location, "is", x_and_y_delta, "from", from] -> {
          let assert [x_delta_string, y_delta_string] =
            string.split(x_and_y_delta, on: ",")
          let assert Ok(x_delta) = int.parse(x_delta_string)
          let assert Ok(y_delta) = int.parse(y_delta_string)
          Relative(location, from, x_delta, y_delta)
        }
        _ -> panic as "Invalid instruction"
      }
    })
  let sorted_instructions = list.sort(instructions, instruction_sorter)
  let coordinates =
    get_coordinates_from_instructions(dict.new(), sorted_instructions)
  //let assert Ok(shovel_coordinates) = dict.get(coordinates, "SHOVEL")
  coordinates
}

pub fn pt_2(input: String) {
  todo
  // let instructions =
  //   string.split(input, on: "\n")
  //   |> list.map(fn(line) {
  //     let words = string.split(line, on: " ")
  //     case words {
  //       ["X", "is", "between", between_a, "and", between_b] ->
  //         KeyItem("X", between_a, between_b)
  //       [location, "is", "between", between_a, "and", between_b] ->
  //         Between(location, between_a, between_b)
  //       [location, "is", "at", x_and_y] -> {
  //         let assert [x_string, y_string] = string.split(x_and_y, on: ",")
  //         let assert Ok(x) = int.parse(x_string)
  //         let assert Ok(y) = int.parse(y_string)
  //         Location(location, x, y)
  //       }
  //       [location, "is", x_and_y_delta, "from", from] -> {
  //         let assert [x_delta_string, y_delta_string] =
  //           string.split(x_and_y_delta, on: ",")
  //         let assert Ok(x_delta) = int.parse(x_delta_string)
  //         let assert Ok(y_delta) = int.parse(y_delta_string)
  //         Relative(location, from, x_delta, y_delta)
  //       }
  //       _ -> panic as "Invalid instruction"
  //     }
  //   })
  // let sorted_instructions = list.sort(instructions, instruction_sorter)
  // echo sorted_instructions
  // let coordinates =
  //   get_coordinates_from_instructions(dict.new(), sorted_instructions)
  // //let assert Ok(x_coordinates) = dict.get(coordinates, "X")
  // coordinates
}
