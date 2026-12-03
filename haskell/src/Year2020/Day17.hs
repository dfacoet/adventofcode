module Year2020.Day17 (part1, part2) where

import qualified Data.Set

part1 :: String -> String
-- part1 = show . length . (!! 6) . iterate step . parseInput
part1 = show . solve 3 . parseInput

part2 :: String -> String
part2 = show . solve 4 . parseInput

-- All [Int] must have the same length (space dimension), but using lists allows writing more generic functions
type Cubes = Data.Set.Set [Int]

readGrid :: String -> [(Int, Int, Char)]
readGrid s = [(i, j, c) | (i, row) <- zip [0 ..] (lines s), (j, c) <- zip [0 ..] row]

parseInput :: String -> Cubes
parseInput s = Data.Set.fromList $ map (\(i, j, _) -> [i, j]) $ filter (\(_, _, c) -> c == '#') (readGrid s)

solve :: Int -> Cubes -> Int
solve dim = length . (!! 6) . iterate step . addDim (dim - 2)

addDim :: Int -> Cubes -> Cubes
addDim d = Data.Set.map (++ replicate d 0)

step :: Cubes -> Cubes
step active = Data.Set.union stillActive newActive
  where
    countActiveNeighbors c = length (Data.Set.intersection (neighbors c) active)
    stillActive = Data.Set.filter ((`elem` [3, 4]) . countActiveNeighbors) active -- [3, 4] instead of [2, 3] because self counts as neighbor
    inactive = foldl1 Data.Set.union (Data.Set.map neighbors active) -- inactive with at least one neighbor
    newActive = Data.Set.filter ((== 3) . countActiveNeighbors) inactive

neighbors :: [Int] -> Data.Set.Set [Int]
neighbors x = Data.Set.fromList $ mapM (\i -> [i - 1, i, i + 1]) x -- map over dimensions and take the Cartesian product
