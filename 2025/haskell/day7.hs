import Data.Char (digitToInt)

parse :: String -> Int
parse = read
 
byteAt :: [String] -> (Int, Int) -> Char
byteAt grid (r,c) 
    | r < 0 || c < 0 || r >= length grid || c >= length (grid !! r) = 'X'
    | otherwise = (grid !! r) !! c

score :: [String] -> Int -> Int
score grid r = sum $ [1 | c <- validBeamsIndex, byteAt grid (r+1,c) == '^']
    where validBeamsIndex =
            [c | (c, ch) <- zip [0..] (grid !! r), ch == '|']

moveDown :: [String] -> Int -> [String]
moveDown grid r0 =
    [[if (r,c) `elem` nextValidBeamsIndex then '|' else ch
    | (c, ch) <- zip [0..] (grid !! r)]
    | (r, row) <- zip [0..] grid ]
    where 
        validBeamsIndex = [c | (c, ch) <- zip [0..] (grid !! r0), ch == '|' || ch == 'S']
        nextValidBeamsIndex = 
                            [
                            (r0 +1, c')
                            | c <- validBeamsIndex
                            , c' <- if byteAt grid (r0+1, c) == '^' then [c+1, c-1] else [c]
                            ]

splitSum :: [String] -> Int -> Int
splitSum grid k 
    | k >= length grid - 1 = 0
splitSum grid k = score grid k + splitSum (moveDown grid k) (k+1)

nextCounts :: [String] -> Int -> [Int] -> [Int]
nextCounts grid r counts =
    [ sum   [n
            | (c, n) <- zip [0..] counts
            , c' <- landings c
            , c' == dest]
    | dest <- [0.. length counts - 1]]
    where 
        landings c 
            | byteAt grid (r+1, c) == '^' = filter inRange [c-1, c+1]
            | otherwise = [c]
        inRange c = c >=0 && c < length counts

timelines :: [String] -> Int -> [Int] -> Int
timelines grid k counts 
    | k >= length grid - 1 = sum counts
    | otherwise = timelines grid (k+1) (nextCounts grid k counts)

main :: IO ()
main = do
    input <- readFile "inputs/d7p1.txt"
    let banks =  lines  input
    print $ timelines banks 0 ([if c == 'S' then 1 else 0 | c <- head banks])
    -- print banks
    -- print $ splitSum banks 0
    

