package main

import "core:fmt"
import "core:os"
import "core:time"
import "core:strings"
import ba "core:container/bit_array"

Grid :: struct {
    data: [dynamic]u8,
    width: int,
    height: int,
}

Grid_Bit_Array :: struct {
    data: ^ba.Bit_Array,
    width: int,
    height: int,
}

get_squares_count :: proc(grid: ^Grid, x: int, y:int) -> int #no_bounds_check {
    sqcnt := 0
    for i := 1; i <= min(grid.width - x, grid.height - y); i += 1 {
        tl := grid.data[y * grid.width + x] == '#'
        tr := grid.data[y * grid.width + x + i] == '#'
        bl := grid.data[(y + i) * grid.width + x] == '#'
        br := grid.data[(y + i)* grid.width + x + i] == '#'

        if tl && tr && bl && br {
            sqcnt += 1
        }
    }
    return sqcnt;
}

get_squares_count_rotated :: proc(grid: ^Grid, x: int, y:int) -> int #no_bounds_check {
    sqcnt := 0
    tl := grid.data[y * grid.width + x] == '#'
    for dy := 0; y + dy < grid.height; dy += 1 {
        for dx := 1; x + dx < grid.width; dx += 1 {

            tr := grid.data[(y + dy) * grid.width + x + dx] == '#'
            
            if x - dy < 0 { continue }
            bl := grid.data[(y + dx) * grid.width + (x - dy)] == '#'
            
            if x + dx - dy < 0 { continue }
            if y + dy + dx > grid.height { break }
            br := grid.data[(y + dy + dx) * grid.width + x + dx - dy] == '#'

            if tl && tr && bl && br {
                sqcnt += 1
            }
        }
    }
    return sqcnt;
}

get_squares_count_ba :: proc(grid: ^Grid_Bit_Array, x: int, y:int) -> int #no_bounds_check {
    sqcnt := 0
    for i := 1; i <= min(grid.width - x, grid.height - y); i += 1 {
        tl := ba.unsafe_get(grid.data, y * grid.width + x)
        tr := ba.unsafe_get(grid.data, y * grid.width + x + i)
        bl := ba.unsafe_get(grid.data, (y + i) * grid.width + x)
        br := ba.unsafe_get(grid.data, (y + i) * grid.width + x + i)

        if tl && tr && bl && br {
            sqcnt += 1
        }
    }
    return sqcnt;
}

get_squares_count_rotated_ba :: proc(grid: ^Grid_Bit_Array, x: int, y:int) -> int #no_bounds_check {
    sqcnt := 0
    tl := ba.unsafe_get(grid.data, y * grid.width + x)

    for dy := 0; y + dy < grid.height; dy += 1 {
        for dx := 1; x + dx < grid.width; dx += 1 {

            tr := ba.unsafe_get(grid.data, (y + dy) * grid.width + x + dx)
            
            if x - dy < 0 { continue }
            bl := ba.unsafe_get(grid.data, (y + dx) * grid.width + (x - dy))
            
            if x + dx - dy < 0 { continue }
            if y + dy + dx > grid.height { break }
            br := ba.unsafe_get(grid.data, (y + dy + dx) * grid.width + x + dx - dy)

            if tl && tr && bl && br {
                sqcnt += 1
            }
        }
    }
    return sqcnt;
}

solve :: proc (filename: string) #no_bounds_check {
	data, err := os.read_entire_file(filename, context.temp_allocator)
	if err != nil {
		panic("cannot read file")
	}

	it := string(data)
    grid := Grid{}
    for line in strings.split_lines_iterator(&it) {
        append_elems(&grid.data, ..transmute([]u8)line)
        grid.height += 1
        if grid.width == 0 {
            grid.width = len(line)
        }
    }

    result_part1 := 0
    result_part2 := 0
    for y := 0; y < grid.height; y += 1 {
        for x := 0; x < grid.width; x += 1 {
            if grid.data[y * grid.width + x] == '#' {
                result_part1 += get_squares_count(&grid, x, y)
                result_part2 += get_squares_count_rotated(&grid, x, y)
            }
        }
    }
    // fmt.printf("width %d, height %d\n", grid.width, grid.height)
    // fmt.println(string(grid.data[:]))
	fmt.println("Part 1 result_part1: ", result_part1)
    fmt.println("Part 2 result_part2: ", result_part2)
}

solve_with_bit_arrays :: proc (filename: string) #no_bounds_check {
    data, err := os.read_entire_file(filename, context.temp_allocator)
    if err != nil {
        panic("cannot read file")
    }

    it := string(data)
    grid_bit_array := Grid_Bit_Array{}
    grid_bit_array.data = ba.create(141*141)
    for line in strings.split_lines_iterator(&it) {
        if grid_bit_array.width == 0 {
            grid_bit_array.width = len(line)
        }

        for cell, i in line {
            if cell == '#' {
                ba.unsafe_set(grid_bit_array.data, (grid_bit_array.height * grid_bit_array.width + i))
            }
        }    

        grid_bit_array.height += 1
        
    }

    result_part1 := 0
    result_part2 := 0

    for y := 0; y < grid_bit_array.height; y += 1 {
        for x := 0; x < grid_bit_array.width; x += 1 {
            if ba.unsafe_get(grid_bit_array.data, y * grid_bit_array.width + x) {
                result_part1 += get_squares_count_ba(&grid_bit_array, x, y)
                result_part2 += get_squares_count_rotated_ba(&grid_bit_array, x, y)
            }
        }
    }
    // fmt.printf("width %d, height %d\n", grid.width, grid.height)
    // fmt.println(string(grid.data[:]))
    fmt.println("Part 1 result_part1: ", result_part1)
    fmt.println("Part 2 result_part2: ", result_part2)
}

main :: proc() {
    if len(os.args) > 1 {
        // Slice containing all user arguments
        filename := os.args[1]

        start1 := time.tick_now()
        // solve(filename)
        solve_with_bit_arrays(filename)
        elapsed1 := time.tick_since(start1)
        fmt.printf("Solution took: %.3f ms\n", time.duration_milliseconds(elapsed1))
    } else {
        panic("Input expected")
    }
}