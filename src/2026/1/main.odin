package main

import "core:fmt"
import "core:os"
import "core:time"
import "core:strings"
import "core:strconv"
import "core:slice"


top :: proc(i, j: slice.Map_Entry(int, int)) -> bool {
    return i.value > j.value
}

bottom :: proc(i, j: slice.Map_Entry(int, int)) -> bool {
    return i.value < j.value
}

solve1 :: proc (filename: string) {
	data, err := os.read_entire_file(filename, context.temp_allocator)
	if err != nil {
		panic("cannot read file")
	}

	it := string(data)
    line_num := 1
    freq := make(map[int]int)

    for line in strings.split_lines_iterator(&it) {
        val, _ := strconv.parse_int(line)
        if !(val in freq) {
            freq[val] = 1
        } else {
            freq[val] += 1
        }
    }

    entries, _ := slice.map_entries(freq)

    slice.sort_by(entries, top)

    result := 1
    for i:=0; i<3; i += 1 {
        result *= entries[i].key
    }

	fmt.println("Part 1 result: ", result)
}


solve2 :: proc (filename: string) {
	data, err := os.read_entire_file(filename, context.temp_allocator)
    if err != nil {
        panic("cannot read file")
    }

    it := string(data)
    line_num := 1
    freq := make(map[int]int)

    for line in strings.split_lines_iterator(&it) {
        val, _ := strconv.parse_int(line)
        if !(val in freq) {
            freq[val] = 1
        } else {
            freq[val] += 1
        }
    }

    entries, _ := slice.map_entries(freq)

    slice.sort_by(entries, bottom)

    result := 1
    for i:=0; i<3; i += 1 {
        result *= entries[i].key
    }

    fmt.println("Part 2 result: ", result)
}

main :: proc() {
    if len(os.args) > 1 {
        // Slice containing all user arguments
        filename := os.args[1]

        start1 := time.tick_now()
        solve1(filename)
        elapsed1 := time.tick_since(start1)
        fmt.printf("Part 1 took: %.3f ms\n", time.duration_milliseconds(elapsed1))

		start2 := time.tick_now()
        solve2(filename)
        elapsed2 := time.tick_since(start2)
        fmt.printf("Part 2 took: %.3f ms\n", time.duration_milliseconds(elapsed2))
    } else {
        panic("Input expected")
    }
}