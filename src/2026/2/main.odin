package main

import "core:fmt"
import "core:os"
import "core:time"
import "core:strings"
import "core:unicode/utf8"

pre_calculate_distances :: proc(distances: ^map[[2]byte]int)  #no_bounds_check {
    colors := "roygbv"
    for i := 0; i < 6; i += 1 {
        for j := 0; j < 6; j += 1 {
            distance := 6
            from_pos := strings.index_byte(colors, colors[i])
            to_pos := strings.index_byte(colors, colors[j])

            if to_pos > from_pos {
                distance = to_pos - from_pos
            } else if to_pos < from_pos {
                distance += (to_pos - from_pos)
            }
            distances[[2]byte{colors[i], colors[j]}] = distance
        }
    }
}

solve1 :: proc (filename: string) {
	data, err := os.read_entire_file(filename, context.temp_allocator)
	if err != nil {
		panic("cannot read file")
	}
    result := 0
    distances := make(map[[2]byte]int)
    pre_calculate_distances(&distances)
    current := u8('r')

    for c in data {
        result += distances[[2]byte{current, c}]
        current = c
    }

	fmt.println("Part 1 result: ", result)
}

sort_program :: proc(bytes: []u8, distances: map[[2]byte]int) {
    n := len(bytes)
    if n < 2 {
        return
    }

    p := bytes[n/2]
    i, j := 0, n-1

    loop: for {
        for distances[[2]byte{'r', bytes[i]}] > distances[[2]byte{'r', p}] {
            i += 1
        }
        for distances[[2]byte{'r', p}] > distances[[2]byte{'r', bytes[j]}] {
            j -= 1
        }

        if i >= j {
            break loop
        }

        bytes[i], bytes[j] = bytes[j], bytes[i]
        i += 1
        j -= 1
    }

    sort_program(bytes[0:i], distances)
    sort_program(bytes[i:n], distances)
}



solve2 :: proc (filename: string) {
	data, err := os.read_entire_file(filename, context.temp_allocator)
    if err != nil {
        panic("cannot read file")
    }
    result := 0
    distances := make(map[[2]byte]int)
    pre_calculate_distances(&distances)

    current := u8('r')
    
    sort_program(data, distances)
    
    for c in data {
        result += distances[[2]byte{current, c}]
        current = c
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