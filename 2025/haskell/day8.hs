import Data.Char (digitToInt)
import Data.List (sort, group)

parse :: String -> Int
parse = read

parseVector :: String -> [Int]
parseVector s
    | null y = [parse x]
    | otherwise = parse x : parseVector (tail y)
    where 
        (x, y) = break (== ',') s

dist :: [Int] -> [Int] -> Int
dist [x,y,z] [x1, y1, z1] =  (x - x1)^2 + (y - y1)^2 + (z - z1)^2

distBoxes :: [[Int]] -> [(Int, Int, Int)]
distBoxes boxes = 
    [(dist (boxes !! i) (boxes !! j), i, j) 
    | i <- [0 .. n - 1]
    , j <- [i + 1 .. n - 1]]
    where n = length boxes

circuitJoin :: [(Int, Int, Int)] -> [Int] -> [Int]
circuitJoin distances circuit
    | null distances = circuit 
    | otherwise = circuitJoin (tail distances) nextCircuit  
    where 
        (distance, x, y) = head distances
        nextCircuit = 
                    [if c == circuit !! y then circuit !! x else c
                    | c <- circuit]

circuitFull :: [(Int, Int, Int)] -> [Int] -> (Int, Int)
circuitFull distances circuit 
    | length (group (sort nextCircuit)) == 1 = (x,y) 
    | otherwise = circuitFull (tail distances) nextCircuit
    where 
        (distance, x, y) = head distances 
        nextCircuit = if circuit !! x == circuit !! y then circuit else
                    [if c == circuit !! y then circuit !! x else c
                    | c <- circuit]

main :: IO ()
main = do
    input <- readFile "inputs/d8p1.txt"
    let boxes = map parseVector $ lines input
    -- let distances = take 1000 $ sort $ distBoxes $ map parseVector boxes
    -- let circuit = circuitJoin distances [0 .. length boxes - 1]
    -- print$  reverse $ sort $ map length $ group $ sort circuit 
    -- print $ product $ take 3 $ reverse $ sort $ map length $ group $ sort circuit 

    let distances = sort $ distBoxes boxes 
    let circuit = circuitFull distances [0 .. length boxes - 1]
    -- print distances
    print $ product $ map head [boxes !! fst circuit, boxes !! snd circuit]

    print circuit 

