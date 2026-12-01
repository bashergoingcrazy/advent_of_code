import Data.Char (digitToInt)
import qualified Data.Map.Strict as Map
import Data.Maybe (fromMaybe)

parse :: String -> Int
parse = read

breakWithSpace :: String -> [String]
breakWithSpace s
    | null y = [x]
    | otherwise = x : breakWithSpace (tail y)
    where 
        (x, y) = break (== ' ') s

parseInput :: String -> (String, [String])
parseInput s = (x, breakWithSpace ((tail.tail) y))
    where (x, y) = break (== ':') s

solve :: String -> Map.Map String [String] -> Int
solve key graph 
    | key == "out" = 1
    | otherwise = sum [solve edge graph | edge <- edges]
    where 
        edges = fromMaybe [] (Map.lookup key graph)

solve2 :: String -> Map.Map String [String] -> Bool -> Bool
    -> Map.Map (String, Bool, Bool) Int -> (Int, Map.Map (String, Bool, Bool) Int)
solve2 "out" _ seenDac seenFft memo = (if seenDac && seenFft then 1 else 0, memo)
solve2 key graph seenDac seenFft memo = 
    case Map.lookup (key, seenDac', seenFft') memo of 
        Just n -> (n, memo)
        Nothing ->
                let (n, memo') = addEdges edges 0 memo
                in (n, Map.insert (key, seenDac', seenFft') n memo')
    where 
        seenDac' = seenDac || key == "dac"
        seenFft' = seenFft || key == "fft"
        edges = fromMaybe [] (Map.lookup key graph)
        addEdges [] acc m = (acc, m)
        addEdges (edge: rest) acc m =
            let (c, m') = solve2 edge graph seenDac' seenFft' m
            in addEdges rest (acc + c) m'

main :: IO ()
main = do
    input <- readFile "inputs/d11p1.txt"
    let banks = lines input
    let graph = Map.fromList $ map parseInput banks
    print $ solve2 "svr" graph False False Map.empty 
    
