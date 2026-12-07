package adventofcode_26

import "base:runtime"
import "core:fmt"
import "core:log"
import "core:os"
import "core:strings"
import "vendor:curl"

Error :: enum
{
    Runtime_Error = 0, // Generic thing, unspecified
}

UtilsError :: union #shared_nil
{
    Error,
    os.Error,
}

read_file_as_lines :: proc
{
    read_lines_from_filename,
    read_lines_from_file,
}

@(require_results)
read_lines_from_filename :: proc(
    file_name : string,
    allocator := context.allocator,
    loc := #caller_location, // To help with tracking potential missing de-allocations
) -> (
    data : []string,
    err : os.Error,
)
{
    // Note: this is unnecessary, but here for clarity
    // Reading the entire file returns [a slice of] the file's contents
    f : []byte
    f_err : os.Error

    // If we used `context.allocator` instead of the `temp_allocator`
    //We'd be propagating both the pointers and the data, rather than only the lines we want
    // into the global program, which would make this procedure less "self-contained"
    f, f_err = os.read_entire_file(file_name, context.temp_allocator, loc = loc)
    if f_err != nil
    {
        log.errorf("Could not find file '%v' due to error '%v'", file_name, f_err)
        return nil, f_err
    }

    // As we're using the temporary one, we can leave the cleanup to the main program
    // So we don't really need to do `defer delete(f, context.temp_allocator)`

    // `f` is a (slice) []byte, doing `string(f)` will be a no-allocations alias of the data
    // (which ends up being probably equivalent to using transmute)
    f_data := string(f)
    // But we do want to return the lines themselves, not just 1 string, so a clone _will_ need to happen

    // (there's at least) 2 approaches we could take:
    // - 1) `split_lines_iterator` and on each iteration, append a cloned string to the dynamic array, and return as slice of it (basically, what https://odin-lang.org/news/read-a-file-line-by-line/#iterator-approach alludes to)
    // - 2) `split_lines` (what we're doing below)

    // We're taking the 2nd approach, and we'll only clone the entire string (file's contents) one time
    // Rather than cloning each individual line on each iteration (same storage, less allocations)
    file_lines, _ := strings.split_lines(
        s = strings.clone(f_data, allocator = allocator, loc = loc),
        allocator = allocator,
        loc = loc,
    )
    // Sure, we'll still have to incur on the allocations of `split_lines` of each  (new) slices [in practice, pointers+len]
    // But by doing this over the iterator, we never actually have to move the cloned string (nor does it ever get split, we still store the original with the line breaks)

    return file_lines, os.ERROR_NONE
}

@(require_results)
read_lines_from_file :: proc(
    file : ^os.File,
    allocator := context.allocator,
    loc := #caller_location,
) -> (
    data : []string,
    err : os.Error,
)
{
    f : []byte
    f_err : os.Error

    f, f_err = os.read_entire_file_from_file(file, context.temp_allocator, loc = loc)
    if f_err != nil
    {
        log.errorf("Unable to read '%v' due to error '%v'", file, f_err)
        return nil, f_err
    }

    // Transmute []u8 -> string is an alias
    f_data := transmute(string) f
    // Doing split_lines over the cloned data ensures the caller is still in control of the allocations

    file_lines, _ := strings.split_lines(
        s = strings.clone(f_data, allocator = allocator, loc = loc),
        allocator = allocator,
        loc = loc,
    )

    return file_lines, os.ERROR_NONE
}


INPUT_FOLDER_NAME :: "data"
CACHE_FOLDER_NAME :: ".aoc_input_cache"

