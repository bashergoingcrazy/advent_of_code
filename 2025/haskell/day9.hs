import Data.Char (digitToInt)
import Data.List (sort)

parse :: String -> Int
parse = read

parseCoord :: String -> (Int, Int) 
parseCoord s = (parse x , parse (tail y))
    where 
        (x, y) = break (== ',') s

absSub :: Int -> Int -> Int
absSub x y 
    | x >= y = x - y
    | otherwise = y - x

rectangleArea :: (Int, Int) -> (Int, Int) -> Int
rectangleArea (x1, y1) (x2, y2) = (1 + absSub x1 x2) * (1 + absSub y1 y2)

allRectangleAreas :: [(Int, Int)] -> [Int]
allRectangleAreas coords = 
    [ rectangleArea  (coords !!i) (coords !! j) 
    | i <- [0 .. n-1]
    , j <- [i+1 .. n-1]]
    where 
        n = length coords

-- =====================================

edges :: [(Int, Int)] -> [((Int, Int), (Int, Int))]
edges ps = zip ps (tail ps ++ [head ps])

cuts :: ((Int, Int), (Int, Int)) -> (Int, Int, Int, Int) -> Bool
cuts ((x1, y1), (x2, y2)) (rx1, ry1, rx2, ry2)
    | y1 == y2 = ry1 < y1 && y1 < ry2 && overlaps x1 x2 rx1 rx2 
    | otherwise = rx1 < x1 && x1 < rx2 && overlaps y1 y2 ry1 ry2
    where
        overlaps a b lo hi = max (min a b) lo < min (max a b) hi

inside :: (Int, Int) -> [((Int, Int), (Int, Int))] -> Bool
inside (px, py) es = odd $ length
    [
    () 
    | ((x1, y1), (x2, y2)) <- es
    , x1 == x2
    , x1 > px
    , min y1 y2 <= py 
    , py < max y1 y2
    ]


onFence :: (Int, Int) -> [((Int, Int), (Int, Int))] -> Bool
onFence (px, py) es = any covers es
  where
    covers ((x1, y1), (x2, y2))
        | y1 == y2  = py == y1 && between px x1 x2
        | otherwise = px == x1 && between py y1 y2
    between v a b = min a b <= v && v <= max a b


allowed :: [((Int, Int), (Int, Int))] -> (Int, Int) -> (Int, Int) -> Bool
allowed es (x1, y1) (x2, y2) =
    not (any (`cuts` box) es) && (onFence mid es || inside mid es)
  where
    box = (min x1 x2, min y1 y2, max x1 x2, max y1 y2)
    mid = ((x1 + x2) `div` 2, (y1 + y2) `div` 2)

main :: IO ()
main = do
    input <- readFile "inputs/d9p1.txt"
    let coords = map parseCoord $ lines input
    -- print $ maximum $ allRectangleAreas coords
    let fences = edges coords
    print $ maximum 
        [rectangleArea (coords !!i) (coords !! j)
        | i <- [0 .. length coords - 1]
        , j <- [i + 1 .. length coords - 1]
        , allowed fences (coords !! i) (coords !! j)]


