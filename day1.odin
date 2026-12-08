package adventofcode_26

import "base:runtime"
import "core:fmt"
import "core:math"
import "core:mem"
import "core:os"
import "core:strconv"
import "core:strings"

// D for dictionary, kek
find_max_min_by_value :: proc(d : map[string]int) -> (string, string)
{
    // Proper way would be to handle the nil values, but let's just be lazy
    assert(len(d) >= 0)
    curr_max : string
    curr_max_count : int

    curr_min : string
    // god bless odin
    curr_min_count := max(int)

    for i in d
    {
        if (d[i] > curr_max_count)
        {
            curr_max = i
            curr_max_count = d[i]
        }
        // note: Given short enough input, the min and max can be identical!
        if (d[i] < curr_min_count)
        {
            curr_min = i
            curr_min_count = d[i]
        }
    }
    return curr_max, curr_min
}

@(private = "file", require_results)
solution_26_day_1_both_parts :: proc(lines_input : []string, allocator : runtime.Allocator) -> (int, int)
{
    /*
        Note: Over provision the map since we _don't know_ beforehand the actual size, to ensure we don't trigger re-sizes
        On default optimization level (non-debug), this reduces time from 500-800us to 500-600us
    */
    // Allocate using the provided allocator so we can more accurately measure the allocations
    // (otherwise, if everything happens on the temp_allocator, we aren't actually tracking it)
    le_counts := make(map[string]int, capacity = len(lines_input), allocator = allocator)
    for i in lines_input
    {
        // pain and suffering, sanity check for any stray lines
        if i == ""
        {
            continue
        }
        // bless odin 0 initialization
        le_counts[i] = le_counts[i] + 1
        curr_count := le_counts[i]
    }

    most_common_count :: 3
    top_x : [most_common_count]int
    bot_x : [most_common_count]int
    for id in 0 ..< most_common_count
    {
        le_max, le_min := find_max_min_by_value(le_counts)
        // implies allocating the int from the string
        top_x[id], _ = strconv.parse_int(strings.clone(le_max, context.temp_allocator))
        bot_x[id], _ = strconv.parse_int(strings.clone(le_min, context.temp_allocator))
        // delete from map so we can keep finding the remainder
        delete_key(&le_counts, le_max)
        delete_key(&le_counts, le_min)
    }

    free_all(context.temp_allocator)
    // We're done with the map, yeet it
    delete(le_counts)

    // TODO: the loop above is pretty redudant for now, but
    // we could probably use `simd.reduce_mul_pairs` for the funsies
    le_max := 1
    le_min := 1
    for x in 0 ..< most_common_count
    {
        le_max = le_max * top_x[x]
        le_min = le_min * bot_x[x]
    }
    return le_max, le_min
}

solution_26_day_1 :: proc(lines : []string, allocator : runtime.Allocator)
{
    part_one_answer, part_two_answer := solution_26_day_1_both_parts(lines, allocator)
    fmt.println("Part 1:", part_one_answer)
    fmt.println("Part 2:", part_two_answer)
}

import "core:testing"
@(test)
solution_26_day_1_test :: proc(t : ^testing.T)
{

    day_1_example := Example{"./test/1_example.txt", 186276, 193050}

    lines, _ := read_lines_from_filename(day_1_example.example_file, context.temp_allocator)

    part1, part2 := solution_26_day_1_both_parts(lines, context.temp_allocator)
    testing.expect(t, part1 == day_1_example.expected_part1)
    testing.expect(t, part2 == day_1_example.expected_part2)
}