input_file_name :: proc(day : int, ext := "txt", allocator : runtime.Allocator, loc := #caller_location) -> string
{
    return fmt.aprintf("%v_input.%v", day, ext, allocator = allocator)
}

/*
    Gets the fully-qualified path for the input folder.
    If `base_directory` is not provided, fetches the working_directory
*/
get_input_folder :: proc(base_directory : string = "", allocator : runtime.Allocator) -> string
{
    cwd := base_directory
    if cwd == ""
    {
        cwd, _ = os.get_working_directory(allocator)
    }

    path, _ := os.join_path({cwd, INPUT_FOLDER_NAME}, allocator = allocator)
    return path
}

@(require_results)
get_input_file :: proc(
    day : int,
    year : int,
    session_cookie : string,
    allocator := context.allocator,
    loc := #caller_location,
) -> (
    file : ^os.File,
    file_err : UtilsError,
)
{
    temp_allocator := context.temp_allocator
    input_name := input_file_name(day = day, allocator = temp_allocator)
    input_path, _ := os.join_path({get_input_folder(allocator = temp_allocator), input_name}, allocator = temp_allocator)

    // if it exists, easy peasy, just open it and return to the caller
    if os.exists(input_path)
    {
        log.infof("Loading %v", input_name)
        f := os.open(input_path) or_return
        return f, nil
    }

    // It doesn't exist, so we need to create a new file and store it
    f := os.create(input_path) or_return
    input_text, download_err := download_input(
        day,
        year,
        session_cookie = session_cookie,
        allocator = allocator,
        loc = loc,
    )
    if download_err != nil
    {
        return nil, download_err
    }

    os.write_string(f, input_text)
    os.flush(f)
    // reset the pointer, so we can read it
    os.seek(f, 0, .Start)
    return f, nil
}

/*
Downloads the input for Advent of Code & caches the download separately from the data folder.

**This is not throttled - It's meant to be used as a utility function, and should only be called once.**

User-Agent follows format as described in https://www.reddit.com/r/adventofcode/wiki/faqs/automation/

*Allocates Using Provided Allocator*

Returns the response's `content` as-is (without any trimming done)
*/
@(require_results)
download_input :: proc(
    day : int,
    year : int,
    session_cookie : string,
    use_cache : bool = true,
    allocator := context.allocator,
    loc := #caller_location,
) -> (
    content : string,
    err : UtilsError,
)
{
    // TODO: Make helpers for this so interacting with curl isn't as verbose

    temp_allocator := context.temp_allocator
    log_template_prefix := fmt.tprintf("%v - %v -", year, day)

    cwd, cwd_err := os.get_working_directory(temp_allocator)
    if cwd_err != nil
    {
        return "", cwd_err
    }

    cache_folder, cache_folder_err := os.join_path({cwd, CACHE_FOLDER_NAME}, temp_allocator)
    if cache_folder_err != nil
    {
        return "", os.Error(cache_folder_err)
    }

    // Sanity check - initializing the cached folder
    if !os.exists(cache_folder)
    {
        log.debugf("%v '%v' not found, creating...", log_template_prefix, cache_folder)
        if mkdir_err := os.make_directory(cache_folder); mkdir_err != nil
        {
            return "", mkdir_err
        }
    }

    cached_file_name := fmt.aprintf("%v_%v_input.cache", year, day, allocator = allocator)

    cached_file_path, __ := os.join_path({cache_folder, cached_file_name}, temp_allocator)

    // Checking if we have it cached and return it
    if use_cache && os.exists(cached_file_path)
    {
        log.infof("%v Skipping download, found cached input", log_template_prefix)
        f, f_err := os.read_entire_file(cached_file_path, allocator, loc = loc)
        if (f_err != nil)
        {
            return "", f_err
        }

        return string(f), nil
    }

    log.debugf("%v Cached input %v' not found", log_template_prefix, cached_file_path)

    // otherwise, we need to download it and cache it

    // TODO: Cookies
    curl.global_init(curl.GLOBAL_SSL)

    c := curl.easy_init()
    defer curl.easy_cleanup(c)
    if c == nil
    {
        log.errorf("%v Unable to initialize curl", log_template_prefix)
        return "", .Runtime_Error
    }

    // Allocate in the user-provided one, because we do wanna clean up after ourselves
    // and temp allocator is too much foot guns
    response_buffer, response_buffer_err := make([dynamic]byte, allocator)
    defer delete(response_buffer)

    data_callback :: proc "c" (contents : [^]byte, size : int, nmemb : int, userp : rawptr) -> int
    {
        context = runtime.default_context()
        real_size := size * nmemb
        memory := (^[dynamic]byte)(userp)

        n := len(memory^)
        resize(memory, n + real_size)
        copy(memory[n:], contents[:real_size])

        return real_size
    }

    user_agent : cstring = "github.com/miguelfradinho/adventofcode_26 by miguel.fradinho"
    endpoint := fmt.ctprintf("https://adventofcode.com/%v/day/%v/input", year, day)
    cookie := fmt.ctprintf("session=%v;", session_cookie)

    curl.easy_setopt(c, .URL, endpoint)
    curl.easy_setopt(c, .USERAGENT, user_agent)
    curl.easy_setopt(c, .WRITEFUNCTION, data_callback)
    curl.easy_setopt(c, .WRITEDATA, &response_buffer)
    curl.easy_setopt(c, .COOKIE, cookie)

    // Open the file _before_ performing the request, so if anything goes wrong, we don't unnecessarily download it
    cached_file, cached_file_err := os.create(cached_file_path)
    defer os.close(cached_file)
    if cached_file_err != nil
    {
        log.errorf("%v Unable to c ", log_template_prefix, endpoint)
        return "", .Runtime_Error
    }

    log.infof("%v Fetching from '%v'", log_template_prefix, endpoint)

    r := curl.easy_perform(c)
    if (r != .E_OK)
    {
        log.errorf("%v Request failed with ", log_template_prefix, endpoint)
        return "", .Runtime_Error
    }

    log.infof("%v Download Succesful, caching as '%v''", log_template_prefix, cached_file_name)

    // alias - []u8 -> string
    response_text := transmute(string)response_buffer[:]
    // no allocation
    response_text = strings.trim_space(response_text)

    // write the file
    _, write_err := os.write_string(cached_file, response_text)
    if write_err != nil
    {
        return "", write_err
    }
    // if we were unable to write, it's very unlikely that we won't be able to flush, so best guess
    _ = os.flush(cached_file)

    // clone the buffer so we can return it to the caller
    content = strings.clone(response_text)
    return content, nil
}
