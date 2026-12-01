import Data.List (isInfixOf)

-- Splits a string on a character, like `lines` does for '\n'.
splitOn :: Char -> String -> [String]
splitOn c s = case break (== c) s of
    (chunk, [])     -> [chunk]
    (chunk, _:rest) -> chunk : splitOn c rest

-- "11-22" -> (11, 22)
parseRange :: String -> (Int, Int)
parseRange s = case splitOn '-' s of
    [lo, hi] -> (read lo, read hi)
    _        -> error ("bad range: " ++ s)

-- Part 1: some digits repeated exactly twice, e.g. 6464.
isDoubled :: String -> Bool
isDoubled s = left == right
  where
    (left, right) = splitAt (length s `div` 2) s

-- Part 2: some digits repeated at least twice, e.g. 121212.
-- A repeated string appears inside itself doubled, once the first and last
-- characters are removed: "1212" is in "212121" (from "12121212").
isRepeated :: String -> Bool
isRepeated s = s `isInfixOf` init (tail (s ++ s))

-- Your original Part 2 check: build every repeat of a prefix and compare.
-- Gives the same answer as isRepeated.
isRepeatedByPatterns :: String -> Bool
isRepeatedByPatterns s = s `elem` map repeatPrefix lengths
  where
    l = length s
    lengths = filter (\k -> l `rem` k == 0) [1 .. l `div` 2]
    repeatPrefix k = concat (replicate (l `div` k) (take k s))

-- Sum of the IDs in a range that the given check marks as invalid.
invalidSum :: (String -> Bool) -> (Int, Int) -> Int
invalidSum isInvalid (lo, hi) = sum $ filter (isInvalid . show) [lo .. hi]

main :: IO ()
main = do
    input <- readFile "inputs/d2p1.txt"
    let ranges = map parseRange (splitOn ',' input)
    print $ sum $ map (invalidSum isDoubled) ranges
    print $ sum $ map (invalidSum isRepeated) ranges
