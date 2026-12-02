import gleam/dynamic
import gleam/dynamic/decode
import gleam/int
import gleam/list
import gleam/order
import gleam/string

pub type Waypoint {
  R
  O
  Y
  G
  B
  V
}

fn next_waypoint(current_waypoint: Waypoint) {
  case current_waypoint {
    R -> O
    O -> Y
    Y -> G
    G -> B
    B -> V
    V -> R
  }
}

fn move_to_waypoint(
  from starting_waypoint: Waypoint,
  to ending_waypoint: Waypoint,
) -> Int {
  move_to_waypoint_recur(1, next_waypoint(starting_waypoint), ending_waypoint)
}

fn move_to_waypoint_recur(
  counter: Int,
  from starting_waypoint: Waypoint,
  to ending_waypoint: Waypoint,
) -> Int {
  case starting_waypoint == ending_waypoint {
    True -> counter
    _ ->
      move_to_waypoint_recur(
        counter + 1,
        next_waypoint(starting_waypoint),
        ending_waypoint,
      )
  }
}

fn waypoint_decoder() -> decode.Decoder(Waypoint) {
  use decoded_string <- decode.then(decode.string)
  case decoded_string {
    "r" -> decode.success(R)
    "o" -> decode.success(O)
    "y" -> decode.success(Y)
    "g" -> decode.success(G)
    "b" -> decode.success(B)
    "v" -> decode.success(V)
    _ -> decode.failure(R, expected: "Waypoint Type")
  }
}

fn get_decoded_instructions(input: String) -> List(Waypoint) {
  let instructions = string.split(input, on: "")
  list.map(instructions, fn(instruction) {
    let result = decode.run(dynamic.string(instruction), waypoint_decoder())
    case result {
      Ok(waypoint_type) -> waypoint_type
      Error(_) -> panic as "Unexpected waypoint type that isn't roygbv given"
    }
  })
}

fn follow_instructions(waypoint_instructions: List(Waypoint)) -> Int {
  let end_results =
    list.fold(waypoint_instructions, #(R, 0), fn(acc, instruction) {
      let #(current_waypoint, distance) = acc
      #(instruction, distance + move_to_waypoint(current_waypoint, instruction))
    })
  let #(_last_waypoint, distance) = end_results
  distance
}

fn waypoint_to_number(waypoint: Waypoint) -> Int {
  case waypoint {
    R -> 0
    V -> 1
    B -> 2
    G -> 3
    Y -> 4
    O -> 5
  }
}

fn sort_waypoints(w1: Waypoint, with w2: Waypoint) -> order.Order {
  let w1_number = waypoint_to_number(w1)
  let w2_number = waypoint_to_number(w2)
  int.compare(w1_number, w2_number)
}

pub fn pt_1(input: String) {
  let decoded_instructions = get_decoded_instructions(input)
  follow_instructions(decoded_instructions)
}

pub fn pt_2(input: String) {
  let decoded_instructions = get_decoded_instructions(input)
  let sorted_instructions = list.sort(decoded_instructions, by: sort_waypoints)
  follow_instructions(sorted_instructions)
}
