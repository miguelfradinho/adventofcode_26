package adventofcode_26

import "base:runtime"
import "core:flags"
import "core:fmt"
import "core:log"
import "core:mem"
import "core:os"
import "core:strings"
import "core:time"

when ODIN_DEBUG
{
    track : mem.Tracking_Allocator

    @(init)
    startup :: proc "contextless" ()
    {
        context = runtime.default_context()
        mem.tracking_allocator_init(&track, context.allocator)
        track.bad_free_callback = mem.tracking_allocator_bad_free_callback_add_to_array
        context.allocator = mem.tracking_allocator(&track)
        fmt.println("Initialized Tracking Allocator")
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
}

// Allowing -vet to run with unused imports, but removing debug-only ones
when !ODIN_DEBUG
{
    //
    _ :: runtime
    _ :: mem
}

ArgumentParser :: struct
{
    day :   uint `usage:"Day to run. If AoC it's still running this year, defaults to latest day.
    Otherwise, defaults to Day 1 of latest edition"`,
    year :  uint `usage:"Year to run, defaults to latest available year, based on current month.
    December -> current year
    Others -> last year"`,
    setup : bool `usage:"WIP - Setup stuff"`,
}

main :: proc()
{
    context.logger = log.create_console_logger()
    args : ArgumentParser
    color_palette := flags.DEFAULT_COLOR_PALETTE
    flags.parse_or_exit(&args, os.args, style = .Unix, palette = color_palette)

    // TODO: setup directories (including cache)

    aoc_session := os.get_env("AOC_COOKIE", context.allocator)
    if aoc_session == ""
    {
        log.error("Could not load the 'AOC_COOKIE' for downloading inputs")
        return
    }

    aoc_now := get_aoc_now()

    day, day_ok := get_advent_day(aoc_now, transmute(int)args.day)
    year, year_ok := get_advent_year(aoc_now, transmute(int)args.year)
    if !day_ok || !year_ok
    {
        fmt.println("Exiting...")
        return
    }

    // TODO: Make it properly support other years
    if year != 2026 do year = 2026

    fmt.printfln("Advent of Code - %v", year)
    // TODO: print headers


    // TODO: Maybe make this enumerated arrays so we can initialize them inline?
    // It'd cost some extra byte with the enum, but it'd definitely be cleaner
    solutions_26 : map[int]proc(_ : []string, _ : runtime.Allocator)
    solutions_26[1] = solution_26_day_1
    solutions_26[2] = solution_26_day_2
    solutions_26[3] = solution_26_day_3
    defer delete(solutions_26)

    solutions :  map[int]proc(_ : []string, _ : runtime.Allocator)

    switch year
    {
        case 2026: solutions = solutions_26
        case:
            fmt.eprintln("Year not implemented!")
            return
    }

    // Downloading the session helps us pre-fetch
    // Though ideally, we'd be able to download only as needed ig
    input_file, _ := get_input_file(day, year, session_cookie = aoc_session)

    if !(day in solutions) {
        fmt.eprintfln("Solution for Day %v %v is not implemented!", day, year)
        return
    }

    curr_sol := solutions[day]

    lines, _ := read_file_as_lines(input_file)
    free_all(context.temp_allocator)
    defer delete(lines)

    stopwatch : time.Stopwatch

    time.stopwatch_start(&stopwatch)
    curr_sol(lines, context.allocator)
    time.stopwatch_stop(&stopwatch)
    fmt.printfln("Time taken: %v", time.stopwatch_duration(stopwatch))
}
