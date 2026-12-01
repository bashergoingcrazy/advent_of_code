-- This isxthe code to solve advent of code day 1 in haskell

parse :: String -> Int
parse = read

-- 50   ["L68", "L30", "R49"]
movement :: Int -> String -> Int 
movement x (p:ps)
    | p == 'L' = (x - parse ps) `mod` 100 
    | otherwise = (x + parse ps) `mod` 100

moveWithTick :: (Int, Int) -> String -> (Int, Int)
moveWithTick (x, _) (p:ps) 
    | p == 'L' = (left `mod` 100, leftZeros)
    | otherwise = (right `mod` 100, right `div` 100)
    where left = x - parse ps
          right = x + parse ps
          leftZeros 
            | left > 0 = 0
            | left == 0 = 1
            | left < 0 && x == 0 =  abs left `div` 100
            | otherwise = 1 + abs left `div` 100


main :: IO () 
main = do
    input <- readFile "inputs/d1p1.txt"
    print $ length $ filter (== 0) $ scanl movement 50 $ lines input
    print $ sum $ map snd $ scanl moveWithTick (50,0) $ lines input 
