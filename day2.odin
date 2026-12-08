#+vet
#+vet !unused-imports
package adventofcode_26

import "base:runtime"
import "core:fmt"
import "core:strings"
import "core:unicode/utf8"

@(private = "file", require_results)
solution_26_day_2_part1 :: proc(lines_input : []string) -> int
{
    // input is a single line
    input := lines_input[0]

    // Reading comprehension is hard, took me way to long to understand...
    waypoints_cyclical := "roygbv"
    curr_pos : int // starts at 'r'
    total_distance : int

    //fmt.println(input)

    for curr_input in input
    {
        curr_distance : int
        // obviously assuming ascci
        to_check := waypoints_cyclical[curr_pos + 1:]
        next_index := strings.index_rune(to_check, curr_input)

        //fmt.printfln("%v: curr %v, %v in '%v'? = %v" , waypoints_cyclical, waypoints_cyclical[curr_pos:curr_pos+1], curr_input, to_check, next_index)

        // oops, we went over it, so reset
        if (next_index == -1)
        {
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

    return total_distance
}

@(private = "file", require_results)
solution_26_day_2_part2 :: proc(lines_input : []string) -> int
{
    // input is a single line
    input := lines_input[0]

    //fmt.println(input, len(input))

    // note to self: don't put any length inside make...
    // strings.write_rune grows the capacity instead of reusing ig, so this would make our string roughly biggger than it really needs to
    le_input_sort_builder := strings.builder_make()
    defer strings.builder_destroy(&le_input_sort_builder)

    // kek, we prob could parse this way smarter, but we're lazing tbh
    sorted_waypoints := "rvbgyo"

    for i in sorted_waypoints
    {
        le_times := strings.count(input, utf8.runes_to_string({i}, context.temp_allocator))
        // we _could_ use strings.repeat, but then we'd have to worry about unnecessary allocations
        // so, just yolo and let optimization passes do their thing ig
        for _ in 0 ..< le_times
        {
            strings.write_rune(&le_input_sort_builder, i)
        }
    }

    le_real_input := strings.to_string(le_input_sort_builder)
    return solution_26_day_2_part1({le_real_input})
}

solution_26_day_2 :: proc(lines : []string, allocator : runtime.Allocator)
{
    part_one_answer := solution_26_day_2_part1(lines)
    fmt.println("Part 1:", part_one_answer)
    part_two_answer := solution_26_day_2_part2(lines)
    fmt.println("Part 2:", part_two_answer)
}


import "core:testing"
@(test)
solution_26_day_2_test :: proc(t : ^testing.T)
{
    day_2_examples := [?]Example {
        { "./test/2_example_1.txt", 16, 0},
        { "./test/2_example_2.txt", 11, 0},
        { "./test/2_example_3.txt", 30, 0},
        { "./test/2_example_4.txt", 35, 0},
        { "./test/2_example_5.txt", 0, 32},
        { "./test/2_example_6.txt", 0, 33},
        { "./test/2_example_7.txt", 0, 55},
        { "./test/2_example_8.txt", 0, 103},
    }
    for x in day_2_examples {
        lines, _ := read_lines_from_filename(x.example_file, context.temp_allocator)
        if(x.expected_part1 != 0){
            part1 := solution_26_day_2_part1(lines)
            testing.expect(t, part1 == x.expected_part1)
        }
        if(x.expected_part2 != 0){
            part2 := solution_26_day_2_part2(lines)
            testing.expect(t, part2 == x.expected_part2)
        }
    }
}
