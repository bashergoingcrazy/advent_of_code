-- Day 10 part 2, solved as equations instead of searching owed lists.
--
-- Each button is a column of 0s and 1s. Pressing it x times adds x to every
-- counter it touches. That is A x = target, with x a whole number >= 0.
-- Row-reduce A. Pivot buttons are then forced. The other buttons are free,
-- and this input never has more than three of them. Try every legal count
-- for the free buttons. Keep a guess only when every forced count is a
-- whole number >= 0, and remember the smallest total.

import Control.Monad (when)
import Data.IORef (newIORef, readIORef, writeIORef)
import Data.List (findIndex)
import Data.Ratio (denominator, numerator)
import System.Environment (getArgs)
import System.IO (hFlush, stdout)

type Q = Rational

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

-- Buttons, then the {joltage} requirements. The light diagram is unused.
parseMachine :: [String] -> ([[Int]], [Int])
parseMachine tokens =
    ( map (parseCommaList . init . tail) (tail (init tokens))
    , parseCommaList (init (tail (last tokens)))
    )

-- One row per counter, one column per button, plus the requirement.
augmented :: [[Int]] -> [Int] -> [[Q]]
augmented buttons targets =
    [ [ if i `elem` button then 1 else 0 | button <- buttons ]
        ++ [fromIntegral t]
    | (i, t) <- zip [0 ..] targets
    ]

setAt :: Int -> a -> [a] -> [a]
setAt i v xs = take i xs ++ [v] ++ drop (i + 1) xs

swapAt :: Int -> Int -> [a] -> [a]
swapAt i j xs
    | i == j = xs
    | otherwise = setAt i (xs !! j) (setAt j (xs !! i) xs)

-- Forward elimination. Pivot columns come back in row order.
-- Rows under the pivots are zero when the requirements can be met.
echelon :: [[Q]] -> ([[Q]], [Int])
echelon mat0 = go 0 0 mat0 []
  where
    m = length mat0
    n = length (head mat0) - 1
    go r c mat ps
        | r >= m || c >= n = (mat, ps)
        | otherwise =
            case findPivot r c mat of
                Nothing -> go r (c + 1) mat ps
                Just k ->
                    let swapped = swapAt r k mat
                        scale = swapped !! r !! c
                        prow = map (/ scale) (swapped !! r)
                        normed = setAt r prow swapped
                    in go (r + 1) (c + 1) (clearBelow r c normed) (ps ++ [c])
    findPivot r c mat =
        fmap (+ r) $ findIndex (\row -> row !! c /= 0) (drop r mat)
    clearBelow r c mat =
        let prow = mat !! r
        in [ if i <= r || row !! c == 0
                then row
                else
                    let f = row !! c
                    in zipWith (\a b -> a - f * b) row prow
           | (i, row) <- zip [0 ..] mat
           ]

consistent :: [[Q]] -> Bool
consistent mat = all (\row -> last row == 0 || any (/= 0) (init row)) mat

-- A button adds 1, and nothing ever subtracts, so its count cannot exceed
-- the smallest requirement among the counters it touches.
buttonBound :: [Int] -> [Int] -> Int
buttonBound button targets = minimum [targets !! i | i <- button]

whole :: Q -> Maybe Int
whole q
    | denominator q == 1 && numerator q >= 0 = Just (fromIntegral (numerator q))
    | otherwise = Nothing

-- Free counts are already filled in. Walk the pivot rows from the bottom
-- so each forced count only depends on values already known.
pressTotal :: [[Q]] -> Int -> [Int] -> [Int] -> [Int] -> Maybe Int
pressTotal mat n pivotCols freeCols values =
    case mapM whole solved of
        Just ks -> Just (sum ks)
        Nothing -> Nothing
  where
    start = foldl (\xs (j, v) -> setAt j (fromIntegral v) xs) (replicate n 0) (zip freeCols values)
    solved = foldl place start (reverse (zip [0 ..] pivotCols))
    place xs (r, p) =
        let row = mat !! r
            known = sum [row !! j * xs !! j | j <- [p + 1 .. n - 1]]
        in setAt p (last row - known) xs

showBest :: Maybe Int -> String
showBest Nothing = "none"
showBest (Just n) = show n

-- Try every free combination. Heartbeat matches the owed-list run.
search :: [[Q]] -> [Int] -> [Int] -> [(Int, Int)] -> IO Int
search mat pivotCols freeCols bounds = do
    best <- newIORef Nothing
    tick <- newIORef (0 :: Int)
    go best tick [] bounds
    found <- readIORef best
    case found of
        Just n -> pure n
        Nothing -> pure (10 ^ 9)
  where
    n = length freeCols + length pivotCols
    go best tick values [] = do
        seen <- readIORef tick
        writeIORef tick (seen + 1)
        when ((seen + 1) `mod` 20000 == 0) $ do
            bestNow <- readIORef best
            putStrLn $ "  explored " ++ show (seen + 1) ++ " free assignments, currently " ++ show values ++ ", best " ++ showBest bestNow
            hFlush stdout
        case pressTotal mat n pivotCols freeCols values of
            Just c -> do
                old <- readIORef best
                let next = case old of
                        Nothing -> c
                        Just b -> min b c
                writeIORef best (Just next)
            Nothing -> pure ()
    go best tick values ((_, hi) : rest) =
        mapM_ (\v -> go best tick (values ++ [v]) rest) [0 .. hi]

solveMachine :: [[Int]] -> [Int] -> IO Int
solveMachine buttons targets = do
    let mat0 = augmented buttons targets
        (mat, pivotCols) = echelon mat0
        n = length buttons
        freeCols = [j | j <- [0 .. n - 1], j `notElem` pivotCols]
        bounds = [(j, buttonBound (buttons !! j) targets) | j <- freeCols]
    putStrLn $ "  " ++ show (length targets) ++ " counters, "
        ++ show n ++ " buttons, "
        ++ show (length freeCols) ++ " free " ++ show freeCols
    hFlush stdout
    if not (consistent mat)
        then pure (10 ^ 9)
        else search mat pivotCols freeCols bounds

main :: IO ()
main = do
    args <- getArgs
    let path = case args of
            (p : _) -> p
            [] -> "inputs/d10p1.txt"
    input <- readFile path
    let machines = map (parseMachine . breakWithWhite) (lines input)
    scores <- mapM run (zip [0 ..] machines)
    putStrLn $ "sum " ++ show (sum scores)
  where
    run (i, (buttons, targets)) = do
        putStrLn $ "machine " ++ show i
        hFlush stdout
        n <- solveMachine buttons targets
        putStrLn $ "machine " ++ show i ++ " -> " ++ show n
        hFlush stdout
        pure n
