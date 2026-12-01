{-# OPTIONS_GHC -Wno-type-defaults #-}

module Year2026.Day01 (part1, part2) where

import qualified Lib.Counter as Counter
import Lib.List (lastN)

part1 :: String -> String
part1 = show . product . lastN 3 . Counter.mostCommon . Counter.count . parseInput

part2 :: String -> String
part2 = show . product . take 3 . Counter.mostCommon . Counter.count . parseInput

parseInput :: String -> [Int]
parseInput = map read . lines
