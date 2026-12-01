package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

type rotation struct {
	dir  byte
	dist int
}

func parse(data string) []rotation {
	var rotations []rotation
	for _, line := range strings.Fields(data) {
		dist, err := strconv.Atoi(line[1:])
		if err != nil {
			panic(err)
		}
		rotations = append(rotations, rotation{line[0], dist})
	}
	return rotations
}

func part1(rotations []rotation) int {
	pos, count := 50, 0
	for _, r := range rotations {
		if r.dir == 'L' {
			pos = (pos - r.dist) % 100
		} else {
			pos = (pos + r.dist) % 100
		}
		if pos == 0 {
			count++
		}
	}
	return count
}

func part2(rotations []rotation) int {
	// TODO: same loop shape, with your zero-counting rules
	pos, count := 50, 0
	for _, r := range rotations {
		if r.dir == 'R' {
			pos = (pos + r.dist)
			count += pos / 100
			pos %= 100
		} else {
			if pos == 0 {
				count--
			}
			pos = (pos - r.dist)
			if pos > 0 {
				pos %= 100
				continue
			} else if pos == 0 {
				count ++
			} else {
				count += ((-1*pos)/100) + 1
			}
			pos = (pos%100 + 100) % 100
		}
	}
	return count
}

func main() {
	data, err := os.ReadFile("inputs/d1p1.txt")
	if err != nil {
		panic(err)
	}

	rotations := parse(string(data))
	fmt.Println("Part 1:", part1(rotations))
	fmt.Println("Part 2:", part2(rotations))
}
