#+vet
#+vet !unused-imports
package adventofcode_26

import "core:fmt"
import "core:strconv"
import "core:strings"

file_path :: "data/1_example.txt"

@(require_results)
day_2 :: proc(lines_input : []string) -> (int, int)
{
    // input is a single line
    input := lines_input[0]

    // Reading comprehension is hard, took me way to long to understand...
    waypoints_cyclical := "roygbv"
    curr_pos : int // starts at 'r'
    total_distance : int

    // pre-emptively for part 2, maybe we're wrong
    times_looped : int

    for curr_input in input {
        curr_distance : int
        // obviously assuming ascci
        to_check := waypoints_cyclical[curr_pos+1:]
        next_index := strings.index_rune(to_check, curr_input)

        //fmt.printfln("%v: curr %v, %v in '%v'? = %v" , waypoints_cyclical, waypoints_cyclical[curr_pos:curr_pos+1], curr_input, to_check, next_index)

        // oops, we went over it, so reset
        if(next_index == -1){
            // le_loop
            times_looped = times_looped + 1

            // note: technically assuming we have 1 byte runes (ASCII), but shhh
            curr_distance = len(to_check)

            // after we've looped, since it's cyclical, we're guaranteed to not be -1 again
            next_index = strings.index_rune(waypoints_cyclical, curr_input)

            curr_distance = curr_distance + next_index + 1
            //fmt.println("le distance", curr_distance)
            // update to the next char
            curr_pos = next_index
        }
        else
        {
            curr_distance = next_index + 1
            //fmt.println("le distance", curr_distance)
            // update to the next char
            curr_pos = curr_pos + curr_distance
        }

        total_distance = total_distance + curr_distance
    }

    return total_distance, 0
}

main :: proc()
{
    file_path :: "data/2_input.txt"
    lines, _ := read_file_as_lines(file_path)
    free_all(context.temp_allocator)
    defer delete(lines)

    part_one_answer, part_two_answer := day_2(lines)
    fmt.println("Part 1:", part_one_answer)
    fmt.println("Part 2:", part_two_answer)
}
