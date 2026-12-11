module Year2026.Day10 (part1, part2) where

import qualified Data.List.Split as Split
import qualified Data.Map as Map
import qualified Data.Set as Set
import Lib.Parsing (readGrid)

part1 :: String -> String
part1 = show . product . map solveIndependent . parseInput

part2 :: String -> String
part2 = show . product . map solveBroadcast . parseInput

type Grid = Map.Map Char (Set.Set (Int, Int))

parseInput :: String -> [Grid]
parseInput s = map parseGrid (Split.splitOn "\n\n" s)

parseGrid :: String -> Grid
parseGrid s = foldl (\acc (i, j, c) -> Map.insertWith Set.union c (Set.singleton (i, j)) acc) Map.empty (readGrid s)

allCells :: Grid -> Set.Set (Int, Int)
allCells grid = foldl1 Set.union $ map (grid Map.!) ".S@"

solveIndependent :: Grid -> Int
solveIndependent grid = sum $ map dist robots
  where
    robots = Set.toList $ grid Map.! '@'
    shelters = grid Map.! 'S'
    distTable = distances (allCells grid) shelters
    dist = (Map.!) distTable

distances :: Set.Set (Int, Int) -> Set.Set (Int, Int) -> Map.Map (Int, Int) Int
distances allowed shelters = go 0 (Map.fromSet (const 0) shelters) shelters
  where
    go d visited frontier
      | Set.null frontier = visited
      | otherwise =
          let next = Set.filter (`Map.notMember` visited) $ Set.intersection allowed $ Set.fold Set.union Set.empty $ Set.map neighbors frontier
              newVisited = Map.union visited (Map.fromSet (const (d + 1)) next)
           in go (d + 1) newVisited next

neighbors :: (Int, Int) -> Set.Set (Int, Int)
neighbors (i, j) = Set.fromList [(i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)]

type Robots = [(Int, Int)]

solveBroadcast :: Grid -> Int
solveBroadcast grid = astar (allCells grid) shelters robots
  where
    robots = Set.toList $ grid Map.! '@'
    shelters = grid Map.! 'S'

astar :: Set.Set (Int, Int) -> Set.Set (Int, Int) -> Robots -> Int
astar allowed shelters start = go Set.empty (Set.singleton (h start, 0, start))
  where
    dist = distances allowed shelters
    h = maximum . map (dist Map.!)
    go :: Set.Set Robots -> Set.Set (Int, Int, Robots) -> Int
    go visited frontier = case Set.minView frontier of
      Nothing -> error "no solution"
      Just ((_, nd, s), rest)
        | h s == 0 -> negate nd
        | s `Set.member` visited -> go visited rest
        | otherwise ->
            let d = negate nd
                newFrontier =
                  foldl
                    (\q s' -> Set.insert (d + 1 + h s', negate (d + 1), s') q)
                    rest
                    [s' | s' <- broadcastMoves allowed s, s' `Set.notMember` visited]
             in go (Set.insert s visited) newFrontier

broadcastMoves :: Set.Set (Int, Int) -> Robots -> [Robots]
broadcastMoves allowed robots =
  [ map
      ( \current@(i, j) ->
          let proposed = (i + di, j + dj)
           in if Set.member proposed allowed
                then proposed
                else current
      )
      robots
  | (di, dj) <- [(1, 0), (-1, 0), (0, 1), (0, -1)]
  ]
