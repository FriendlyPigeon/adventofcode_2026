import gleam/int
import gleam/list
import gleam/string
import iv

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
            let top_left_column = top_left_index % 141

            let top_right_index = top_left_index + square_size - 1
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
  let map =
    string.split(input, on: "\n")
    |> list.map(fn(line) { string.split(line, on: "") })
    |> list.flatten
    |> iv.from_list

  let square_sizes = int.range(from: 2, to: 141, with: [], run: list.prepend)

  list.fold(square_sizes, 0, fn(overall_square_count, square_size) {
    let rotations =
      int.range(from: 0, to: square_size - 1, with: [], run: list.prepend)
    overall_square_count
    + list.fold(
      rotations,
      0,
      fn(current_rotation_square_count, rotation_amount) {
        current_rotation_square_count
        + iv.index_fold(
          map,
          0,
          fn(current_size_square_count, _top_left_item, top_left_index) {
            let left_most_column = top_left_index % 141
            let top_most_row = top_left_index / 141

            let top_left_tree_row = top_left_index / 141
            let top_left_tree_column =
              { top_left_index + rotation_amount } % 141
            let top_left_tree_index =
              { 141 * top_left_tree_row } + top_left_tree_column

            let top_right_tree_row = top_most_row + rotation_amount
            let top_right_tree_column = left_most_column + square_size - 1
            let top_right_tree_index =
              { 141 * top_right_tree_row } + top_right_tree_column

            let bottom_left_tree_row =
              top_most_row + square_size - 1 - rotation_amount
            let bottom_left_tree_column = left_most_column
            let bottom_left_tree_index =
              { 141 * bottom_left_tree_row } + bottom_left_tree_column

            let bottom_right_tree_row = top_most_row + square_size - 1
            let bottom_right_tree_column =
              left_most_column + square_size - 1 - rotation_amount
            let bottom_right_tree_index =
              { 141 * bottom_right_tree_row } + bottom_right_tree_column

            case
              top_right_tree_column,
              top_right_tree_row,
              bottom_left_tree_row,
              bottom_left_tree_column,
              bottom_right_tree_row,
              bottom_right_tree_column
            {
              tr_col, tr_row, bl_row, bl_col, br_row, br_col
                if tr_col > 140
                || tr_col < 0
                || tr_row > 140
                || tr_row < 0
                || bl_col > 140
                || bl_col < 0
                || bl_row > 140
                || bl_row < 0
                || br_col > 140
                || br_col < 0
                || br_row > 140
                || br_row < 0
              -> current_size_square_count
              _, _, _, _, _, _ -> {
                let assert Ok(top_left_item) = iv.at(map, top_left_tree_index)
                let assert Ok(top_right_item) = iv.at(map, top_right_tree_index)
                let assert Ok(bottom_left_item) =
                  iv.at(map, bottom_left_tree_index)
                let assert Ok(bottom_right_item) =
                  iv.at(map, bottom_right_tree_index)
                case
                  top_left_item,
                  top_right_item,
                  bottom_left_item,
                  bottom_right_item
                {
                  "#", "#", "#", "#" -> current_size_square_count + 1
                  _, _, _, _ -> current_size_square_count
                }
                //   }
                // }
              }
            }
          },
        )
      },
    )
  })
}
