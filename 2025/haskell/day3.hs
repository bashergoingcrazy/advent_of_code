import Data.Char (digitToInt)

parse :: String -> Int
parse = read

-- [3,2,3,2,2,2,1,5,4,6,3,1,5,1,3,3] 65
maxJoltFromBank :: Int -> String -> String
maxJoltFromBank 1 s = [maximum s]
maxJoltFromBank k s = max1 : maxJoltFromBank (k-1) rest
    where 
        max1 = maximum $ take (length s - (k-1)) s
        rest = drop 1 $ dropWhile (/= max1) s


main :: IO ()
main = do
    input <- readFile "inputs/d3p1.txt"
    let banks = lines input
    
    print $ sum $ map (parse.maxJoltFromBank 2) banks 
    print $ sum $ map (parse.maxJoltFromBank 12) banks 
    -- print sum $ map maxJoltFromBank banks

