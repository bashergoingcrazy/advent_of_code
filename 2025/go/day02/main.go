package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

type idRange struct {
	lo, hi int
}

// parse turns "11-22,95-115" into [{11 22} {95 115}].
func parse(data string) []idRange {
	var ranges []idRange
	for _, part := range strings.Split(strings.TrimSpace(data), ",") {
		loStr, hiStr, ok := strings.Cut(part, "-")
		if !ok {
			panic("bad range: " + part)
		}
		lo, err := strconv.Atoi(loStr)
		if err != nil {
			panic(err)
		}
		hi, err := strconv.Atoi(hiStr)
		if err != nil {
			panic(err)
		}
		ranges = append(ranges, idRange{lo, hi})
	}
	return ranges
}

// isDoubled reports whether s is some digits repeated exactly twice, e.g. "6464".
func isDoubled(s string) bool {
	half := len(s) / 2
	return len(s)%2 == 0 && s[:half] == s[half:]
}

// isRepeated reports whether s is some digits repeated at least twice, e.g. "121212".
// A repeated string appears inside itself doubled, once the first and last
// characters are removed.
func isRepeated(s string) bool {
	doubled := s + s
	return strings.Contains(doubled[1:len(doubled)-1], s)
}

// invalidSum adds up every ID in the ranges that isInvalid reports as invalid.
func invalidSum(ranges []idRange, isInvalid func(string) bool) int {
	sum := 0
	for _, r := range ranges {
		for id := r.lo; id <= r.hi; id++ {
			if isInvalid(strconv.Itoa(id)) {
				sum += id
			}
		}
	}
	return sum
}

func main() {
	data, err := os.ReadFile("inputs/d2p1.txt")
	if err != nil {
		panic(err)
	}

	ranges := parse(string(data))
	fmt.Println("Part 1:", invalidSum(ranges, isDoubled))
	fmt.Println("Part 2:", invalidSum(ranges, isRepeated))
}
