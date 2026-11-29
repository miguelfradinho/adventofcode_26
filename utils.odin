package adventofcode_26

import "core:log"
import "core:os"
import "core:strings"

@(require_results)
read_file_as_lines :: proc(
    file : string,
    allocator := context.allocator,
    loc := #caller_location, // To help with tracking potential missing de-allocations
) -> (data: []string, err: os.Error)
{
    // Note: this is unnecessary, but here for clarity
    // Reading the entire file returns [a slice of] the file's contents
    f : []byte
    f_err : os.Error

    // If we used `context.allocator` instead of the `temp_allocator`
    //We'd be propagating both the pointers and the data, rather than only the lines we want
    // into the global program, which would make this procedure less "self-contained"
    f, f_err = os.read_entire_file(file, context.temp_allocator, loc = loc)
    if f_err != nil {
        log.errorf("Could not find file '%v' due to error '%v'", file, f_err)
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