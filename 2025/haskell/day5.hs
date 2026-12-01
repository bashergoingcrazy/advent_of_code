import Data.Char (digitToInt)
import Data.List (sort)

-- Splits a string on a character, like `lines` does for '\n'.
splitOn :: Char -> String -> [String]
splitOn c s = case break (== c) s of
    (chunk, [])     -> [chunk]
    (chunk, _:rest) -> chunk : splitOn c rest


parse :: String -> Int
parse = read

goFresh :: (Int, Int) -> [(Int, Int)] -> Int
goFresh (lo, hi) [] = hi - lo + 1
goFresh (lo, hi) ((lo1, hi1):rest)
    | lo1 <= hi = goFresh (lo, max hi hi1) rest
    | otherwise = hi - lo + 1 + goFresh (lo1, hi1) rest


main :: IO ()
main = do 
    input <- readFile "inputs/d5p1.txt"
    let (db, _:rest) = break null (lines input)
    let ranges =  [ (parse lo, parse hi)
                | range <- db
                , let [lo, hi] = splitOn '-' range
                 ]
    let ans = length 
                [n
                | line <- rest
                ,let n = parse line
                , any (\(lo, hi) -> n >= lo && n <= hi) ranges
                ]

    let sranges = sort ranges
    
    print ans
    print $ goFresh (head sranges) (tail sranges)

