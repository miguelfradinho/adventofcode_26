#+vet
#+vet !unused-imports
package adventofcode_26

import "core:fmt"
import "base:runtime"

@(private="file", require_results)
solution_26_day_3_part1 :: proc(lines_input : []string) -> int
{
    return 0
}

solution_26_day_3 :: proc(lines : []string, allocator : runtime.Allocator)
{
    part_one_answer := solution_26_day_3_part1(lines)
    fmt.println("Part 1:", part_one_answer)
    //part_two_answer := day_2_part2(lines)
    fmt.println("Part 2:", 0)
}

import "core:testing"
@(test)
solution_26_day_3_test :: proc(t : ^testing.T)
{
    examples := [?]Example {
        { "./test/3_example_1.txt", 5, 0},
        { "./test/3_example_2.txt", 30, 0},
    }

    for x in examples {
        lines, _ := read_lines_from_filename(x.example_file, context.temp_allocator)
        if(x.expected_part1 != 0){
            part1 := solution_26_day_3_part1(lines)
            testing.expect(t, part1 == x.expected_part1)
        }
    }
}
