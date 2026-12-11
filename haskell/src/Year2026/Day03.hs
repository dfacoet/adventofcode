module Year2026.Day03 (part1, part2) where

import qualified Data.List
import qualified Data.Set
import Lib.Combinations (pairs)
import Lib.Parsing (readGrid)

part1 :: String -> String
part1 = show . countSquaresPairs horizontalPairs . parseInput

part2 :: String -> String
part2 = show . countSquaresPairs rightDownPairs . parseInput

type Forest = Data.Set.Set (Int, Int)

parseInput :: String -> Forest
parseInput s = Data.Set.fromList $ map (\(i, j, _) -> (i, j)) $ filter (\(_, _, c) -> c == '#') (readGrid s)

countSquaresPairs :: (Forest -> [((Int, Int), (Int, Int))]) -> Forest -> Int
countSquaresPairs p forest =
  length $
    filter
      (\(a, b) -> all (`Data.Set.member` forest) (completeSquare a b))
      (p forest)

horizontalPairs :: Forest -> [((Int, Int), (Int, Int))]
-- ordered pairs, row by row
horizontalPairs = concatMap pairs . Data.List.groupBy (\a b -> fst a == fst b) . Data.Set.toList

rightDownPairs :: Forest -> [((Int, Int), (Int, Int))]
rightDownPairs = filter (\((_, y1), (_, y2)) -> y1 < y2) . pairs . Data.Set.toList

completeSquare :: (Int, Int) -> (Int, Int) -> [(Int, Int)]
completeSquare (x1, y1) (x2, y2) =
  let (dx, dy) = (x2 - x1, y2 - y1)
   in [(x2 + dy, y2 - dx), (x1 + dy, y1 - dx)]
