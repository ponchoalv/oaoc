package main

import "core:fmt"
import "core:os"
import "core:time"
import "core:strings"

solve1 :: proc (filename: string) {
	data, err := os.read_entire_file(filename, context.temp_allocator)
	if err != nil {
		panic("cannot read file")
	}

	it := string(data)
    line_num := 1
    for line in strings.split_lines_iterator(&it) {
        line_num += 1
    }

	fmt.println("Part 1 result: ", line_num)
}


solve2 :: proc (filename: string) {
	data, err := os.read_entire_file(filename, context.temp_allocator)
	if err != nil {
		panic("cannot read file")
	}

	it := string(data)
    line_num := 1
    for line in strings.split_lines_iterator(&it) {
        line_num += 1
    }

	fmt.println("Part 2 result: ", line_num)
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