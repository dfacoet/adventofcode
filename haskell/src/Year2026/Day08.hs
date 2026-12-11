module Year2026.Day08 (part1, part2) where

import qualified Data.List.Split as Split

part1 :: String -> String
part1 s = show $ getPassword seed (startOne - 1) passLength
  where
    (seed, startOne, passLength) = parseInput s

part2 :: String -> String
part2 s = show $ getPassword seed (startOne - 1 + 100000000000000) passLength
  where
    (seed, startOne, passLength) = parseInput s

parseInput :: String -> (String, Int, Int)
parseInput s = case map (Split.splitOn " ") (lines s) of
  [["Seed:", seed], ["Password", "start:", a], ["Password", "length:", b]] -> (seed, read a, read b)
  _ -> error "Invalid input"


triangular :: Int -> Int
triangular n = n * (n + 1) `div` 2

iSqrt :: Int -> Int
iSqrt = floor . sqrt . fromIntegral

-- (n, d): x = T_n + d
roundToT :: Int -> (Int, Int)
roundToT x = let n = (iSqrt (1 + 8 * x) - 1) `div` 2 in (n, x - triangular n)

reduceIdx :: Int -> Int -> Int
reduceIdx l k
  | k < l = k
  | otherwise = let (n, d) = roundToT (k - l) in reduceIdx l (2 * n - d)

getPassword :: String -> Int -> Int -> String
getPassword seed start passlength = map (\k -> seed !! reduceIdx (length seed) k) [start .. start + passlength - 1]
