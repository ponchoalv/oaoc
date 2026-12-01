.PHONY: all clean run new

# CFLAGS := -Wall -Werror -std=c23 -g -nostdinc -nostdlib -ffreestanding
# SOURCES := src/main.kt
#LIBS := packages/kotlinizer/kotlinizer.kt packages/aoc/aoc.kt packages/greeter/greeter.kt
# LIBS := packages/aoc/aoc.kt

SESSION?=123
YEAR?=2026
DAY?=1
DIRECTORY?=src/${YEAR}/${DAY}/
CURRENT_FILE?=${DIRECTORY}main.odin

all: run

download_input:
	@if [ ! -f "src/${YEAR}/${DAY}/input.txt" ]; then \
		mkdir -p "src/${YEAR}/${DAY}"; \
		curl -s -b "session=${SESSION}" "https://adventofcode.com/${YEAR}/day/${DAY}/input" > "src/${YEAR}/${DAY}/input.txt"; \
	fi

new: download_input
	@mkdir -p ${DIRECTORY}
	@if [ ! -f "${DIRECTORY}main.odin" ]; then \
		cp "template/main.odin" "${DIRECTORY}"; \
		echo "Created ${DIRECTORY}main.odin from template."; \
		touch ${DIRECTORY}input_example.txt; \
	else \
		echo "${DIRECTORY}main.odin already exists, skipping copy."; \
	fi

clean:
	rm -rf build

# build/aoc.klib: $(LIBS)
# 	@mkdir -p $(@D)
# 	kotlinc-native -opt $(LIBS) -p library -o $(basename $@)

build/aoc_${YEAR}_${DAY}: $(CURRENT_FILE)
	@mkdir -p $(@D)
	odin build $(CURRENT_FILE) -o:speed -file -out:$(basename $@)

build: build/aoc_${YEAR}_${DAY}

run/example: build/aoc_${YEAR}_${DAY}
	./$< src/${YEAR}/${DAY}/input_example.txt

run: build/aoc_${YEAR}_${DAY}
	./$< src/${YEAR}/${DAY}/input.txt
