package main

import "core:fmt"
import "core:os"
import "core:time"
import "core:strings"

get_min_instruction_length :: proc(barcode:[]u8) -> (min_instruction_length:int) #no_bounds_check {
    matched := true
    barcodeLen := len(barcode)
    // fmt.println(barcodeLen)
    expectedCharForCol := u8('?')

    for min_instruction_length = 1; min_instruction_length <= barcodeLen; min_instruction_length += 1 {
        matched = true
        expectedCharForCol = '?'
        colEvaluation: for col := 0; col < min_instruction_length; col += 1 {
            expectedCharForCol = '?'
            for i := col; i < barcodeLen; i += min_instruction_length {
                if barcode[i] != '?' {
                    if expectedCharForCol == '?' {
                        expectedCharForCol = barcode[i]
                    } else if expectedCharForCol != barcode[i] {
                        matched = false
                        break colEvaluation
                    }
                }
            }
        }
        if matched {return}
    }
    min_instruction_length = -1
    return
}

solve1 :: proc (filename: string) #no_bounds_check {
	data, err := os.read_entire_file(filename, context.temp_allocator)
	if err != nil {
		panic("cannot read file")
	}

    result := 0

    buf := make([dynamic]u8)
    buff2 := make([dynamic]u8)

    for c in data {
        if c != u8('\n') {
            append(&buf, c) // line without new-line char
            append(&buff2, c) // whole barcode for part 2 withouth the new lines
        } else {
            result += get_min_instruction_length(buf[:])
            clear(&buf)
        }
    }

    result2 := get_min_instruction_length(buff2[:])

	fmt.println("Part 1 result: ", result)
    fmt.println("Part 2 result: ", result2)

}

main :: proc() {
    if len(os.args) > 1 {
        // Slice containing all user arguments
        filename := os.args[1]

        start1 := time.tick_now()
        solve1(filename)
        elapsed1 := time.tick_since(start1)
        fmt.printf("Part 1 and 2 took: %.3f ms\n", time.duration_milliseconds(elapsed1))
    } else {
        panic("Input expected")
    }
}