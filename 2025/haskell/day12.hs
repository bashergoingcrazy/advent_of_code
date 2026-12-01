import Data.Char (digitToInt)
import Data.List (nub, sort)
import qualified Data.Set as Set

parse :: String -> Int
parse = read

type Cell = (Int, Int)
type Shape = [Cell] 

toCell :: [String] -> Shape
toCell s = 
    [(x, y) 
    | (x, row) <- zip [0..] s
    , (y, ch) <- zip [0..] row
    , ch == '#']

showShape :: Shape -> [String]
showShape cs =
    [  [if (x, y) `elem` cs then '#' else '.'
    | y <- [0..w]]
    | x <- [0..h]]
    where
        w = maximum (map fst cs)
        h = maximum (map snd cs)

parseNulls :: [String] -> [[String]]
parseNulls ls 
    | null y = [x]
    | otherwise = x : parseNulls (tail y)
    where 
        (x, y) = break null ls

parseSpace :: String -> [String]
parseSpace ls 
    | null y = [x]
    | otherwise = x : parseSpace (tail y)
    where 
        (x, y) = break (==' ') ls


flipY :: Shape -> Shape
flipY sh = [(x, fl y) | (x, y) <- sh ] 
    where 
        fl 0 = 2
        fl 2 = 0
        fl 1 = 1

transpose :: Shape -> Shape 
transpose sh = [ (y, x) | (x, y) <- sh]

rotate :: Shape -> Shape 
rotate = flipY. transpose

sortShape :: Shape -> Shape
sortShape = sort 

allRotations :: Shape -> [Shape]
allRotations sh = [sh, r sh, (r.r) sh, (r.r.r) sh]
    where 
        r = rotate

allOrients :: Shape -> [Shape]
allOrients sh = nub $ map sortShape combos
    where
        ar = allRotations sh
        af = map flipY ar
        combos = ar ++ af

data Grid = Grid 
    { width :: Int
    , height:: Int
    , taken :: Set.Set Cell}  

emptyGrid :: Int -> Int -> Grid
emptyGrid x y = Grid x y Set.empty

shift :: Cell -> Shape -> Shape
shift (dx, dy) sh = [(x+dx, y+dy) | (x,y) <- sh]

fits :: Grid -> Shape -> Bool
fits (Grid w h taken) shape = 
    all inside shape && all (`Set.notMember` taken) shape
    where 
        inside (x, y) = x >= 0 && x < w && y >= 0 && y < h 

place :: Grid -> Shape -> Grid 
place (Grid w h taken) shape = 
    Grid w h (Set.union taken (Set.fromList shape))

data Query = Query 
    { size :: (Int, Int),
      places :: [Int]}

parseQueries :: [String] -> [Query]
parseQueries line = [Query x y | (x,y) <- zip ls q ] 
    where 
        q = map (map parse. tail.parseSpace) line
        ls = map ((\(x, y) -> (parse x, parse (tail y))).break (=='x').init.head. parseSpace) line

cells :: Shape -> Int
cells = length

canFit :: [[Shape]] -> (Int, Int) -> [Int] -> Bool
canFit shapes (w, h) counts = need <= w * h
    where
        need = sum [ n * cells (head orients)
                   | (n, orients) <- zip counts shapes ]

main :: IO ()
main = do
    input <- readFile "inputs/d12p1.txt"
    let ci = parseNulls $ lines input
    let gifts = map (allOrients.toCell.tail) $ init ci 
    let q = parseQueries $ last ci
    let ok (Query size ps) = canFit gifts size ps
    print $ length $ filter ok q
    


