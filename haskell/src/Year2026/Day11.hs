{-# OPTIONS_GHC -Wno-incomplete-uni-patterns #-}

module Year2026.Day11 (part1, part2) where

import qualified Data.List as List
import qualified Data.List.Split as Split

part1 :: String -> String
part1 s = show $ run (parseInput s) 2026

part2 :: String -> String
part2 s = show . sum . map size $ runInverse (parseInput s) 2026

data Instruction' = Add Int | Sub Int deriving (Show)

data Condition = Smaller Int | Larger Int | No deriving (Show)

type Instruction = (Instruction', Condition)

parseInput :: String -> [Instruction]
parseInput = map parseLine . lines

parseLine :: String -> Instruction
parseLine s = case Split.splitOn " " s of
  ("acc" : "=" : "acc" : "+" : n : rest) -> (Add (read n), parseCondition rest)
  ("acc" : "=" : n : "-" : "acc" : rest) -> (Sub (read n), parseCondition rest)
  _ -> error "Invalid input"
  where
    parseCondition ["if", "acc", "<", c] = Smaller (read c)
    parseCondition ["if", "acc", ">", c] = Larger (read c)
    parseCondition [] = No
    parseCondition _ = error "Invalid input"

run :: [Instruction] -> Int -> Int
run program start = foldl execute start program
  where
    execute x (_, Smaller c) | x > c = x
    execute x (_, Larger c) | x < c = x
    execute x (Add n, _) = n + x
    execute x (Sub n, _) = n - x

type Interval = (Int, Int)

runInverse :: [Instruction] -> Int -> [Interval]
runInverse program target = foldr inverseInterval [(target, target)] program

inverseInterval :: Instruction -> [Interval] -> [Interval]
inverseInterval (i, cond) ys = merge $ concatMap invert ys
  where
    invert (a, b) =
      let (a', b') = case i of
            Add n -> (a - n, b - n)
            Sub n -> (n - b, n - a)
       in case cond of
            No -> [(a', b')]
            Smaller c -> [(a', min b' (c - 1)) | a' < c] ++ [(max a c, b) | b >= c]
            Larger c -> [(max a' (c + 1), b') | b' > c] ++ [(a, min b c) | a <= c]

merge :: [Interval] -> [Interval]
merge [] = []
merge is = foldl
      ( \(current@(a, b) : acc) next@(c, d) ->
          if c > b + 1
            then next : current : acc
            else (a, max b d) : acc
      )
      [minimum is]
      (List.sort is)

size :: Interval -> Int
size (a, b) = b - a + 1
