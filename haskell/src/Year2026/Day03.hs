module Year2026.Day03 (part1, part2) where

import qualified Data.Set
import Lib.Parsing (readGrid)

part1 :: String -> String
part1 = show . countSquares orthSquares . parseInput

part2 :: String -> String
part2 = show . countSquares allSquares . parseInput

type Forest = Data.Set.Set (Int, Int)

parseInput :: String -> Forest
parseInput s = Data.Set.fromList $ map (\(i, j, _) -> (i, j)) $ filter (\(_, _, c) -> c == '#') (readGrid s)

countSquares :: (Forest -> (Int, Int) -> [Data.Set.Set (Int, Int)]) -> Forest -> Int
countSquares candidates forest =
  Data.Set.foldl -- sum map
    (\c coord -> c + length (filter (`Data.Set.isSubsetOf` forest) (candidates forest coord)))
    0
    forest

orthSquares :: Forest -> (Int, Int) -> [Data.Set.Set (Int, Int)]
orthSquares forest (i, j) = [Data.Set.fromList [(i + d, j), (i, j + d), (i + d, j + d)] | d <- [1 .. min (xmax - i) (ymax - j)]]
  where
    xmax = (Data.Set.findMax . Data.Set.map fst) forest
    ymax = (Data.Set.findMax . Data.Set.map snd) forest

allSquares :: Forest -> (Int, Int) -> [Data.Set.Set (Int, Int)]
allSquares forest (i, j) =
  [ Data.Set.fromList [(i + dx, j + dy), (i + dx + dy, j + dy - dx), (i + dy, j - dx)]
    | dx <- [0 .. min (xmax - i) j],
      dy <- [1 .. min (xmax - i - dx) (ymax - j)]
  ]
  where
    xmax = (Data.Set.findMax . Data.Set.map fst) forest
    ymax = (Data.Set.findMax . Data.Set.map snd) forest
