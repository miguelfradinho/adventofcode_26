package adventofcode_26

import "core:fmt"
import "core:strconv"
import "core:strings"

file_path :: "data/1_example.txt"

@(require_results)
day_2 :: proc(lines_input : []string) -> (int, int)
{
    return 0, 0
}

main :: proc()
{
    lines, _ := read_file_as_lines(file_path)
    free_all(context.temp_allocator)
    defer delete(lines)

    part_one_answer, part_two_answer := day_2(lines)
    fmt.println("Part 1:", part_one_answer)
    fmt.println("Part 2:", part_two_answer)
}
