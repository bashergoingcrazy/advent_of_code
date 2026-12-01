import Control.Monad (when)
import Data.Char (digitToInt)
import Data.IORef (IORef, newIORef, modifyIORef', readIORef)
import qualified Data.Map.Strict as Map
import System.IO (hFlush, stdout)

parse :: String -> Int
parse = read


breakWithWhite :: String -> [String]
breakWithWhite s 
    | null y = [x]
    | otherwise = x : breakWithWhite (tail y)
    where 
        (x, y) = break (== ' ') s

parseCommaList :: String -> [Int]
parseCommaList s 
    | null y = [parse x]
    | otherwise = parse x : parseCommaList (tail y)
    where
        (x, y) = break (== ',') s

parseInput :: [String] -> (String, [[Int]], String)
parseInput input = (tail $ init $ head input, switches, last input) 
    where switches = map (parseCommaList.init.tail) (tail $ init input)

press :: String -> [Int] -> String
press lights button = 
    [if i `elem` button then toggle c else c
    | (i, c) <- zip [0..] lights]
    where 
        toggle c
            | c == '.' = '#' 
            | c == '#' = '.'

search :: String -> String -> [[Int]] -> Int
search goal lights []
    | goal == lights = 0
    | otherwise = 10 ^ 9
search goal lights (button: rest) 
    | goal == lights = 0
    | otherwise = min take skip
    where 
        skip = search goal lights rest 
        take = 1 + search goal (press lights button) rest

fewestPresses :: (String, [[Int]], String) -> Int
fewestPresses (goal, buttons, _) = search goal (replicate (length goal) '.')
                                            buttons 

-- Subtract 1 from every counter this button names.
apply :: [Int] -> [Int] -> [Int]
apply button owed =
    [ if i `elem` button then c - 1 else c
    | (i, c) <- zip [0..] owed
    ]

-- Owed counters, with every button still available at every press.
-- The map remembers the cheapest remaining presses from an owed list.
searchJolt :: [[Int]] -> [Int] -> Map.Map [Int] Int -> IORef Int -> IO (Int, Map.Map [Int] Int)
searchJolt buttons owed memo tick
    | all (== 0) owed = pure (0, memo)
    | any (< 0) owed  = pure (10 ^ 9, memo)
    | otherwise =
        case Map.lookup owed memo of
            Just n  -> pure (n, memo)
            Nothing -> do
                modifyIORef' tick (+ 1)
                seen <- readIORef tick
                when (seen `mod` 20000 == 0) $ do
                    putStrLn $ "  explored " ++ show seen ++ " new owed lists, currently " ++ show owed
                    hFlush stdout
                (n, memo') <- best buttons (10 ^ 9) memo
                pure (n, Map.insert owed n memo')
  where
    best [] n memo = pure (n, memo)
    best (button : rest) n memo = do
        (cost, memo') <- searchJolt buttons (apply button owed) memo tick
        best rest (min n (1 + cost)) memo'

fewestJolt :: (String, [[Int]], String) -> IO Int
fewestJolt (_, buttons, jolts) = do
    tick <- newIORef (0 :: Int)
    (n, _) <- searchJolt buttons (parseCommaList (init (tail jolts))) Map.empty tick
    pure n

main :: IO ()
main = do
    input <- readFile "inputs/d10p1.txt"
    let banks = map breakWithWhite $ lines input
    print $ sum $ map (fewestPresses.parseInput) banks
    scores <- mapM runMachine (zip [0..] banks)
    print $ sum scores
  where
    runMachine (i, bank) = do
        putStrLn $ "machine " ++ show i
        hFlush stdout
        n <- fewestJolt (parseInput bank)
        putStrLn $ "machine " ++ show i ++ " -> " ++ show n
        hFlush stdout
        pure n


 


