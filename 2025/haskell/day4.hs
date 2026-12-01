
parse :: String -> Int
parse = read

hasRolls :: [String] -> (Int, Int) -> Bool
hasRolls grid (r, c)
    | r < 0 || c < 0 || r >= length grid || c >= length (grid !! r)  = False
    | (grid !! r) !! c == '@' = True
    | otherwise = False

rolls :: [String] -> [(Int, Int)]
rolls grid = 
    [(r, c) 
    | (r, row) <- zip [0..] grid
    , (c, cell) <- zip [0..] row
    , cell == '@'
    ]

forkAcces :: [String] -> Int 
forkAcces grid = sum $ map score fullMap
    where
        rollPos = rolls grid
        offsets = [(dr, dc) | dr <- [-1, 0, 1], dc <- [-1, 0, 1], (dr,dc) /= (0,0)]
        fullMap = [ [hasRolls grid (r+dr, c+dc) | (dr, dc) <- offsets]
                    | (r,c) <- rollPos
                  ]
        score xs 
            | length [b | b <- xs, b] < 4 = 1
            | otherwise = 0


toRemove :: [String] -> [(Int, Int)]
toRemove grid =
    [ pos
    | (pos, neighbors) <- zip rollPos fullMap
    , length [b | b <- neighbors, b] < 4]
    where 
        rollPos = rolls grid
        offsets = [(dr, dc) | dr <- [-1, 0, 1], dc <- [-1, 0, 1], (dr,dc) /= (0,0)]
        fullMap = [ [hasRolls grid (r+dr, c+dc) | (dr, dc) <- offsets]
                    | (r,c) <- rollPos
                  ]

toClear :: [String] -> [String]
toClear grid = 
    [   [ if (r,c) `elem` gone then '.' else ch
        | (c, ch) <- zip [0..] row]
    | (r, row) <- zip [0..] grid]
    where 
        gone = toRemove grid

total :: [String] -> Int
total grid 
    | n == 0 = 0
    | otherwise = n + total (toClear grid)
    where 
        n = length $ toRemove grid


main :: IO ()
main = do
    input <- readFile "inputs/d4p1.txt"
    let banks = lines input
    print $ forkAcces banks
    print $ total banks
    
    -- print sum $ map maxJoltFromBank banks
