package main

import "core:fmt"
import "core:os"
import "core:time"
import "core:strings"
import "core:unicode/utf8"

pre_calculate_distances :: proc(distances: ^map[[2]rune]int)  #no_bounds_check {
    colors := "roygbv"
    runes := utf8.string_to_runes(colors)

    distance := 6
    for i := 0; i < 6; i += 1 {
        for j := 0; j < 6; j += 1 {
            from_pos := strings.index_rune(colors, runes[i])
            to_pos := strings.index_rune(colors, runes[j])

            if from_pos == to_pos {
                distance = 6    
            } else if to_pos > from_pos {
                distance = to_pos - from_pos
            } else {
                distance = 6 + (to_pos - from_pos)
            }
            key := [2]rune{runes[i], runes[j]}
            distances[key] = distance
        }
    }
    // strings.index_rune
}

solve1 :: proc (filename: string) {
	data, err := os.read_entire_file(filename, context.temp_allocator)
	if err != nil {
		panic("cannot read file")
	}
    result := 0
    distances := make(map[[2]rune]int)
    pre_calculate_distances(&distances)

	input := string(data)
    current := 'r'

    for c in input {
        key := [2]rune{current, c}
        result += distances[key]
        current = c
    }

	fmt.println("Part 1 result: ", result)
}

sort_program :: proc(bytes: []u8, distances: map[[2]rune]int) {
    n := len(bytes)
    if n < 2 {
        return
    }

    p := bytes[n/2]
    i, j := 0, n-1

    loop: for {
        // Actualiza las claves dentro de los bucles internos para que avancen i y j
        for distances[[2]rune{'r', rune(bytes[i])}] > distances[[2]rune{'r', rune(p)}] {
            i += 1
        }
        for distances[[2]rune{'r', rune(p)}] > distances[[2]rune{'r', rune(bytes[j])}] {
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
    distances := make(map[[2]rune]int)
    pre_calculate_distances(&distances)

    input := string(data)
    current := 'r'
    
    bytes := transmute([]u8)input
    sort_program(bytes, distances)
    
    for c in bytes {
        key := [2]rune{current, rune(c)}
        result += distances[key]
        current = rune(c)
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