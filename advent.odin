package adventofcode_26

import "core:flags"
import "core:fmt"
import "core:os"
import "core:log"

ArgumentParser :: struct
{
    day :  uint `args:"required" usage:"Day to run"`,
    year : uint `usage:"Year to run, defaults to latest available year, based on current month.
    December -> current year
    Others -> last year"`,
}

main :: proc()
{
    context.logger = log.create_console_logger()

    args : ArgumentParser
    color_palette := flags.DEFAULT_COLOR_PALETTE
    flags.parse_or_exit(&args, os.args, style = .Unix, palette = color_palette)

    aoc_session := os.get_env("AOC_COOKIE", context.allocator)
    if aoc_session == "" {
        log.error("Could not load the 'AOC_COOKIE' for downloading inputs")
        return
    }

    // TODO: print headers

    // TODO: Handle year better
    if args.year < 2015 || args.year > 2026 {
        args.year = 2026
    }
    // TODO: setup directories (including cache)

    //content, err := download_input(day = args.day, year = args.year, session_cookie = aoc_session)
}
