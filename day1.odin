package adventofcode_26

import "base:runtime"
import "core:fmt"
import "core:math"
import "core:mem"
import "core:os"
import "core:strconv"
import "core:strings"

when ODIN_DEBUG
{
    track : mem.Tracking_Allocator

    @(init)
    startup :: proc "contextless" ()
    {
        context = runtime.default_context()
        mem.tracking_allocator_init(&track, context.allocator)
        //track.bad_free_callback = mem.tracking_allocator_bad_free_callback_add_to_array
        context.allocator = mem.tracking_allocator(&track)
    }

    @(fini)
    shutdown :: proc "contextless" ()
    {
        context = runtime.default_context()
        if len(track.allocation_map) > 0
        {
            fmt.eprintf("=== %v allocations not freed: ===\n", len(track.allocation_map))
            total_size : int
            for _, entry in track.allocation_map
            {
                total_size += entry.size
                //fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
            }
            fmt.eprintf("%M bytes", total_size)
        }
        if len(track.bad_free_array) > 0
        {
            fmt.eprintf("=== %v incorrect frees (no allocation): ===\n", len(track.bad_free_array))
            for entry in track.bad_free_array
            {
                fmt.eprintf("- %p @ %v\n", entry.memory, entry.location)
            }
        }
        mem.tracking_allocator_destroy(&track)
    }
    //#+vet !unused-imports
}

// Allowing -vet to run with unused imports, but removing debug-only ones
when !ODIN_DEBUG
{
    //
    _ :: runtime
    _ :: mem
}

file_path :: "data/1_example.txt"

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

    for i in d {
        if(d[i] > curr_max_count){
            curr_max = i
            curr_max_count = d[i]
        }
        else if(d[i] < curr_min_count){
            curr_min = i
            curr_min_count = d[i]
        }
    }
    return curr_max, curr_min
}

@(require_results)
part_one_two :: proc(lines_input : []string) -> (int, int)
{
    le_counts := make(map[string]int)

    for i in lines_input {
        // pain and suffering
        if i == "" {
            continue
        }
        // bless odin 0 initialization
        le_counts[i] = le_counts[i] + 1
        curr_count := le_counts[i]
    }

    most_common_count :: 3
    top_x : [most_common_count]int
    bot_x : [most_common_count]int
    for id in 0..<most_common_count {
        le_max , le_min := find_max_min_by_value(le_counts)
        // implies allocating the int from the string
        top_x[id], _ = strconv.parse_int(strings.clone(le_max))
        bot_x[id], _ = strconv.parse_int(strings.clone(le_min))
        // delete from map so we can keep finding the remainder
        delete_key(&le_counts, le_max)
        delete_key(&le_counts, le_min)
    }
    // We're done with the map, yeet it
    delete(le_counts)

    // TODO: the loop above is pretty redudant for now, but
    // we could probably use `simd.reduce_mul_pairs` for the funsies
    le_max := 1
    le_min := 1
    for x in 0..<most_common_count {
        le_max = le_max * top_x[x]
        le_min = le_min * bot_x[x]
    }
    return le_max, le_min
}

@(require_results)
part_two :: proc(lines_input : []string) -> int
{
    return 0
}

main :: proc()
{
    lines, _ := read_file_as_lines(file_path)
    free_all(context.temp_allocator)
    defer delete(lines)

    part_one_answer, part_two_answer := part_one_two(lines)
    fmt.println("Part 1:", part_one_answer)
    fmt.println("Part 2:", part_two_answer)
}
