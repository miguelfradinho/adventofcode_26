#+vet
#+vet !unused-imports
package adventofcode_26

import "core:fmt"
import "base:runtime"

@(require_results)
@(private="file")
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