import Data.Char (isDigit)
import Data.List (transpose)

parse :: String -> Int
parse = read

solve :: [String] -> Int
solve eq
    | last eq == "+" = sum $ map parse $ init eq
    | otherwise      = product $ map parse $ init eq

-- Every row must be the same length, or transpose drops the end of longer rows.
padTo :: Int -> String -> String
padTo n s = s ++ replicate (n - length s) ' '

columns :: [String] -> [String]
columns rows = transpose $ map (padTo width) rows
  where
    width = maximum $ map length rows

-- A column of only spaces ends one problem and starts the next.
groups :: [String] -> [[String]]
groups [] = []
groups cols = chunk : groups rest'
  where
    (chunk, rest) = break (all (== ' ')) cols
    rest' = dropWhile (all (== ' ')) rest

value :: [String] -> Integer
value problem
    | op == '+' = sum nums
    | otherwise = product nums
  where
    op = head $ filter (`elem` "+*") $ concat problem
    nums = [ read (filter isDigit col) | col <- problem ]

part2 :: [String] -> Integer
part2 rows = sum $ map value $ filter (not . null) $ groups $ columns rows

main :: IO ()
main = do
    input <- readFile "inputs/d6p1.txt"
    let rows = lines input
    -- print rows
    print $ sum $ map solve $ transpose $ map words rows
    print $ part2 rows
    


