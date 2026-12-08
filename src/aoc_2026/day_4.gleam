import gleam/int
import gleam/list
import gleam/string

fn take_every_from(
  list list: List(a),
  every every: Int,
  from start: Int,
) -> List(a) {
  list.index_fold(list.drop(list, start), [], fn(acc, item, index) {
    case index % every {
      0 -> list.prepend(acc, item)
      _ -> acc
    }
  })
}

fn are_all_same(list: List(String)) -> Bool {
  let unique_chars = list.unique(list)
  case list.length(unique_chars) {
    1 -> True
    2 -> {
      case list.contains(unique_chars, "?") {
        True -> True
        False -> False
      }
    }
    _ -> False
  }
}

pub fn pt_1(input: String) {
  let barcodes = string.split(input, on: "\n")

  list.fold(barcodes, 0, fn(total_instructions, barcode_string) {
    let barcode = barcode_string |> string.split(on: "")
    let instructions_needed =
      list.fold_until(barcode, 1, fn(acc, _) {
        let all_lists_contain_unique_char =
          int.range(from: 0, to: acc, with: [], run: fn(every_nth_list, j) {
            list.prepend(every_nth_list, take_every_from(barcode, acc, j))
          })
          |> list.all(fn(every_nth_group) { are_all_same(every_nth_group) })
        case all_lists_contain_unique_char {
          True -> list.Stop(acc)
          False -> list.Continue(acc + 1)
        }
      })
    total_instructions + instructions_needed
  })
}

pub fn pt_2(input: String) {
  let barcode =
    string.split(input, on: "")
    |> list.filter(fn(char) { char != "\n" })

  list.fold_until(barcode, 1, fn(acc, _) {
    let all_lists_contain_unique_char =
      int.range(from: 0, to: acc, with: [], run: fn(every_nth_list, j) {
        list.prepend(every_nth_list, take_every_from(barcode, acc, j))
      })
      |> list.all(fn(every_nth_group) { are_all_same(every_nth_group) })
    case all_lists_contain_unique_char {
      True -> list.Stop(acc)
      False -> list.Continue(acc + 1)
    }
  })
}
