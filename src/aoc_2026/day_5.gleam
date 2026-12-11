import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string

pub type Button {
  Input(Int)
  Multiply(Int)
  Divide(Int)
  Replace(Int, Int)
  Octal
  Backspace
  NoButton
}

fn string_to_button(button_string: String) -> Button {
  let button_trimmed =
    string.remove_prefix(button_string, "[") |> string.remove_suffix("]")
  let first_char = string.slice(button_trimmed, 0, 1)
  let second_char = string.slice(button_trimmed, 1, 1)
  let fourth_char = string.slice(button_trimmed, 3, 1)
  case first_char {
    "*" -> Multiply(int.parse(second_char) |> result.unwrap(-1))
    "/" -> Divide(int.parse(second_char) |> result.unwrap(-1))
    "o" -> Octal
    "b" -> Backspace
    _ -> {
      case fourth_char {
        "" -> Input(int.parse(first_char) |> result.unwrap(-1))
        _ ->
          Replace(
            int.parse(first_char) |> result.unwrap(-1),
            int.parse(fourth_char) |> result.unwrap(-1),
          )
      }
    }
  }
}

fn get_button_list(input: String) {
  let button_strings = string.split(input, on: " ")
  list.map(button_strings, fn(button_string) { string_to_button(button_string) })
}

fn process_button(screen: Int, button_pressed: Button) -> Int {
  case button_pressed {
    Input(num) ->
      int.to_string(screen)
      |> string.append(int.to_string(num))
      |> int.parse
      |> result.unwrap(-1)
    Multiply(num) -> screen * num
    Divide(num) -> screen / num
    Replace(starting_num, ending_num) -> {
      let screen_string = int.to_string(screen)
      let starting_num_string = int.to_string(starting_num)
      let ending_num_string = int.to_string(ending_num)
      string.replace(
        screen_string,
        each: starting_num_string,
        with: ending_num_string,
      )
      |> int.parse
      |> result.unwrap(-1)
    }
    Octal ->
      int.to_base8(screen)
      |> int.parse
      |> result.unwrap(-1)
    Backspace -> {
      let screen_string = int.to_string(screen)
      let new_screen = string.drop_end(screen_string, 1)
      case new_screen {
        "" -> 0
        _ ->
          int.parse(new_screen)
          |> result.unwrap(-1)
      }
    }
    NoButton -> screen
  }
}

fn press_button_recur(
  starting_outputs: set.Set(Int),
  all_buttons: List(Button),
) -> set.Set(Int) {
  let starting_size = set.size(starting_outputs)
  let new_outputs =
    list.fold(all_buttons, starting_outputs, fn(outputs_1, button) {
      set.fold(starting_outputs, outputs_1, fn(outputs_2, screen) {
        let new_screen = process_button(screen, button)
        case new_screen > 9999 {
          True -> outputs_2
          False -> set.insert(outputs_2, new_screen)
        }
      })
    })
  let new_size = set.size(new_outputs)
  case new_size == starting_size {
    True -> new_outputs
    False -> press_button_recur(new_outputs, all_buttons)
  }
}

pub fn pt_1(input: String) {
  let button_list = get_button_list(input)
  let all_possible_outputs =
    list.fold(button_list, set.new(), fn(possible_numbers_1, button_1) {
      list.fold(
        button_list,
        possible_numbers_1,
        fn(possible_numbers_2, button_2) {
          list.fold(
            button_list,
            possible_numbers_2,
            fn(possible_numbers_3, button_3) {
              let starting_screen = 0
              let new_screen =
                process_button(starting_screen, button_1)
                |> process_button(button_2)
                |> process_button(button_3)
              set.insert(possible_numbers_3, new_screen)
            },
          )
        },
      )
    })
  set.fold(all_possible_outputs, 0, fn(sum_of_outputs, output) {
    sum_of_outputs + output
  })
}

pub fn pt_2(input: String) {
  let button_list = get_button_list(input)
  let all_outputs = press_button_recur(set.from_list([0]), button_list)
  set.fold(all_outputs, 0, fn(sum_of_outputs, output) {
    sum_of_outputs + output
  })
}
