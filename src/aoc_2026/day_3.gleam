import gleam/int
import gleam/list
import gleam/result
import gleam/string
import iv

const map_width = 141

const map_height = 141

pub fn pt_1(input: String) {
  let map =
    string.split(input, on: "\n")
    |> list.map(fn(line) { string.split(line, on: "") })
    |> list.flatten
    |> iv.from_list

  let square_sizes = int.range(from: 2, to: 141, with: [], run: list.prepend)

  list.fold(square_sizes, 0, fn(overall_square_count, square_size) {
    overall_square_count
    + iv.index_fold(
      map,
      0,
      fn(current_size_square_count, top_left_item, top_left_index) {
        case top_left_item {
          "." -> current_size_square_count
          "#" -> {
            let top_left_row = top_left_index / 141
            let top_left_column = top_left_index % 141

            let top_right_index = top_left_index + square_size - 1
            let top_right_row = top_left_row
            let top_right_column = top_left_column + square_size - 1

            let bottom_left_index =
              top_left_index + { 141 * { square_size - 1 } }
            let bottom_left_row = bottom_left_index / 141
            let bottom_left_column = top_left_column

            let bottom_right_index = bottom_left_index + square_size - 1
            let bottom_right_row = bottom_right_index / 141
            let bottom_right_column = bottom_left_column + square_size - 1

            case
              top_right_column,
              bottom_left_row,
              bottom_right_row,
              bottom_right_column
            {
              tr_col, bl_row, br_row, br_col
                if tr_col > 140 || bl_row > 140 || br_row > 140 || br_col > 140
              -> current_size_square_count
              _, _, _, _ -> {
                let assert Ok(top_right_item) = iv.at(map, top_right_index)
                let assert Ok(bottom_left_item) = iv.at(map, bottom_left_index)
                let assert Ok(bottom_right_item) =
                  iv.at(map, bottom_right_index)
                case
                  top_left_item,
                  top_right_item,
                  bottom_left_item,
                  bottom_right_item
                {
                  "#", "#", "#", "#" -> current_size_square_count + 1
                  _, _, _, _ -> current_size_square_count
                }
              }
            }
          }
          _ -> panic as "Unexpected value in map that isn't . or #"
        }
      },
    )
  })
}

pub fn pt_2(input: String) {
  todo
}
