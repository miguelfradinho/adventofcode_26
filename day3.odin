#+vet
#+vet !unused-imports
package adventofcode_26

import "core:fmt"
import "core:strings"
import "core:unicode/utf8"

@(require_results)
day_3 :: proc(lines_input : []string) -> int
{
    return 0
}

main_day_3 :: proc()
{
    file_path :: "data/3_example_1.txt"
    lines, _ := read_file_as_lines(file_path)
    free_all(context.temp_allocator)
    defer delete(lines)

    part_one_answer := day_3(lines)
    fmt.println("Part 1:", part_one_answer)
    //part_two_answer := day_2_part2(lines)
    //fmt.println("Part 2:", part_two_answer)
}
