module Year2026.Day04 (part1, part2) where

import qualified Data.List
import qualified Data.Set
import Lib.List (takeEveryN)

part1 :: String -> String
part1 = show . sum . map minPeriod . lines

part2 :: String -> String
part2 = show . minPeriod . filter (/= '\n')

minPeriod :: String -> Int
minPeriod s = head $ filter (`isPeriod` s) [1 ..]

isPeriod :: Int -> String -> Bool
isPeriod n s = all (\ss ->  countColors (takeEveryN n ss) <= 1) (Data.List.tails s)

countColors :: String -> Int
countColors = length . Data.Set.delete '?' . Data.Set.fromList
