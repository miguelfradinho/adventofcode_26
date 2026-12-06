package adventofcode_26

import "core:flags"
import "core:fmt"
import "core:log"
import "core:os"
import "core:time"
import "core:time/datetime"
import "core:time/timezone"

Error :: enum
{
    Runtime_Error = 0, // Generic thing, unspecified
    Argument_Error, // Incorrect argument passed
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

AOC_START_YEAR :: 2015

get_aoc_now :: proc() -> datetime.DateTime
{
    // now is already in UTC
    now, now_ok := time.time_to_datetime(time.now())
    if !now_ok
    {
        // Idk man, what are the odds?
        panic("For whatever reason, unable to get current time. Oopsie daisy")
    }
    // AoC days are released UTC-5, so correct to the timezone
    est_timezone, _ := timezone.region_load("EST", context.temp_allocator)

    aoc_now, aoc_err := timezone.datetime_to_tz(now, est_timezone)
    if !aoc_err
    {
        // Probably _might_ occur until Odin 2027
        panic("For whatever reason, could not correct to EST timezone")
    }
    assert(
        aoc_now.year >= AOC_START_YEAR,
        "If this fails, you're time travelling, so is it even relevant?",
    )

    return aoc_now
}


/*
    Returns a valid Advent of Code day (from 2025 onwards, there's only 12 days)

    If not provided, will default to latest day (if current AoC), or the 1st day of last year
*/
get_advent_day :: proc(aoc_now : datetime.DateTime, day : int) -> (_day : int, ok : bool)
{
    // If it's december, then we're in the latest edition
    is_current := aoc_now.month == i8(time.Month.December)
    aoc_year := is_current ? aoc_now.year : aoc_now.year - 1

    // from 2025 onwards is only 12 days
    last_day : i8 = aoc_now.year >= 2025 ? 12 : 25

    latest_day : i8 = is_current && aoc_now.day <= last_day ? aoc_now.day : 1

    // day was not provided
    if day == 0
    {
        return int(latest_day), true
    }

    // day was provided, so no assumptions, just validate
    if day < 1 || day > int(last_day)
    {
        fmt.eprintf(
            "%v is not a valid day! Advent of Code %v only runs from %v to %v",
            day,
            aoc_year,
            1,
            last_day,
        )
        return 0, false
    }
    return day, true
}

/*
    Returns a valid Advent of Code year (from 2015 onwards).

    If year not provided, defaults to the latest year (either current or last year)
*/
get_advent_year :: proc(aoc_now : datetime.DateTime, year : int) -> (_year : int, ok : bool)
{
    latest_year := int(aoc_now.year)

    // If it's currently december, then we're in the right year
    // otherwise just use the previous year
    latest_year = latest_year - (aoc_now.month == i8(time.Month.December) ? 0 : 1)

    // year was not provided
    if year == 0
    {
        return latest_year, true
    }

    // Year was provided, so no assumptions, just validation
    if year < AOC_START_YEAR || year > latest_year
    {
        fmt.eprintf(
            "%v is not a valid year! Advent of Code last edition was %v",
            year,
            latest_year,
        )
        return 0, false
    }

    return year, true
}

main :: proc()
{
    //context.logger = log.create_console_logger()

    args : ArgumentParser
    color_palette := flags.DEFAULT_COLOR_PALETTE
    flags.parse_or_exit(&args, os.args, style = .Unix, palette = color_palette)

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

    fmt.printfln("Advent of Code - %v", year)

    // TODO: print headers


    // TODO: setup directories (including cache)

    //input_file, _ := get_input_file(args.day, args.year, aoc_session)

    //content, __ := os.read_entire_file_from_file(input_file, allocator = context.allocator)

    //fmt.println(content)
    //content, err := download_input(day = args.day, year = args.year, session_cookie = aoc_session)
}
