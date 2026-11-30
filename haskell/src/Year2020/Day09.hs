module Year2020.Day09 (part1, part2) where

import Data.List (inits, tails)
import Lib.Combinations (pairs)

part1 :: String -> String
part1 = show . solveOne

part2 :: String -> String
part2 s = show $ sumMaxMin $ head $ filter (\xs -> sum xs == solveOne s) (sublists (parseInput s))

parseInput :: String -> [Int]
parseInput = map read . lines

solveOne :: String -> Int
solveOne = snd . head . filter (not . uncurry isValid) . groups 25 . parseInput

groups :: Int -> [a] -> [([a], a)]
groups n xs
  | length xs <= n = []
  | otherwise = (take n xs, xs !! n) : groups n (tail xs)

isValid :: [Int] -> Int -> Bool
isValid xs y = any (\(x1, x2) -> y == x1 + x2) (pairs xs)

sublists :: [a] -> [[a]]
sublists = concatMap (init . tails) . (tail . inits)

sumMaxMin :: [Int] -> Int
sumMaxMin [] = 0
sumMaxMin (x : xs) =
  uncurry (+) $
    foldl
      (\(cmin, cmax) y -> (min cmin y, max cmax y))
      (x, x)
      xs
